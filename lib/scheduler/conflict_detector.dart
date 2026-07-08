import '../models/task.dart';

class ConflictDetector {
  /// Returns true if two tasks overlap
  static bool hasConflict(Task a, Task b) {
    return a.startDateTime.isBefore(b.endDateTime) &&
        b.startDateTime.isBefore(a.endDateTime);
  }

  /// Checks the whole schedule
  static List<Task> detectConflicts(List<Task> tasks) {
    List<Task> conflicts = [];

    for (int i = 0; i < tasks.length; i++) {
      for (int j = i + 1; j < tasks.length; j++) {
        if (hasConflict(tasks[i], tasks[j])) {
          conflicts.add(tasks[i]);
          conflicts.add(tasks[j]);
        }
      }
    }

    return conflicts;
  }
}