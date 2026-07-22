class SessionHistoryItem {
  final String id;
  final String sessionName;
  final int plannedSeconds;
  final int completedSeconds;
  final bool completed;
  final DateTime finishedAt;

  const SessionHistoryItem({
    required this.id,
    required this.sessionName,
    required this.plannedSeconds,
    required this.completedSeconds,
    required this.completed,
    required this.finishedAt,
  });

  double get progress {
    if (plannedSeconds <= 0) {
      return 0;
    }

    return (completedSeconds / plannedSeconds).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sessionName': sessionName,
      'plannedSeconds': plannedSeconds,
      'completedSeconds': completedSeconds,
      'completed': completed,
      'finishedAt': finishedAt.toIso8601String(),
    };
  }

  factory SessionHistoryItem.fromJson(Map<String, dynamic> json) {
    return SessionHistoryItem(
      id: json['id'] as String? ?? '',
      sessionName:
          json['sessionName'] as String? ?? 'Sesión de meditación',
      plannedSeconds: json['plannedSeconds'] as int? ?? 0,
      completedSeconds: json['completedSeconds'] as int? ?? 0,
      completed: json['completed'] as bool? ?? false,
      finishedAt: DateTime.tryParse(
            json['finishedAt'] as String? ?? '',
          ) ??
          DateTime.now(),
    );
  }
}