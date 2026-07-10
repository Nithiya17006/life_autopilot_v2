import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../database/database_service.dart';
import '../models/task.dart';

import '../widgets/dashboard_header.dart';
import '../widgets/progress_card.dart';
import '../widgets/next_task_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/upcoming_card.dart';

import 'add_task_screen.dart';
import 'schedule_screen.dart';
import 'insights_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {

  List<Task> tasks = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadTasks();

    AppState.refresh.addListener(
      _refreshScreen,
    );
  }

  @override
  void dispose() {
    AppState.refresh.removeListener(
      _refreshScreen,
    );

    super.dispose();
  }

  void _refreshScreen() {
    loadTasks();
  }

  Future<void> loadTasks() async {

    final data =
        await DatabaseService.getTasks();

    if (!mounted) return;

    setState(() {

      tasks = data;

      isLoading = false;

    });
  }

  @override
  Widget build(BuildContext context) {

    final today = DateTime.now();

    final todayTasks = tasks.where(
      (task) {

        return task.startDateTime.year ==
                today.year &&
            task.startDateTime.month ==
                today.month &&
            task.startDateTime.day ==
                today.day;

      },
    ).toList();

    todayTasks.sort(
      (a, b) => a.startDateTime.compareTo(
        b.startDateTime,
      ),
    );

    final completed = todayTasks.where(
      (task) =>
          task.status ==
          TaskStatus.completed,
    ).length;
    final inProgress = todayTasks.where(
  (task) =>
      task.status ==
      TaskStatus.inProgress,
).length;

    final pending = todayTasks.where(
  (task) =>
      task.status ==
      TaskStatus.pending,
).length;

    final skipped = todayTasks.where(
      (task) =>
          task.status ==
          TaskStatus.skipped,
    ).length;

    final missed = todayTasks.where(
      (task) =>
          task.status ==
          TaskStatus.missed,
    ).length;

    Task? nextTask;

    try {

      nextTask = todayTasks.firstWhere(
        (task) =>
            task.status ==
            TaskStatus.inProgress,
      );

    } catch (_) {

      try {

        nextTask = todayTasks.firstWhere(
          (task) =>
              task.status ==
              TaskStatus.pending,
        );

      } catch (_) {

        nextTask = null;

      }

    }

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Life Auto-Pilot 🤖",
        ),
        centerTitle: true,
      ),

      floatingActionButton:
          FloatingActionButton.extended(

        icon: const Icon(Icons.add),

        label: const Text("Add Task"),

        onPressed: () async {

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AddTaskScreen(),
            ),
          );

          loadTasks();

        },
      ),

      bottomNavigationBar:
          NavigationBar(

        selectedIndex: 0,

        destinations: const [

          NavigationDestination(
            icon: Icon(Icons.home),
            label: "Home",
          ),

          NavigationDestination(
            icon: Icon(Icons.schedule),
            label: "Schedule",
          ),

          NavigationDestination(
            icon: Icon(Icons.insights),
            label: "Insights",
          ),

        ],

        onDestinationSelected:
            (index) async {

          if (index == 1) {

            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const ScheduleScreen(),
              ),
            );

            loadTasks();

          }

          if (index == 2) {

            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const InsightsScreen(),
              ),
            );

            loadTasks();

          }

        },
      ),

      body: RefreshIndicator(

        onRefresh: loadTasks,

        child: isLoading

            ? const Center(
                child:
                    CircularProgressIndicator(),
              )

            : ListView(

                padding:
                    const EdgeInsets.all(20),

                children: [

                  const DashboardHeader(),

                  const SizedBox(height: 25),

                  ProgressCard(
                    completed: completed,
                    total: todayTasks.length,
                  ),

                  const SizedBox(height: 20),

                  NextTaskCard(
                    nextTask: nextTask,
                  ),

                  const SizedBox(height: 20),

                  SummaryCard(
                       completed: completed,
                       pending: pending,
                       inProgress: inProgress,
                       skipped: skipped,
                       missed: missed,
                    ),

                  const SizedBox(height: 20),

                  UpcomingCard(

                    tasks: todayTasks.where(

                      (task) =>

                          task.status ==
                              TaskStatus.pending ||

                          task.status ==
                              TaskStatus.inProgress,

                    ).toList(),

                  ),

                  const SizedBox(height: 100),

                ],
              ),
      ),
    );
  }
}