import '../models/task.dart';
import 'working_hours.dart';

class TimelineBuilder {
  /// Finds the best available start time for a task
  static DateTime buildTimeline(
    List<Task> scheduledTasks,
    Task task,
    DateTime currentPointer,
  ) {
    // Never schedule in the past
    final now = DateTime.now();

    if (currentPointer.isBefore(now)) {
      currentPointer = now;
    }

    // Respect working hours
    currentPointer = WorkingHours.clamp(currentPointer);

    // Duration of current task
    final duration =
        task.endDateTime.difference(task.startDateTime);

    // No scheduled tasks
    if (scheduledTasks.isEmpty) {
      return currentPointer;
    }

    // Sort timeline
    scheduledTasks.sort(
      (a, b) =>
          a.startDateTime.compareTo(
            b.startDateTime,
          ),
    );

    DateTime pointer = currentPointer;

    for (final scheduled in scheduledTasks) {
      // Ignore completed tasks
      if (scheduled.status == TaskStatus.completed) {
        continue;
      }

      // If pointer already passed this task
      if (pointer.isAfter(scheduled.endDateTime)) {
        continue;
      }

      final proposedEnd = pointer.add(duration);

      // Can fit before next task
      if (proposedEnd.isBefore(
          scheduled.startDateTime)) {
        return WorkingHours.clamp(pointer);
      }

      // Otherwise move pointer
      pointer = scheduled.endDateTime;

      // Respect working hours again
      pointer = WorkingHours.clamp(pointer);
    }

    return WorkingHours.clamp(pointer);
  }

  /// Build entire timeline sequentially
  static List<Task> rebuildTimeline(
    List<Task> fixedTasks,
    List<Task> flexibleTasks,
  ) {
    List<Task> timeline = [];

    timeline.addAll(fixedTasks);

    timeline.sort(
      (a, b) =>
          a.startDateTime.compareTo(
            b.startDateTime,
          ),
    );

    DateTime pointer = DateTime.now();

    for (final task in flexibleTasks) {
      final duration =
          task.endDateTime.difference(
        task.startDateTime,
      );

      final start = buildTimeline(
        timeline,
        task,
        pointer,
      );

      task.startDateTime = start;
      task.endDateTime = start.add(duration);

      timeline.add(task);

      timeline.sort(
        (a, b) =>
            a.startDateTime.compareTo(
              b.startDateTime,
            ),
      );

      pointer = task.endDateTime;
    }

    return timeline;
  }
}