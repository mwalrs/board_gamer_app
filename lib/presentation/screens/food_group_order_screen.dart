import 'package:flutter/material.dart';
import '../../data/datasources/food_remote_data_source.dart';
import '../../data/repositories/food_repository_impl.dart';
import '../../domain/entities/food_order.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/usecases/food_complete_group_order.dart';
import '../../themes/text_theme.dart';
import '../widgets/food/group_order_overview_section.dart';
import '../widgets/food/order_portal_button.dart';

class FoodGroupOrderScreen extends StatefulWidget {
  final String eventId;
  final String hostName;
  final DateTime eventDateTime;
  final TaskStatus foodStatus;
  final Restaurant? restaurant;
  final List<FoodOrder> orders;
  final bool isCurrentUserHost;
  final DateTime? now;
  final CompleteGroupOrderUseCase? completeGroupOrderUseCase;
  final Future<void> Function()? onCompleteGroupOrder;
  final Future<void> Function(String url)? onOpenPortalUrl;

  const FoodGroupOrderScreen({
    super.key,
    required this.eventId,
    required this.hostName,
    required this.eventDateTime,
    this.foodStatus = TaskStatus.inProgress,
    this.restaurant,
    this.orders = const [],
    this.isCurrentUserHost = true,
    this.now,
    this.completeGroupOrderUseCase,
    this.onCompleteGroupOrder,
    this.onOpenPortalUrl,
  });

  @override
  State<FoodGroupOrderScreen> createState() => _FoodGroupOrderScreenState();
}

class _FoodGroupOrderScreenState extends State<FoodGroupOrderScreen> {
  late TaskStatus _currentFoodStatus;
  bool _isCompleting = false;

  CompleteGroupOrderUseCase get _completeUseCase =>
      widget.completeGroupOrderUseCase ??
          CompleteGroupOrderUseCase(FoodRepositoryImpl(FoodRemoteDataSource()));

  @override
  void initState() {
    super.initState();
    _currentFoodStatus = widget.foodStatus;
  }

  @override
  void didUpdateWidget(covariant FoodGroupOrderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.foodStatus != widget.foodStatus) {
      _currentFoodStatus = widget.foodStatus;
    }
  }

  bool get _isEveningNotExpired {
    final currentTime = widget.now ?? DateTime.now();
    return currentTime.isBefore(widget.eventDateTime);
  }

  bool get _canShowPortalButton =>
      widget.isCurrentUserHost && _isEveningNotExpired;

  Future<bool> _handleCompleteOrderBeforePortal() async {
    if (_currentFoodStatus == TaskStatus.completed) {
      return true;
    }

    setState(() => _isCompleting = true);
    try {
      if (widget.onCompleteGroupOrder != null) {
        await widget.onCompleteGroupOrder!();
      } else if (widget.completeGroupOrderUseCase != null ||
          widget.onOpenPortalUrl == null) {
        await _completeUseCase.execute(eventId: widget.eventId);
      }

      if (!mounted) return false;
      setState(() {
        _currentFoodStatus = TaskStatus.completed;
      });
      return true;
    } on OrderAlreadyCompletedException {
      if (!mounted) return false;
      setState(() {
        _currentFoodStatus = TaskStatus.completed;
      });
      return true;
    } on OrderPhaseNotOpenException catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
      return false;
    } on InvalidRestaurantDataException catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
      return false;
    } catch (_) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Fehler beim Abschließen der Sammelbestellung. Bitte erneut versuchen.',
          ),
        ),
      );
      return false;
    } finally {
      if (mounted) {
        setState(() => _isCompleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final restaurantName =
    widget.restaurant?.name.trim().isNotEmpty == true
        ? widget.restaurant!.name
        : 'Noch kein Restaurant festgelegt';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Sammelbestellung',
          style: textTheme.labelMedium,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // Restaurant-Kopfzeile
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gewähltes Restaurant',
                          style: textTheme.bodyMediumMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          restaurantName,
                          style: textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Multi-item cards, total billing, and delivery note
                GroupOrderOverviewSection(
                  orders: widget.orders,
                  hostName: widget.hostName,
                  foodStatus: _currentFoodStatus,
                  restaurant: widget.restaurant,
                  eventDateTime: widget.eventDateTime,
                  isCurrentUserHost: widget.isCurrentUserHost,
                  showPortalButton: false,
                  now: widget.now,
                  onOpenPortalUrl: widget.onOpenPortalUrl,
                ),
              ],
            ),
          ),

          // Order Button: Completes the order process & opens the URL in the browser
          if (_canShowPortalButton)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: OrderPortalButton(
                  restaurant: widget.restaurant,
                  isLoading: _isCompleting,
                  onBeforeOpenPortal: _handleCompleteOrderBeforePortal,
                  onOpenPortalUrl: widget.onOpenPortalUrl,
                ),
              ),
            ),
        ],
      ),
    );
  }
}