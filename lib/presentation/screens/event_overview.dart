import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:board_gamer_app/domain/entities/game_event.dart';
import 'package:board_gamer_app/notification/notification_util.dart';
import 'package:board_gamer_app/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../widgets/notification/notification_alert_dialog.dart';

class EventOverviewScreen extends StatefulWidget {
  const EventOverviewScreen({super.key});

  @override
  State<EventOverviewScreen> createState() => _EventOverviewScreenState();
}

class _EventOverviewScreenState extends State<EventOverviewScreen> {
  late final NotificationUtil _notificationUtil;
  late final List<GameEvent> events;
  static final _dateFormat = DateFormat("EEE, dd.MM.yyyy • H 'Uhr'", 'de_DE');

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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: BoardGameColors.accent500,
        extendedIconLabelSpacing: 10.0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        icon: Icon(Icons.add, color: BoardGameColors.buttonLabel, size: 20.0),
        label: Text(
          "Termin",
          style: TextStyle(
            fontFamily: 'Archivo',
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BoardGameColors.buttonLabel,
          ),
          textAlign: .center,
        ),
        onPressed: () {
          // TODO add navigation to form for creation of new game event
        },
      ),
    );
  }

  Widget _verticalListView() => ListView.separated(
    physics: const ClampingScrollPhysics(),
    separatorBuilder: (context, index) =>
        Divider(height: 2, thickness: 2, color: BoardGameColors.divider),
    itemCount: events.length,
    itemBuilder: (context, index) {
      if (index == 0) {
        return _upcomingEventsCard(context, events[index]);
      }

      return _upcomingEventsRow(context, events[index]);
    },
  );

  Widget _upcomingEventsCount(BuildContext context, int length) => Text(
    length > 0
        ? '$length kommende Spieltermine'
        : 'Keine kommenden Spieltermine',
    style: Theme.of(context).textTheme.bodyMedium,
  );

  Widget _upcomingEventsRow(BuildContext context, GameEvent event) {
    return ListTile(
      leading: Container(
        width: 50.0,
        padding: const EdgeInsets.all(3.0),
        decoration: BoxDecoration(
          border: BoxBorder.all(color: BoardGameColors.defaultText, width: 2.0),
          borderRadius: BorderRadius.zero,
        ),
        child: Column(
          children: [
            _dateBoxText(context, 'DO', 10.0, FontWeight.w600),
            _dateBoxText(context, '23', 21.0, FontWeight.w800),
            _dateBoxText(context, 'Okt.', 10.0, FontWeight.w400),
          ],
        ),
      ),
      title: Padding(
        padding: const EdgeInsetsGeometry.all(3.0),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            _gameTitle(context, event),
            _additionalGameEventInfo(context, event, formatDate),
            _additionalGameEventInfo(context, event, formatHostLocation),
          ],
        ),
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 18.0),
      // TODO navigation to detail view, with error handling and state management
      onTap: () {},
    );
  }

  // TODO correct content string, consider format-method see below
  Widget _dateBoxText(
    BuildContext context,
    String content,
    double fontSize,
    FontWeight fontWeight,
  ) => Text(
    content,
    style: TextStyle(
      fontFamily: 'Archivo',
      fontSize: fontSize,
      color: BoardGameColors.defaultText,
      fontWeight: fontWeight,
      height: 1.1,
    ),
  );

  static String formatDate(GameEvent event) =>
      _dateFormat.format(event.dateTime.toLocal());

  // TODO: User data needs to be requested for address
  static String formatHostLocation(GameEvent event) =>
      'Lindenweg 4 • bei ${event.hostName}';

  Widget _additionalGameEventInfo(
    BuildContext context,
    GameEvent event,
    String Function(GameEvent) format,
  ) => Text(
    format(event),
    style: TextStyle(
      fontFamily: 'Archivo',
      fontSize: 13.0,
      color: BoardGameColors.muted,
    ),
  );

  Widget _gameTitle(BuildContext context, GameEvent event) {
    if (event.selectedGame == null) {
      return Row(
        children: [
          Icon(Icons.casino, color: BoardGameColors.accent500),
          const SizedBox(width: 6.0),
          Text(
            "Noch kein Spiel ausgewählt",
            style: TextStyle(
              fontFamily: 'Archivo',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.2,
              color: BoardGameColors.accent500,
            ),
          ),
        ],
      );
    } else {
      return Text(
        event.selectedGame!,
        style: TextStyle(
          fontFamily: 'Archivo',
          height: 1.2,
          fontSize: 17.0,
          color: BoardGameColors.defaultText,
          fontWeight: FontWeight.w800,
        ),
      );
    }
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
