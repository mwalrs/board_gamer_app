import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../domain/entities/restaurant.dart';
import '../../../themes/text_theme.dart';

class OrderPortalButton extends StatelessWidget {
  final Restaurant? restaurant;
  final String label;
  final bool isLoading;
  final Future<bool> Function()? onBeforeOpenPortal;
  final Future<void> Function(String url)? onOpenPortalUrl;

  const OrderPortalButton({
    super.key,
    required this.restaurant,
    this.label = 'Bestellportal öffnen',
    this.isLoading = false,
    this.onBeforeOpenPortal,
    this.onOpenPortalUrl,
  });

  Future<void> _handlePressed(BuildContext context) async {
    final menuUrl = restaurant?.menu.trim() ?? '';
    if (menuUrl.isEmpty) return;

    if (onBeforeOpenPortal != null) {
      final canProceed = await onBeforeOpenPortal!();
      if (!canProceed) return;
    }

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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (!isLoading && hasPortalUrl)
                ? () => _handlePressed(context)
                : null,
            icon: isLoading
                ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.open_in_new, size: 18),
            label: Text(label),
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