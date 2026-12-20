enum TaskStatus {
  pending('pending'),
  inProgress('in_progress'),
  completed('completed');

  final String key;

  const TaskStatus(this.key);

  /// Safely converts a Firestore string to the corresponding enum value.
  /// Not case-sensitive; a fallback for missing or unknown values is pending.
  static TaskStatus fromKey(String? key) {
    if (key == null || key.trim().isEmpty) return TaskStatus.pending;
    return TaskStatus.values.firstWhere(
          (status) => status.key.toLowerCase() == key.trim().toLowerCase(),
      orElse: () => TaskStatus.pending,
    );
  }
}