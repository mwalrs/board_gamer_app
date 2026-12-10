import 'package:board_gamer_app/domain/entities/task_status.dart';

class GameEvent {
  final String id;
  final String hostName;
  final DateTime dateTime;
  final String location;
  final TaskStatus status;
  final TaskStatus selectedGameVoting;
  final String? selectedGame;
  final TaskStatus foodStatus;
  final String? selectedFood;
  final String? review;

  const GameEvent({
    required this.id,
    required this.hostName,
    required this.dateTime,
    required this.location,
    required this.status,
    required this.selectedGameVoting,
    this.selectedGame,
    required this.foodStatus,
    this.selectedFood,
    this.review,
  });

  static List<GameEvent> mockData() {
    return [
      GameEvent(
        id: 'gn_001',
        hostName: 'Anna',
        dateTime: DateTime(2026, 11, 14, 19, 0),
        location: 'Lindenstraße 12, 10969 Berlin',
        status: TaskStatus.completed,
        selectedGameVoting: TaskStatus.completed,
        selectedGame: 'Catan',
        foodStatus: TaskStatus.completed,
        selectedFood: 'Pizzeria Da Mario',
        review: 'Super Abend! Catan ging bis Mitternacht, Pizza war top. 5/5',
      ),
      GameEvent(
        id: 'gn_002',
        hostName: 'Ben',
        dateTime: DateTime(2026, 11, 28, 18, 30),
        location: 'Kastanienallee 7, 10435 Berlin',
        status: TaskStatus.completed,
        selectedGameVoting: TaskStatus.completed,
        selectedGame: 'Azul',
        foodStatus: TaskStatus.completed,
        selectedFood: 'Saigon Kitchen',
      ),
      GameEvent(
        id: 'gn_003',
        hostName: 'Clara',
        dateTime: DateTime(2026, 12, 12, 19, 30),
        location: 'Bergmannstraße 45, 10961 Berlin',
        status: TaskStatus.planned,
        selectedGameVoting: TaskStatus.completed,
        selectedGame: 'Wingspan',
        foodStatus: TaskStatus.inProgress,
      ),
      GameEvent(
        id: 'gn_004',
        hostName: 'David',
        dateTime: DateTime(2026, 12, 19, 20, 0),
        location: 'Schönhauser Allee 88, 10439 Berlin',
        status: TaskStatus.planned,
        selectedGameVoting: TaskStatus.inProgress,
        foodStatus: TaskStatus.planned,
      ),
      GameEvent(
        id: 'gn_005',
        hostName: 'Elif',
        dateTime: DateTime(2026, 12, 5, 19, 0),
        location: 'Weserstraße 21, 12047 Berlin',
        status: TaskStatus.cancelled,
        selectedGameVoting: TaskStatus.cancelled,
        foodStatus: TaskStatus.cancelled,
      ),
    ];
  }
}
