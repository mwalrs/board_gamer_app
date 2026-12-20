import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/datasources/food_remote_data_source.dart';
import '../../data/repositories/food_repository_impl.dart';
import '../../domain/entities/food_order.dart';
import '../../domain/entities/food_order_item.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/usecases/food_check_order_window.dart';
import '../../domain/usecases/food_submit_order.dart';
import '../../themes/colors.dart';
import '../widgets/food/order_item_form_card.dart';
import '../widgets/food/order_total_summary_card.dart';

class _OrderItemControllers {
  final TextEditingController dish;
  final TextEditingController price;
  final TextEditingController note;

  _OrderItemControllers({
    String dishText = '',
    String priceText = '',
    String noteText = '',
  })  : dish = TextEditingController(text: dishText),
        price = TextEditingController(text: priceText),
        note = TextEditingController(text: noteText);

  void dispose() {
    dish.dispose();
    price.dispose();
    note.dispose();
  }
}

class FoodOrderScreen extends StatefulWidget {
  static const int maxItems = SubmitFoodOrderUseCase.maxItemsPerOrder;

  final String eventId;
  final String currentUserId;
  final String currentUserName;
  final String hostName;
  final Restaurant? restaurant;
  final TaskStatus foodStatus;
  final FoodOrder? initialOrder;
  final Future<void> Function(FoodOrder order)? onSaveOrder;
  final Future<void> Function(String url)? onOpenMenuUrl;
  final SubmitFoodOrderUseCase? submitOrderUseCase;

  const FoodOrderScreen({
    super.key,
    required this.eventId,
    required this.currentUserId,
    required this.currentUserName,
    required this.hostName,
    this.restaurant,
    this.foodStatus = TaskStatus.inProgress,
    this.initialOrder,
    this.onSaveOrder,
    this.onOpenMenuUrl,
    this.submitOrderUseCase,
  });

  @override
  State<FoodOrderScreen> createState() => _FoodOrderScreenState();
}

