import 'package:flutter/material.dart';

enum TaskPriority {
  high,
  medium,
  low,
}

enum TaskStatus {
  pending,
  inProgress,
  completed,
  skipped,
  missed,
}

enum TaskCategory {
  study,
  work,
  fitness,
  personal,
  shopping,
  health,
  other,
}

class Task {
  int? id;

  String title;
  String description;

  DateTime startDateTime;
  DateTime endDateTime;

  TaskPriority priority;
  TaskStatus status;
  TaskCategory category;

  bool isFlexible;
  bool isRepeated;

  int reminderMinutes;
  int missedCount;

  DateTime createdAt;

  /// User actually started the task
  DateTime? startedAt;

  /// User completed the task
  DateTime? completedAt;

  /// Optional deadline (different from schedule)
  DateTime? deadline;

  String? location;

  Task({
    this.id,
    required this.title,
    this.description = "",
    required this.startDateTime,
    required this.endDateTime,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    this.category = TaskCategory.other,
    this.isFlexible = true,
    this.isRepeated = false,
    this.reminderMinutes = 10,
    this.missedCount = 0,
    DateTime? createdAt,
    this.startedAt,
    this.completedAt,
    this.deadline,
    this.location,
  }) : createdAt = createdAt ?? DateTime.now();

  // ---------------- Convert Task → Map ----------------

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "description": description,
      "startDateTime": startDateTime.toIso8601String(),
      "endDateTime": endDateTime.toIso8601String(),
      "priority": priority.name,
      "status": status.name,
      "category": category.name,
      "isFlexible": isFlexible ? 1 : 0,
      "isRepeated": isRepeated ? 1 : 0,
      "reminderMinutes": reminderMinutes,
      "missedCount": missedCount,
      "createdAt": createdAt.toIso8601String(),
      "startedAt": startedAt?.toIso8601String(),
      "completedAt": completedAt?.toIso8601String(),
      "deadline": deadline?.toIso8601String(),
      "location": location,
    };
  }

  // ---------------- Convert Map → Task ----------------

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map["id"],
      title: map["title"],
      description: map["description"] ?? "",
      startDateTime: DateTime.parse(map["startDateTime"]),
      endDateTime: DateTime.parse(map["endDateTime"]),

      priority: TaskPriority.values.firstWhere(
        (e) => e.name == map["priority"],
      ),

      status: TaskStatus.values.firstWhere(
        (e) => e.name == map["status"],
      ),

      category: TaskCategory.values.firstWhere(
        (e) => e.name == map["category"],
      ),

      isFlexible: map["isFlexible"] == 1,
      isRepeated: map["isRepeated"] == 1,
      reminderMinutes: map["reminderMinutes"] ?? 10,
      missedCount: map["missedCount"] ?? 0,

      createdAt: DateTime.parse(map["createdAt"]),

      startedAt: map["startedAt"] == null
          ? null
          : DateTime.parse(map["startedAt"]),

      completedAt: map["completedAt"] == null
          ? null
          : DateTime.parse(map["completedAt"]),

      deadline: map["deadline"] == null
          ? null
          : DateTime.parse(map["deadline"]),

      location: map["location"],
    );
  }
}