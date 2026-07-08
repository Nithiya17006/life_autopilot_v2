import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../database/database_service.dart';
import '../models/task.dart';
import 'add_task_screen.dart';
import 'schedule_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> tasks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadTasks();

    // Listen for scheduler updates
    AppState.refresh.addListener(_refreshScreen);
  }

  void _refreshScreen() {
    loadTasks();
  }

  @override
  void dispose() {
    AppState.refresh.removeListener(_refreshScreen);
    super.dispose();
  }

  Future<void> loadTasks() async {
    final data = await DatabaseService.getTasks();

    if (!mounted) return;

    setState(() {
      tasks = data;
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

  Color priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.low:
        return Colors.green;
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

  String statusText(TaskStatus status) {
    switch (status) {
      case TaskStatus.completed:
        return "Completed";
      case TaskStatus.missed:
        return "Missed";
      case TaskStatus.pending:
        return "Pending";
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    final todayTasks = tasks.where((task) {
      return task.startDateTime.year == today.year &&
          task.startDateTime.month == today.month &&
          task.startDateTime.day == today.day;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Life Auto-Pilot 🤖"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: loadTasks,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    "Today's Dashboard",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          const Text(
                            "Today's Tasks",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "${todayTasks.length}",
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (todayTasks.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Text(
                          "No Tasks Today",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    )
                  else
                    ...todayTasks.map((task) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(
                            task.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            "${task.startDateTime.day}/${task.startDateTime.month}/${task.startDateTime.year}\n"
                            "${TimeOfDay.fromDateTime(task.startDateTime).format(context)}"
                            " - "
                            "${TimeOfDay.fromDateTime(task.endDateTime).format(context)}",
                          ),
                          leading: CircleAvatar(
                            backgroundColor:
                                priorityColor(task.priority),
                            child: Text(
                              priorityText(task.priority)[0],
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                          trailing: Chip(
                            backgroundColor:
                                statusColor(task.status).withOpacity(.2),
                            label: Text(
                              statusText(task.status),
                            ),
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: 30),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text("Add Task"),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddTaskScreen(),
                          ),
                        );

                        loadTasks();
                      },
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.schedule),
                      label: const Text("View Schedule"),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ScheduleScreen(),
                          ),
                        );

                        loadTasks();
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}