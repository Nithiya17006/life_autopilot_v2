  import 'dart:async';

  import 'package:flutter/material.dart';

  import '../database/database_service.dart';
  import '../models/task.dart';
  import '../services/history_service.dart';

  class CurrentTaskScreen extends StatefulWidget {
    final Task task;

    const CurrentTaskScreen({
      super.key,
      required this.task,
    });

    @override
    State<CurrentTaskScreen> createState() =>
        _CurrentTaskScreenState();
  }

  class _CurrentTaskScreenState
      extends State<CurrentTaskScreen> {

    late Duration remaining;

    Timer? timer;

    @override
    void initState() {
      super.initState();

      startTask();

      updateRemaining();

      timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => updateRemaining(),
      );
    }

    @override
    void dispose() {
      timer?.cancel();
      super.dispose();
    }

    Future<void> startTask() async {

      if (widget.task.status == TaskStatus.pending) {

        widget.task.status = TaskStatus.inProgress;

        widget.task.startedAt = DateTime.now();

        await DatabaseService.updateTask(widget.task);

        if (widget.task.id != null) {
          await HistoryService.log(
            taskId: widget.task.id!,
            action: "Started",
            reason: "User",
          );
        }
      }
    }

    void updateRemaining() {

      final diff =
          widget.task.endDateTime.difference(
        DateTime.now(),
      );

      if (!mounted) return;

      setState(() {
        remaining =
            diff.isNegative ? Duration.zero : diff;
      });
    }

    String two(int n) =>
        n.toString().padLeft(2, "0");

    Future<void> completeTask() async {

      widget.task.status =
          TaskStatus.completed;

      widget.task.completedAt =
          DateTime.now();

      await DatabaseService.updateTask(
        widget.task,
      );

      if (widget.task.id != null) {
        await HistoryService.log(
          taskId: widget.task.id!,
          action: "Completed",
          reason: "User",
        );
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    }

    Future<void> skipTask() async {

      final confirm =
          await showDialog<bool>(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text(
              "Skip Task?",
            ),
            content: const Text(
              "This task will be marked as skipped.",
            ),
            actions: [

              TextButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    false,
                  );
                },
                child: const Text(
                  "Cancel",
                ),
              ),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    true,
                  );
                },
                child: const Text(
                  "Skip",
                ),
              ),
            ],
          );
        },
      );

      if (confirm != true) return;

      widget.task.status =
          TaskStatus.skipped;

      await DatabaseService.updateTask(
        widget.task,
      );

      if (widget.task.id != null) {
        await HistoryService.log(
          taskId: widget.task.id!,
          action: "Skipped",
          reason: "User",
        );
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    }

    @override
    Widget build(BuildContext context) {

      final total =
          widget.task.endDateTime
              .difference(
                widget.task.startDateTime,
              )
              .inSeconds;

      final left =
          remaining.inSeconds;

      final progress =
          total == 0
              ? 1.0
              : 1 - (left / total);

      return Scaffold(
        appBar: AppBar(
          title: const Text(
            "Current Task",
          ),
        ),

        body: Padding(
          padding:
              const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              Text(
                widget.task.title,
                style:
                    const TextStyle(
                  fontSize: 30,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              Center(
                child: Text(
                  "${two(remaining.inHours)}:"
                  "${two(remaining.inMinutes % 60)}:"
                  "${two(remaining.inSeconds % 60)}",
                  style:
                      const TextStyle(
                    fontSize: 46,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              LinearProgressIndicator(
                value:
                    progress.clamp(0, 1),
                minHeight: 10,
              ),

              const SizedBox(
                height: 30,
              ),

              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.all(
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [

                      Text(
                        "Priority : ${widget.task.priority.name}",
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      Text(
                        "Category : ${widget.task.category.name}",
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      Text(
                        "Start : ${TimeOfDay.fromDateTime(widget.task.startDateTime).format(context)}",
                      ),

                      Text(
                        "End : ${TimeOfDay.fromDateTime(widget.task.endDateTime).format(context)}",
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              Row(
                children: [

                  Expanded(
                    child:
                        ElevatedButton.icon(
                      icon: const Icon(
                        Icons.check,
                      ),
                      label: const Text(
                        "COMPLETE",
                      ),
                      style:
                          ElevatedButton.styleFrom(
                        minimumSize:
                            const Size.fromHeight(
                                55),
                      ),
                      onPressed:
                          completeTask,
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Expanded(
                    child:
                        OutlinedButton.icon(
                      icon: const Icon(
                        Icons.skip_next,
                      ),
                      label: const Text(
                        "SKIP",
                      ),
                      style:
                          OutlinedButton.styleFrom(
                        minimumSize:
                            const Size.fromHeight(
                                55),
                      ),
                      onPressed:
                          skipTask,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
  }