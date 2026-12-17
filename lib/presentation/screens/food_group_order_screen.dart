import 'package:flutter/material.dart';
import '../../domain/entities/food_order.dart';
import '../../domain/entities/restaurant.dart';
import '../../themes/text_theme.dart';
import '../widgets/food/group_order_overview_section.dart';
import '../widgets/food/order_portal_button.dart';

class FoodGroupOrderScreen extends StatelessWidget {
  final String eventId;
  final String hostName;
  final DateTime eventDateTime;
  final String foodStatus;
  final Restaurant? restaurant;
  final List<FoodOrder> orders;
  final bool isCurrentUserHost;
  final DateTime? now;
  final Future<void> Function(String url)? onOpenPortalUrl;

  const FoodGroupOrderScreen({
    super.key,
    required this.eventId,
    required this.hostName,
    required this.eventDateTime,
    this.foodStatus = 'in_progress',
    this.restaurant,
    this.orders = const [],
    this.isCurrentUserHost = true,
    this.now,
    this.onOpenPortalUrl,
  });

  bool get _isEveningNotExpired {
    final currentTime = now ?? DateTime.now();
    return currentTime.isBefore(eventDateTime);
  }

  bool get _canShowPortalButton => isCurrentUserHost && _isEveningNotExpired;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final restaurantName =
    restaurant?.name.trim().isNotEmpty == true
        ? restaurant!.name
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
                  orders: orders,
                  hostName: hostName,
                  foodStatus: foodStatus,
                  restaurant: restaurant,
                  eventDateTime: eventDateTime,
                  isCurrentUserHost: isCurrentUserHost,
                  showPortalButton: false,
                  now: now,
                  onOpenPortalUrl: onOpenPortalUrl,
                ),
              ],
            ),
          ),

          // Fixed portal button at the bottom for the host (until event starts)
          if (_canShowPortalButton)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: OrderPortalButton(
                  restaurant: restaurant,
                  onOpenPortalUrl: onOpenPortalUrl,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
