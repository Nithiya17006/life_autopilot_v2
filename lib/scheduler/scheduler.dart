import '../models/task.dart';
import '../services/history_service.dart';
import 'break_engine.dart';
import 'priority_engine.dart';
import 'timeline_builder.dart';

class SchedulerService {
  /// Returns tasks ordered by schedule
  static List<Task> generateSchedule(List<Task> tasks) {
    final schedule = List<Task>.from(tasks);

    schedule.sort(
      (a, b) =>
          a.startDateTime.compareTo(b.startDateTime),
    );

    return schedule;
  }

  /// ===============================
  /// Life Auto-Pilot Scheduler V4
  /// ===============================
  static Future<List<Task>> autoReschedule(
      List<Task> tasks) async {
    final now = DateTime.now();

    final schedule = List<Task>.from(tasks);

    // -----------------------------
    // Keep these untouched
    // -----------------------------

    final completedTasks = schedule
        .where(
          (t) => t.status == TaskStatus.completed,
        )
        .toList();

    final skippedTasks = schedule
        .where(
          (t) => t.status == TaskStatus.skipped,
        )
        .toList();

    // -----------------------------
    // Calendar Events (Fixed)
    // -----------------------------

    final fixedTasks = schedule
        .where(
          (t) =>
              !t.isFlexible &&
              t.status != TaskStatus.completed &&
              t.status != TaskStatus.skipped,
        )
        .toList();

    // -----------------------------
    // AI Scheduler Tasks
    // -----------------------------

    final flexibleTasks = schedule
        .where(
          (t) =>
              t.isFlexible &&
              (
                  t.status == TaskStatus.pending ||
                  t.status == TaskStatus.missed),
        )
        .toList();

    // Highest priority first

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
              b.startDateTime),
    );

    DateTime pointer = now;

    print("");
    print("==================================");
    print("🤖 AI Scheduler Started");
    print("==================================");

    for (Task task in flexibleTasks) {
      final oldStart = task.startDateTime;

      final duration = task.endDateTime
          .difference(task.startDateTime);

      final start =
          TimelineBuilder.buildTimeline(
        scheduled,
        task,
        pointer,
      );

      task.startDateTime = start;
      task.endDateTime =
          start.add(duration);

      // Save history only if moved

      if (task.id != null &&
          oldStart != task.startDateTime) {
        await HistoryService.log(
          taskId: task.id!,
          action: "Rescheduled",
          reason: "AI Scheduler",
        );
      }

      scheduled.add(task);

      scheduled.sort(
        (a, b) =>
            a.startDateTime.compareTo(
                b.startDateTime),
      );

      pointer = task.endDateTime;

      print("");
      print("📌 ${task.title}");
      print(
          "Priority Score : ${PriorityEngine.calculateScore(task)}");
      print("Old : $oldStart");
      print("New : ${task.startDateTime}");
      print("----------------------------------");
    }

    // -----------------------------
    // Merge Final Timeline
    // -----------------------------

    final finalSchedule = <Task>[];

    finalSchedule.addAll(completedTasks);
    finalSchedule.addAll(skippedTasks);
    finalSchedule.addAll(scheduled);

    finalSchedule.sort(
      (a, b) =>
          a.startDateTime.compareTo(
              b.startDateTime),
    );

    // -----------------------------
    // Smart Breaks
    // -----------------------------

    final breaks =
        BreakEngine.generateBreaks(
      finalSchedule,
    );

    print("");
    print("☕ Smart Breaks");

    for (final b in breaks) {
      print(
          "${b.start}  →  ${b.end}");
    }

    print("");
    print("✅ Scheduler Finished");
    print("==================================");

    return finalSchedule;
  }
}