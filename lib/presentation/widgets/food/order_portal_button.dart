import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../domain/entities/restaurant.dart';
import '../../../themes/text_theme.dart';

class OrderPortalButton extends StatelessWidget {
  final Restaurant? restaurant;
  final Future<void> Function(String url)? onOpenPortalUrl;

  const OrderPortalButton({
    super.key,
    required this.restaurant,
    this.onOpenPortalUrl,
  });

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
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
    );
  }
}
