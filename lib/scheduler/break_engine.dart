import '../models/task.dart';
import '../models/break_slot.dart';
import 'scheduling_rules.dart';

class BreakEngine {
  static List<BreakSlot> generateBreaks(
    List<Task> tasks,
  ) {
    final breaks = <BreakSlot>[];

    if (tasks.isEmpty) {
      return breaks;
    }

    tasks.sort(
      (a, b) =>
          a.startDateTime.compareTo(
            b.startDateTime,
          ),
    );

    int continuousMinutes = 0;

    for (int i = 0; i < tasks.length; i++) {
      final task = tasks[i];

      continuousMinutes +=
          task.endDateTime
              .difference(task.startDateTime)
              .inMinutes;

      if (continuousMinutes >=
          SchedulingRules.breakAfterMinutes) {
        final breakStart =
            task.endDateTime;

        final breakEnd = breakStart.add(
          Duration(
            minutes: SchedulingRules
                .breakDurationMinutes,
          ),
        );

        breaks.add(
          BreakSlot(
            start: breakStart,
            end: breakEnd,
          ),
        );

        continuousMinutes = 0;
      }
    }

    return breaks;
  }
}