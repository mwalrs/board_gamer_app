import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:board_gamer_app/domain/entities/game_event.dart';
import 'package:board_gamer_app/notification/notification_util.dart';
import 'package:flutter/material.dart';

import '../widgets/notification/notification_alert_dialog.dart';

class EventOverviewScreen extends StatefulWidget {
  const EventOverviewScreen({super.key});

  @override
  State<EventOverviewScreen> createState() => _EventOverviewScreenState();
}

class _EventOverviewScreenState extends State<EventOverviewScreen> {
  late final NotificationUtil _notificationUtil;
  late final List<GameEvent> events;

  @override
  void initState() {
    super.initState();

    _notificationUtil = NotificationUtil(
      awesomeNotifications: AwesomeNotifications(),
    );

    _checkNotificationPermission();

    events = GameEvent.mockData();
  }

  Future<void> _checkNotificationPermission() async {
    final isAllowed = await AwesomeNotifications().isNotificationAllowed();

    if (!mounted) return;

    if (!isAllowed) {
      await notificationAlertDialog(
        context: context,
        notificationUtil: _notificationUtil,
      );
    }
  }

  @override
  void dispose() {
    AwesomeNotifications().dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72.0,
        title: Column(
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          children: [
            Text('Spieleabende', style: textTheme.titleLarge, textAlign: .left),
            const SizedBox(height: 10.0),
            _upcomingEvents(context, events.length),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(padding: const EdgeInsets.all(20), child: Column()),
        ),
      ),
    );
  }

  Widget _upcomingEvents(BuildContext context, int length) {
    return Text(
      length > 0
          ? '$length kommende Spieltermine'
          : 'Keine kommenden Spieltermine',
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}
