import '../models/task.dart';
import 'gap_finder.dart';

class SchedulerSlotFinder {
  static TimeGap? findBestGap(
    Task task,
    List<TimeGap> gaps,
  ) {
    final duration =
        task.endDateTime.difference(task.startDateTime);

    TimeGap? bestGap;

    Duration? smallestExtra;

    for (final gap in gaps) {
      if (gap.duration >= duration) {
        final extra = gap.duration - duration;

        if (smallestExtra == null || extra < smallestExtra) {
          smallestExtra = extra;
          bestGap = gap;
        }
      }
    }

    return bestGap;
  }
}