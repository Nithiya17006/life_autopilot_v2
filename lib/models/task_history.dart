class TaskHistory {
  int? id;

  int taskId;

  String action;

  String reason;

  DateTime timestamp;

  TaskHistory({
    this.id,
    required this.taskId,
    required this.action,
    required this.reason,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "taskId": taskId,
      "action": action,
      "reason": reason,
      "timestamp": timestamp.toIso8601String(),
    };
  }

  factory TaskHistory.fromMap(Map<String, dynamic> map) {
    return TaskHistory(
      id: map["id"],
      taskId: map["taskId"],
      action: map["action"],
      reason: map["reason"],
      timestamp: DateTime.parse(map["timestamp"]),
    );
  }
}