import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../domain/entities/food_order.dart';
import '../../../domain/entities/restaurant.dart';
import '../../../themes/text_theme.dart';
import 'group_order_total_card.dart';
import 'multi_item_order_card.dart';
import 'order_submitted_notice_card.dart';

class GroupOrderOverviewSection extends StatelessWidget {
  final List<FoodOrder> orders;
  final String hostName;
  final String foodStatus;
  final Restaurant? restaurant;
  final DateTime eventDateTime;
  final bool isCurrentUserHost;
  final DateTime? now;
  final Future<void> Function(String url)? onOpenPortalUrl;

  const GroupOrderOverviewSection({
    super.key,
    required this.orders,
    required this.hostName,
    required this.foodStatus,
    required this.eventDateTime,
    this.restaurant,
    this.isCurrentUserHost = false,
    this.now,
    this.onOpenPortalUrl,
  });

  bool get _isOrderSubmitted => foodStatus == 'completed';

  bool get _isEveningNotExpired {
    final currentTime = now ?? DateTime.now();
    return currentTime.isBefore(eventDateTime);
  }

  bool get _canShowPortalButton => isCurrentUserHost && _isEveningNotExpired;

  Future<void> _openOrderPortal(BuildContext context) async {
    final menuUrl = restaurant?.menu.trim() ?? '';
    if (menuUrl.isEmpty) return;

    if (onOpenPortalUrl != null) {
      try {
        await onOpenPortalUrl!(menuUrl);
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Das Bestellportal konnte nicht geöffnet werden.'),
          ),
        );
      }
      return;
    }

    final uri = Uri.tryParse(menuUrl);
    if (uri == null || !uri.hasScheme) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ungültiger Link zum Bestellportal.'),
        ),
      );
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Das Bestellportal konnte nicht geöffnet werden.'),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Das Bestellportal konnte nicht geöffnet werden.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasPortalUrl = (restaurant?.menu.trim().isNotEmpty ?? false);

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
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: hasPortalUrl ? () => _openOrderPortal(context) : null,
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('Bestellportal öffnen'),
            ),
          ),
          if (!hasPortalUrl) ...[
            const SizedBox(height: 6),
            Text(
              'Hinweis: Hinterlege zuerst ein Restaurant mit Link zur Speisekarte, um das Bestellportal aufzurufen.',
              style: textTheme.bodyMediumMuted,
            ),
          ],
        ],
      ],
    );
  }
}
