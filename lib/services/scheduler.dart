import '../models/task.dart';

class ScheduledTask {
  final Task task;

  ScheduledTask({
    required this.task,
  });
}

class SchedulerService {
  /// Returns tasks ordered by date and time
  static List<Task> generateSchedule(List<Task> tasks) {
    List<Task> schedule = List.from(tasks);

    schedule.sort(
      (a, b) => a.startDateTime.compareTo(b.startDateTime),
    );

    return schedule;
  }

  /// AI Timeline Scheduler (Version 2)
static List<Task> autoReschedule(List<Task> tasks) {
  List<Task> schedule = List.from(tasks);

  // Remove completed tasks
  schedule.removeWhere(
    (task) => task.status == TaskStatus.completed,
  );

  // Sort by current start time
  schedule.sort(
    (a, b) => a.startDateTime.compareTo(b.startDateTime),
  );

  final now = DateTime.now();

  // Scheduler starts from the current time
  DateTime currentPointer = now;

  for (Task task in schedule) {

    // Skip fixed tasks
    if (!task.isFlexible) {

      if (task.endDateTime.isAfter(currentPointer)) {
        currentPointer = task.endDateTime;
      }

      continue;
    }

    // Missed task OR task already in the past
    if (task.status == TaskStatus.missed ||
        task.endDateTime.isBefore(now)) {

      final duration =
          task.endDateTime.difference(task.startDateTime);

      task.startDateTime = currentPointer;

      task.endDateTime =
          currentPointer.add(duration);

      currentPointer = task.endDateTime;

      print(
        "Rescheduled ${task.title}"
      );
    } else {

      // Future task

      if (task.startDateTime.isBefore(currentPointer)) {

        final duration =
            task.endDateTime.difference(task.startDateTime);

        task.startDateTime = currentPointer;

        task.endDateTime =
            currentPointer.add(duration);

        currentPointer = task.endDateTime;

      } else {

        currentPointer = task.endDateTime;

      }

    }

  }

  return schedule;
}
}