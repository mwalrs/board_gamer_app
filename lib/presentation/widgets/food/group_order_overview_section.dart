import 'package:flutter/material.dart';
import '../../../domain/entities/food_order.dart';
import '../../../domain/entities/restaurant.dart';
import '../../../domain/entities/task_status.dart';
import '../../../themes/text_theme.dart';
import 'group_order_total_card.dart';
import 'multi_item_order_card.dart';
import 'order_portal_button.dart';
import 'order_submitted_notice_card.dart';

class GroupOrderOverviewSection extends StatelessWidget {
  final List<FoodOrder> orders;
  final String hostName;
  final TaskStatus foodStatus;
  final Restaurant? restaurant;
  final DateTime eventDateTime;
  final bool isCurrentUserHost;
  final bool showPortalButton;
  final bool isPortalLoading;
  final DateTime? now;
  final Future<bool> Function()? onBeforeOpenPortal;
  final Future<void> Function(String url)? onOpenPortalUrl;

  const GroupOrderOverviewSection({
    super.key,
    required this.orders,
    required this.hostName,
    required this.foodStatus,
    required this.eventDateTime,
    this.restaurant,
    this.isCurrentUserHost = false,
    this.showPortalButton = false,
    this.isPortalLoading = false,
    this.now,
    this.onBeforeOpenPortal,
    this.onOpenPortalUrl,
  });

  bool get _isOrderSubmitted => foodStatus == TaskStatus.completed;

  bool get _isEveningNotExpired {
    final currentTime = now ?? DateTime.now();
    return currentTime.isBefore(eventDateTime);
  }

  bool get _canShowPortalButton =>
      showPortalButton && isCurrentUserHost && _isEveningNotExpired;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Message displayed if an order has already been placed
        if (_isOrderSubmitted) ...[
          OrderSubmittedNoticeCard(hostName: hostName),
          const SizedBox(height: 12),
        ],

        // 2. Multi-item order forms per user (read-only)
        if (orders.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Es liegen noch keine Bestellungen vor.',
                style: textTheme.bodyMediumMuted,
              ),
            ),
          )
        else
          ...orders.map((order) => MultiItemOrderCard(order: order)),

        const SizedBox(height: 4),

        // 3. Total Billing
        GroupOrderTotalCard(
          orders: orders,
          hostName: hostName,
        ),

        // 4. Button: Go to Order Portal (Host & Evening only; not expired)
        if (_canShowPortalButton) ...[
          const SizedBox(height: 16),
          OrderPortalButton(
            restaurant: restaurant,
            isLoading: isPortalLoading,
            onBeforeOpenPortal: onBeforeOpenPortal,
            onOpenPortalUrl: onOpenPortalUrl,
          ),
        ],
      ],
    );
  }
}
