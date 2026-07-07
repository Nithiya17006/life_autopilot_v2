import 'dart:async';

import '../models/task.dart';
import 'database_service.dart';
import 'scheduler.dart';
import 'app_state.dart';

class SchedulerEngine {
  SchedulerEngine._internal();

  static final SchedulerEngine instance = SchedulerEngine._internal();

  Timer? _timer;

  static const int graceMinutes = 10;

  Future<void> start() async {
    print("✅ Scheduler Engine Started");

    await checkTasks();

    _timer?.cancel();

    // Check every 30 seconds for testing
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
    List<Task> tasks = await DatabaseService.getTasks();

    final now = DateTime.now();

    bool changed = false;

    print("\n==============================");
    print("Scheduler Check");
    print("Current Time : $now");
    print("==============================");

    for (Task task in tasks) {
      print(
          "${task.title} | ${task.status.name} | Ends : ${task.endDateTime}");

      // Ignore completed & already missed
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

        await DatabaseService.updateTask(task);

        changed = true;
      }
    }

    if (changed) {

  tasks = await DatabaseService.getTasks();

  SchedulerService.autoReschedule(tasks);

  AppState.notify();

  print("✅ Schedule Updated");
}
  }
}