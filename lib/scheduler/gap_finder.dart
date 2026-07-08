import '../models/task.dart';

class TimeGap {
  final DateTime start;
  final DateTime end;

  TimeGap({
    required this.start,
    required this.end,
  });

  Duration get duration => end.difference(start);
}

class SchedulerGapFinder {
  static List<TimeGap> findGaps(List<Task> tasks) {
    List<TimeGap> gaps = [];

    if (tasks.isEmpty) return gaps;

    tasks.sort(
      (a, b) => a.startDateTime.compareTo(b.startDateTime),
    );

    for (int i = 0; i < tasks.length - 1; i++) {
      final current = tasks[i];
      final next = tasks[i + 1];

      if (current.endDateTime.isBefore(next.startDateTime)) {
        gaps.add(
          TimeGap(
            start: current.endDateTime,
            end: next.startDateTime,
          ),
        );
      }
    }

    return gaps;
  }
}