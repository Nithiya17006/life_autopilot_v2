import 'dart:async';

import '../core/app_state.dart';
import '../database/database_service.dart';
import '../models/task.dart';
import '../scheduler/scheduler.dart';
import 'history_service.dart';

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

    // Detect missed tasks
    for (Task task in tasks) {

      print(
          "${task.title} | ${task.status.name} | Ends : ${task.endDateTime}");

      // Pending and In Progress tasks can become missed
      if (task.status != TaskStatus.pending &&
          task.status != TaskStatus.inProgress) {
        continue;
      }

      final graceTime = task.endDateTime.add(
        const Duration(minutes: graceMinutes),
      );

      if (now.isAfter(graceTime)) {

        print("❌ ${task.title} became MISSED");

        task.status = TaskStatus.missed;

        task.missedCount++;

        await DatabaseService.updateTask(task);

        // Log history
        if (task.id != null) {
          await HistoryService.log(
            taskId: task.id!,
            action: "Missed",
            reason: "Time Expired",
          );
        }

        scheduleNeedsUpdate = true;
      }
    }

    if (!scheduleNeedsUpdate) {
      return;
    }

    print("");
    print("========== AI Scheduler ==========");

    // Reload latest data
    tasks = await DatabaseService.getTasks();

    // AI reschedule
    final newSchedule =
        await SchedulerService.autoReschedule(tasks);

    // Save schedule
    await DatabaseService.updateTasks(
      newSchedule,
    );

    print("✅ SQLite Updated");

    // Refresh UI
    AppState.notify();

    print("✅ UI Updated");

    print("================================");
  }
}