class _FoodOrderScreenState extends State<FoodOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<_OrderItemControllers> _itemControllers = [];
  final CheckOrderWindowUseCase _orderWindowUseCase =
      const CheckOrderWindowUseCase();
  late final SubmitFoodOrderUseCase _submitOrderUseCase;
  StreamSubscription<TaskStatus>? _foodStatusSubscription;
  late TaskStatus _currentFoodStatus;
  bool _hasUserModifiedItems = false;
  bool _isSaving = false;

  bool get _isOrderEditable =>
      _orderWindowUseCase.isOrderEditable(_currentFoodStatus);

  @override
  void initState() {
    super.initState();
    _submitOrderUseCase = widget.submitOrderUseCase ??
        SubmitFoodOrderUseCase(FoodRepositoryImpl(FoodRemoteDataSource()));
    _currentFoodStatus = widget.foodStatus;

    final existingItems = widget.initialOrder?.items ?? [];
    for (final item in existingItems.take(FoodOrderScreen.maxItems)) {
      _itemControllers.add(
        _OrderItemControllers(
          dishText: item.dish,
          priceText: item.price.toStringAsFixed(2).replaceAll('.', ','),
          noteText: item.note,
        ),
      );
    }

    if (widget.submitOrderUseCase != null || widget.onSaveOrder == null) {
      _subscribeToFoodStatus();
      _loadExistingOrderIfNeeded();
    }
  }

  @override
  void didUpdateWidget(covariant FoodOrderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.foodStatus != widget.foodStatus) {
      _currentFoodStatus = widget.foodStatus;
    }
  }

  void _subscribeToFoodStatus() {
    _foodStatusSubscription =
        _submitOrderUseCase.watchFoodStatus(widget.eventId).listen(
      (status) {
        if (!mounted || status == _currentFoodStatus) return;
        setState(() {
          _currentFoodStatus = status;
        });
      },
      onError: (_) {
        // Fallback: aktuellen Status beibehalten
      },
    );
  }

  Future<void> _loadExistingOrderIfNeeded() async {
    if (widget.initialOrder != null) return;
    try {
      final existingOrder =
          await _submitOrderUseCase.getOrderForCurrentUser(widget.eventId);
      if (!mounted || existingOrder == null || _hasUserModifiedItems) return;
      if (_itemControllers.isNotEmpty) return;

      setState(() {
        for (final item in existingOrder.items.take(FoodOrderScreen.maxItems)) {
          _itemControllers.add(
            _OrderItemControllers(
              dishText: item.dish,
              priceText: item.price.toStringAsFixed(2).replaceAll('.', ','),
              noteText: item.note,
            ),
          );
        }
      });
    } catch (_) {
      // Fallback auf leere Liste bei Offline-Modus oder Tests ohne Firebase
    }
  }

  @override
  void dispose() {
    _foodStatusSubscription?.cancel();
    for (final controllerGroup in _itemControllers) {
      controllerGroup.dispose();
    }
    super.dispose();
  }

  double _parsePrice(String rawText) {
    return SubmitFoodOrderUseCase.parsePrice(rawText) ?? 0.0;
  }

  double get _liveTotalPrice {
    final sum = _itemControllers.fold<double>(
      0.0,
      (acc, group) => acc + _parsePrice(group.price.text),
    );
    return double.parse(sum.toStringAsFixed(2));
  }

  void _addItem() {
    if (!_isOrderEditable || _itemControllers.length >= FoodOrderScreen.maxItems) {
      return;
    }
    setState(() {
      _hasUserModifiedItems = true;
      _itemControllers.add(_OrderItemControllers());
    });
  }

  void _removeItem(int index) {
    if (!_isOrderEditable || index < 0 || index >= _itemControllers.length) {
      return;
    }
    setState(() {
      _hasUserModifiedItems = true;
      final removed = _itemControllers.removeAt(index);
      removed.dispose();
    });
  }

  void _showMenuLaunchError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Die Speisekarte konnte nicht geöffnet werden.'),
      ),
    );
  }

  Future<void> _openMenu() async {
    final menuUrl = widget.restaurant?.menu.trim() ?? '';
    if (menuUrl.isEmpty) return;

    if (widget.onOpenMenuUrl != null) {
      try {
        await widget.onOpenMenuUrl!(menuUrl);
      } catch (_) {
        _showMenuLaunchError();
      }
      return;
    }

    final uri = Uri.tryParse(menuUrl);
    if (uri == null || !uri.hasScheme) {
      _showMenuLaunchError();
      return;
    }

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        _showMenuLaunchError();
      }
    } catch (_) {
      _showMenuLaunchError();
    }
  }

  Future<void> _onSavePressed() async {
    if (_isSaving || !_isOrderEditable) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final items = _itemControllers.map((group) {
      return FoodOrderItem(
        dish: group.dish.text.trim(),
        price: _parsePrice(group.price.text),
        note: group.note.text.trim(),
      );
    }).toList();

    setState(() => _isSaving = true);
    try {
      late final FoodOrder savedOrder;
      if (widget.onSaveOrder != null) {
        savedOrder = FoodOrder(
          id: widget.currentUserId,
          userName: widget.currentUserName,
          items: items,
          totalPrice: _liveTotalPrice,
        );
        await widget.onSaveOrder!(savedOrder);
      } else {
        savedOrder = await _submitOrderUseCase.execute(
          eventId: widget.eventId,
          userId: widget.currentUserId,
          userName: widget.currentUserName,
          items: items,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            items.isEmpty
                ? 'Bestellung (0 Artikel) gespeichert.'
                : 'Bestellung mit ${items.length} ${items.length == 1 ? 'Artikel' : 'Artikeln'} gespeichert.',
          ),
        ),
      );
      Navigator.of(context).pop(savedOrder);
    } on OrderAlreadyCompletedException {
      if (!mounted) return;
      setState(() {
        _currentFoodStatus = TaskStatus.completed;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Die Bestellung wurde bereits abgeschlossen. Änderungen sind nicht mehr möglich.',
          ),
        ),
      );
    } on OrderPhaseNotOpenException catch (e) {
      if (!mounted) return;
      setState(() {
        _currentFoodStatus = TaskStatus.pending;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } on InvalidFoodOrderException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fehler beim Speichern der Bestellung. Bitte erneut versuchen.'),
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
    final restaurantName = widget.restaurant?.name ?? 'Noch kein Restaurant festgelegt';
    final hasMenuUrl = (widget.restaurant?.menu.trim().isNotEmpty ?? false);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Eigene Bestellung',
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
                  // Status Note if the Order Phase Is Not Active
                  if (!_isOrderEditable)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Card(
                        color: BoardGameColors.accent100,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: BoardGameColors.accent700,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _currentFoodStatus == TaskStatus.completed
                                      ? 'Die Bestellung wurde vom Host bereits abgeschlossen. Änderungen sind nicht mehr möglich.'
                                      : 'Der Host hat noch kein Restaurant freigegeben.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: BoardGameColors.accent800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Restaurant info card with menu link
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gewähltes Restaurant',
                            style: textTheme.bodyMedium?.copyWith(
                              color: BoardGameColors.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            restaurantName,
                            style: textTheme.labelMedium,
                          ),
                          if (hasMenuUrl) ...[
                            const Divider(height: 24),
                            OutlinedButton.icon(
                              onPressed: _openMenu,
                              icon: const Icon(Icons.open_in_new, size: 18),
                              label: const Text('Speisekarte öffnen'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section heading & note when there are 0 items
                  Text(
                    'Deine Artikel (${_itemControllers.length}/${FoodOrderScreen.maxItems})',
                    style: textTheme.labelMedium,
                  ),
                  const SizedBox(height: 8),

                  if (_itemControllers.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Du hast aktuell keine Artikel eingetragen. Füge bis zu 5 Gerichte hinzu oder speichere 0 Artikel, falls du nichts mitbestellen möchtest.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: BoardGameColors.muted,
                          ),
                        ),
                      ),
                    ),

                  // Dynamic Item List (0 to 5 items)
                  ...List.generate(_itemControllers.length, (index) {
                    final controllers = _itemControllers[index];
                    return OrderItemFormCard(
                      key: ObjectKey(controllers),
                      index: index,
                      dishController: controllers.dish,
                      priceController: controllers.price,
                      noteController: controllers.note,
                      enabled: _isOrderEditable && !_isSaving,
                      onRemove: () => _removeItem(index),
                      onChanged: () => setState(() => _hasUserModifiedItems = true),
                    );
                  }),

                  // Button to add more items (up to 5)
                  if (_isOrderEditable) ...[
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      onPressed: (!_isSaving &&
                          _itemControllers.length < FoodOrderScreen.maxItems)
                          ? _addItem
                          : null,
                      icon: const Icon(Icons.add),
                      label: Text(
                        _itemControllers.isEmpty
                            ? 'Artikel hinzufügen (0/${FoodOrderScreen.maxItems})'
                            : 'Weiteren Artikel hinzufügen (${_itemControllers.length}/${FoodOrderScreen.maxItems})',
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // Live price calculation
                  OrderTotalSummaryCard(
                    itemCount: _itemControllers.length,
                    totalPrice: _liveTotalPrice,
                    hostName: widget.hostName,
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
                  onPressed: (_isOrderEditable && !_isSaving)
                      ? _onSavePressed
                      : null,
                  child: _isSaving
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Bestellung speichern'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}