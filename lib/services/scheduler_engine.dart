import 'dart:async';

import '../core/app_state.dart';
import '../database/database_service.dart';
import '../models/task.dart';
import '../scheduler/scheduler.dart';

class SchedulerEngine {
  SchedulerEngine._internal();

  static final SchedulerEngine instance =
      SchedulerEngine._internal();

  Timer? _timer;

  static const int graceMinutes = 10;

  Future<void> start() async {
    print("✅ Scheduler Engine Started");

    await checkTasks();

    _timer?.cancel();

    // Every 30 seconds (testing)
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) async {
        await checkTasks();
      },
    );
  }

  void stop() {
    _timer?.cancel();
  }

  Future<void> checkTasks() async {
    List<Task> tasks =
        await DatabaseService.getTasks();

    final now = DateTime.now();

    bool scheduleNeedsUpdate = false;

    print("");
    print("==============================");
    print("Scheduler Check");
    print("Current Time : $now");
    print("==============================");

    // Step 1 : Detect missed tasks
    for (Task task in tasks) {
      print(
          "${task.title} | ${task.status.name} | Ends : ${task.endDateTime}");

      if (task.status != TaskStatus.pending) {
        continue;
      }

      final graceTime = task.endDateTime.add(
        const Duration(minutes: graceMinutes),
      );

      if (now.isAfter(graceTime)) {
        print("❌ ${task.title} became MISSED");

        task.status = TaskStatus.missed;
        task.missedCount++;

        scheduleNeedsUpdate = true;
      }
    }

    if (!scheduleNeedsUpdate) {
      return;
    }

    print("");
    print("========== Building Timeline ==========");

    // Step 2 : AI Scheduler
    final newSchedule =
        SchedulerService.autoReschedule(tasks);

    // Step 3 : Save everything
    await DatabaseService.updateTasks(
      newSchedule,
    );

    print("✅ SQLite Updated");

    // Step 4 : Refresh UI
    AppState.notify();

    print("✅ UI Updated");

    print("=======================================");
  }
}