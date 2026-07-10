import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../database/database_service.dart';
import '../models/task.dart';
import '../scheduler/scheduler.dart';

import '../widgets/schedule_header.dart';
import '../widgets/timeline_tile.dart';

import 'current_task_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() =>
      _ScheduleScreenState();
}

class _ScheduleScreenState
    extends State<ScheduleScreen> {

  List<Task> tasks = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();

    loadTasks();

    AppState.refresh.addListener(
      _refresh,
    );
  }

  @override
  void dispose() {
    AppState.refresh.removeListener(
      _refresh,
    );

    super.dispose();
  }

  void _refresh() {
    loadTasks();
  }

  Future<void> loadTasks() async {

    final all =
        await DatabaseService.getTasks();

    final schedule =
        SchedulerService.generateSchedule(
      all,
    );

    if (!mounted) return;

    setState(() {

      tasks = schedule;

      loading = false;

    });
  }

  Future<void> startTask(Task task) async {

    final changed =
        await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CurrentTaskScreen(
          task: task,
        ),
      ),
    );

    if (changed == true) {
      await loadTasks();
    }
  }

  Future<void> completeTask(
      Task task) async {

    task.status =
        TaskStatus.completed;

    task.completedAt =
        DateTime.now();

    await DatabaseService.updateTask(
      task,
    );

    AppState.notify();

    await loadTasks();
  }

  Future<void> skipTask(
      Task task) async {

    task.status =
        TaskStatus.skipped;

    await DatabaseService.updateTask(
      task,
    );

    AppState.notify();

    await loadTasks();
  }

  Future<void> markMissed(
      Task task) async {

    task.status =
        TaskStatus.missed;

    task.missedCount++;

    await DatabaseService.updateTask(
      task,
    );

    final all =
        await DatabaseService.getTasks();

    final updated =
        await SchedulerService
            .autoReschedule(all);

    await DatabaseService.updateTasks(
      updated,
    );

    AppState.notify();

    await loadTasks();
  }

    @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    final todayTasks = tasks.where((task) {
      return task.startDateTime.year == today.year &&
          task.startDateTime.month == today.month &&
          task.startDateTime.day == today.day;
    }).toList();

    todayTasks.sort(
      (a, b) =>
          a.startDateTime.compareTo(
        b.startDateTime,
      ),
    );

    final completed = todayTasks
        .where(
          (t) =>
              t.status ==
              TaskStatus.completed,
        )
        .length;

    final remaining = todayTasks
        .where(
          (t) =>
              t.status ==
                  TaskStatus.pending ||
              t.status ==
                  TaskStatus.inProgress,
        )
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Schedule",
        ),
        centerTitle: true,
      ),

      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : todayTasks.isEmpty

              ? RefreshIndicator(
                  onRefresh: loadTasks,
                  child: ListView(
                    children: const [

                      SizedBox(height: 150),

                      Center(
                        child: Icon(
                          Icons.event_busy,
                          size: 90,
                          color: Colors.grey,
                        ),
                      ),

                      SizedBox(height: 20),

                      Center(
                        child: Text(
                          "No Tasks Scheduled Today",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(height: 10),

                      Center(
                        child: Text(
                          "Enjoy your free time 🎉",
                        ),
                      ),
                    ],
                  ),
                )

              : RefreshIndicator(
                  onRefresh: loadTasks,

                  child: ListView(
                    padding:
                        const EdgeInsets.all(
                            20),

                    children: [

                      ScheduleHeader(
                        totalTasks:
                            todayTasks.length,
                        completed:
                            completed,
                        remaining:
                            remaining,
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      ...todayTasks.map(
                        (task) {
                          return TimelineTile(
                            task: task,

                            onTap: () {
                              startTask(task);
                            },

                            onStart: () {
                              startTask(task);
                            },

                            onComplete: () {
                              completeTask(
                                  task);
                            },

                            onSkip: () {
                              skipTask(task);
                            },
                          );
                        },
                      ),

                      const SizedBox(
                        height: 120,
                      ),
                    ],
                  ),
                ),
                      floatingActionButton: FloatingActionButton.extended(
        heroTag: "scheduleFab",
        onPressed: () async {
          await loadTasks();
        },
        icon: const Icon(Icons.refresh),
        label: const Text("Refresh"),
      ),
    );
  }
}