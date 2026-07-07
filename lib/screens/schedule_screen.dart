import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/database_service.dart';
import '../services/scheduler.dart';
import '../services/app_state.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<Task> tasks = [];
  bool isLoading = true;

 @override
void initState() {
  super.initState();

  loadSchedule();

  AppState.refresh.addListener(_refreshScreen);
}

void _refreshScreen() {
  loadSchedule();
}

@override
void dispose() {
  AppState.refresh.removeListener(_refreshScreen);
  super.dispose();
}

  Future<void> loadSchedule() async {
    final allTasks = await DatabaseService.getTasks();

    final schedule = SchedulerService.generateSchedule(allTasks);

    setState(() {
      tasks = schedule;
      isLoading = false;
    });
  }

  String priorityText(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return "High";
      case TaskPriority.medium:
        return "Medium";
      case TaskPriority.low:
        return "Low";
    }
  }

  String statusText(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return "Pending";
      case TaskStatus.completed:
        return "Completed";
      case TaskStatus.missed:
        return "Missed";
    }
  }

  Color statusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.completed:
        return Colors.green;
      case TaskStatus.missed:
        return Colors.red;
      case TaskStatus.pending:
        return Colors.orange;
    }
  }

  Future<void> markCompleted(Task task) async {
    task.status = TaskStatus.completed;

    task.completedAt = DateTime.now();

    await DatabaseService.updateTask(task);

    AppState.notify();
  }

  Future<void> markMissed(Task task) async {
  task.status = TaskStatus.missed;

  task.missedCount++;

  await DatabaseService.updateTask(task);

  SchedulerService.autoReschedule(tasks);

  AppState.notify();
}

  String formatDate(DateTime dt) {
    return "${dt.day}/${dt.month}/${dt.year}";
  }

  String formatTime(BuildContext context, DateTime dt) {
    return TimeOfDay.fromDateTime(dt).format(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Schedule"),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : tasks.isEmpty
              ? const Center(
                  child: Text("No scheduled tasks"),
                )
              : RefreshIndicator(
                  onRefresh: loadSchedule,
                  child: ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (_, index) {
                      final task = tasks[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              "${index + 1}",
                            ),
                          ),
                          title: Text(
                            task.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            "${formatDate(task.startDateTime)}\n"
                            "${formatTime(context, task.startDateTime)}"
                            " - "
                            "${formatTime(context, task.endDateTime)}\n"
                            "Priority: ${priorityText(task.priority)}",
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == "complete") {
                                await markCompleted(task);
                              }

                              if (value == "missed") {
                                await markMissed(task);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: "complete",
                                child: Text("✅ Complete"),
                              ),
                              PopupMenuItem(
                                value: "missed",
                                child: Text("❌ Missed"),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}