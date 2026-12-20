import 'dart:async';

import 'package:board_gamer_app/themes/text_theme.dart';
import 'package:flutter/material.dart';
import '../../data/datasources/food_remote_data_source.dart';
import '../../data/repositories/food_repository_impl.dart';
import '../../domain/entities/food_voting_result.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/usecases/food_save_restaurant.dart';
import '../../themes/colors.dart';
import '../widgets/food/voting_result_progress_card.dart';

class HostRestaurantSelectionScreen extends StatefulWidget {
  final String eventId;
  final FoodVotingResult votingResult;
  final Restaurant? initialRestaurant;
  final TaskStatus foodStatus;
  final SaveSelectedRestaurantUseCase? saveRestaurantUseCase;
  final Future<void> Function(String name, String menuUrl)? onSaveRestaurant;

  const HostRestaurantSelectionScreen({
    super.key,
    required this.eventId,
    required this.votingResult,
    this.initialRestaurant,
    this.foodStatus = TaskStatus.pending,
    this.saveRestaurantUseCase,
    this.onSaveRestaurant,
  });

  @override
  State<HostRestaurantSelectionScreen> createState() =>
      _HostRestaurantSelectionScreenState();
}

class _HostRestaurantSelectionScreenState
    extends State<HostRestaurantSelectionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _menuUrlController;
  late final SaveSelectedRestaurantUseCase _saveUseCase;
  StreamSubscription<TaskStatus>? _foodStatusSubscription;
  late TaskStatus _currentFoodStatus;

  bool _isSaving = false;
  late bool _hasExistingRestaurant;

  bool get _isEditingLocked => _currentFoodStatus == TaskStatus.completed;

  @override
  void initState() {
    super.initState();
    _saveUseCase = widget.saveRestaurantUseCase ??
        SaveSelectedRestaurantUseCase(
          FoodRepositoryImpl(FoodRemoteDataSource()),
        );
    _currentFoodStatus = widget.foodStatus;
    final existing = widget.initialRestaurant;
    _hasExistingRestaurant =
        existing != null && existing.name.trim().isNotEmpty;

    _nameController = TextEditingController(text: existing?.name ?? '');
    _menuUrlController = TextEditingController(text: existing?.menu ?? '');

    if (widget.saveRestaurantUseCase != null || widget.onSaveRestaurant == null) {
      _subscribeToFoodStatus();
      _loadExistingRestaurantIfNeeded();
    }
  }

  void _subscribeToFoodStatus() {
    _foodStatusSubscription = _saveUseCase.watchFoodStatus(widget.eventId).listen(
      (status) {
        if (!mounted || status == _currentFoodStatus) return;
        setState(() {
          _currentFoodStatus = status;
        });
      },
      onError: (_) {
        // Keep current status as fallback if stream fails
      },
    );
  }

  Future<void> _loadExistingRestaurantIfNeeded() async {
    if (widget.initialRestaurant != null) return;
    try {
      final existing = await _saveUseCase.getSelectedRestaurant(widget.eventId);
      if (!mounted || existing == null || existing.name.trim().isEmpty) return;
      setState(() {
        _hasExistingRestaurant = true;
        if (_nameController.text.isEmpty && _menuUrlController.text.isEmpty) {
          _nameController.text = existing.name;
          _menuUrlController.text = existing.menu;
        }
      });
    } catch (_) {
      // Keep fallback state when offline or running tests without Firebase
    }
  }

  @override
  void dispose() {
    _foodStatusSubscription?.cancel();
    _nameController.dispose();
    _menuUrlController.dispose();
    super.dispose();
  }

  Future<void> _onSavePressed() async {
    if (_isSaving || _isEditingLocked) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final menuUrl = SaveSelectedRestaurantUseCase.normalizeMenuUrl(
      _menuUrlController.text,
    );

    setState(() => _isSaving = true);
    try {
      if (widget.onSaveRestaurant != null) {
        await widget.onSaveRestaurant!(name, menuUrl);
      } else {
        await _saveUseCase.execute(
          eventId: widget.eventId,
          name: name,
          menuUrl: menuUrl,
        );
      }

      if (!mounted) return;
      final wasEdit = _hasExistingRestaurant;
      setState(() {
        _hasExistingRestaurant = true;
        _currentFoodStatus = TaskStatus.inProgress;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasEdit
                ? 'Restaurant „$name“ wurde aktualisiert.'
                : 'Restaurant „$name“ wurde gespeichert.',
          ),
        ),
      );
    } on InvalidRestaurantDataException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } on OrderAlreadyCompletedException catch (e) {
      if (!mounted) return;
      setState(() {
        _currentFoodStatus = TaskStatus.completed;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Fehler beim Speichern des Restaurants. Bitte erneut versuchen.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Restaurant festlegen',
          style: textTheme.labelMedium,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  // Voting result with LinearProgressIndicator
                  VotingResultProgressCard(
                    votingResult: widget.votingResult,
                  ),
                  const SizedBox(height: 20),

                  // Hint when order is already completed
                  if (_isEditingLocked)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Card(
                        color: BoardGameColors.accent100,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.lock_outline,
                                color: BoardGameColors.accent700,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Die Bestellung wurde bereits abgeschlossen. Änderungen am Restaurant sind nicht mehr möglich.',
                                  style: textTheme.bodyMediumAccentDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Hint on subsequent Editing
                  if (_hasExistingRestaurant && !_isEditingLocked)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Card(
                        color: BoardGameColors.accent100,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.edit_note,
                                color: BoardGameColors.accent700,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Bereits hinterlegt: Du kannst Name und Link jederzeit nachträglich anpassen, bis die Bestellung abgeschlossen ist.',
                                  style: textTheme.bodyMediumAccentDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Formular for restaurant name and url
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _hasExistingRestaurant
                                ? 'Lieferdienst bearbeiten'
                                : 'Lieferdienst festlegen',
                            style: textTheme.labelMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Trage passend zum Voting-Ergebnis das Restaurant und den Link zur Speisekarte ein.',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            enabled: !_isSaving && !_isEditingLocked,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Name des Restaurants',
                              hintText: 'z. B. Pizzeria Da Luigi',
                              border: OutlineInputBorder(),
                            ),
                            validator: SaveSelectedRestaurantUseCase.validateName,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _menuUrlController,
                            enabled: !_isSaving && !_isEditingLocked,
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Link zur Speisekarte / Bestellseite',
                              hintText: 'https://...',
                              border: OutlineInputBorder(),
                            ),
                            validator: SaveSelectedRestaurantUseCase.validateMenuUrl,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Fixed save button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_isSaving || _isEditingLocked)
                      ? null
                      : _onSavePressed,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _hasExistingRestaurant
                              ? 'Änderungen speichern'
                              : 'Restaurant speichern',
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
