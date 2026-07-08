import '../models/task.dart';
import 'priority_engine.dart';
import 'timeline_builder.dart';
import 'break_engine.dart';

class SchedulerService {
  /// Returns tasks sorted by start time
  static List<Task> generateSchedule(List<Task> tasks) {
    final schedule = List<Task>.from(tasks);

    schedule.sort(
      (a, b) => a.startDateTime.compareTo(b.startDateTime),
    );

    return schedule;
  }

  /// Life Auto-Pilot Scheduler V3
  static List<Task> autoReschedule(List<Task> tasks) {
    final now = DateTime.now();

    // Clone list
    final schedule = List<Task>.from(tasks);

    // Completed tasks stay untouched
    final completedTasks = schedule
        .where((t) => t.status == TaskStatus.completed)
        .toList();

    // Fixed tasks (calendar events)
    final fixedTasks = schedule
        .where((t) =>
            !t.isFlexible &&
            t.status != TaskStatus.completed)
        .toList();

    // Flexible pending/missed tasks
    final flexibleTasks = schedule
        .where((t) =>
            t.isFlexible &&
            t.status != TaskStatus.completed)
        .toList();

    // Highest score first
    flexibleTasks.sort(
      (a, b) =>
          PriorityEngine.calculateScore(b)
              .compareTo(
        PriorityEngine.calculateScore(a),
      ),
    );

    // Already occupied timeline
    final scheduled = <Task>[];

    scheduled.addAll(fixedTasks);

    scheduled.sort(
      (a, b) =>
          a.startDateTime.compareTo(
            b.startDateTime,
          ),
    );

    DateTime pointer = now;

    print("");
    print("========== AI Scheduler ==========");

    for (Task task in flexibleTasks) {
      final duration =
          task.endDateTime.difference(
        task.startDateTime,
      );

      final start =
          TimelineBuilder.buildTimeline(
        scheduled,
        task,
        pointer,
      );

      task.startDateTime = start;
      task.endDateTime =
          start.add(duration);

      scheduled.add(task);

      scheduled.sort(
        (a, b) => a.startDateTime.compareTo(
          b.startDateTime,
        ),
      );

      pointer = task.endDateTime;

      print(
          "✔ ${task.title}");

      print(
          "Score : ${PriorityEngine.calculateScore(task)}");

      print(
          "${task.startDateTime} -> ${task.endDateTime}");

      print("-------------------------");
    }

    final finalSchedule = <Task>[];

finalSchedule.addAll(completedTasks);
finalSchedule.addAll(scheduled);

finalSchedule.sort(
  (a, b) =>
      a.startDateTime.compareTo(
        b.startDateTime,
      ),
);

// Generate smart breaks
final breaks =
    BreakEngine.generateBreaks(finalSchedule);

print("");
print("========== SMART BREAKS ==========");

for (final b in breaks) {
  print(
      "☕ Break : ${b.start} -> ${b.end}");
}

print("");
print("========== DONE ==========");

return finalSchedule;
  }
}