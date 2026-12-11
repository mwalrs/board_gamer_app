import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:board_gamer_app/domain/entities/game_event.dart';
import 'package:board_gamer_app/notification/notification_util.dart';
import 'package:board_gamer_app/themes/colors.dart';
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
            _upcomingEventsCount(context, events.length),
          ],
        ),
      ),
      body: SafeArea(child: _verticalListView()),
    );
  }

  Widget _verticalListView() => ListView.separated(
    physics: const ClampingScrollPhysics(),
    separatorBuilder: (context, index) => Divider(),
    itemCount: events.length,
    itemBuilder: (context, index) {
      if (index == 0) {
        return _upcomingEventsCard(context, events[index]);
      }

      return Text(
        "testText",
        style: Theme.of(context).textTheme.bodyMedium,
        textAlign: .center,
      );
    },
  );

  Widget _upcomingEventsCount(BuildContext context, int length) {
    return Text(
      length > 0
          ? '$length kommende Spieltermine'
          : 'Keine kommenden Spieltermine',
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }

  Widget _upcomingEventsRow(BuildContext context, GameEvent event) {
    return Row();
  }

  Widget _upcomingEventsCard(BuildContext context, GameEvent event) {
    return Padding(
      padding: const EdgeInsetsGeometry.all(30.0),
      child: ColoredBox(
        color: BoardGameColors.accent500,
        child: SizedBox(
          height: MediaQuery.of(context).size.height / 3,
          child: Center(
            child: Padding(
              padding: const EdgeInsetsGeometry.all(15.0),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Text(
                        "ALS NÄCHSTES",
                        style: TextStyle(
                          fontFamily: 'Archivo',
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                          color: BoardGameColors.buttonLabel,
                        ),
                        textAlign: .center,
                      ),
                      Icon(
                        Icons.notifications_active,
                        color: BoardGameColors.buttonLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 15.0),
                  Text(
                    "Morgen",
                    style: TextStyle(
                      fontFamily: 'Archivo',
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      height: 1.08,
                      letterSpacing: -0.68,
                      color: BoardGameColors.buttonLabel,
                    ),
                  ),
                  const SizedBox(height: 15.0),
                  Text(
                    "Dungeons & Dragons",
                    style: TextStyle(
                      fontFamily: 'Archivo',
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      height: 1.08,
                      letterSpacing: -0.68,
                      color: BoardGameColors.buttonLabel,
                    ),
                  ),
                  const SizedBox(height: 15.0),
                  Divider(thickness: 3.0, color: BoardGameColors.buttonLabel),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
