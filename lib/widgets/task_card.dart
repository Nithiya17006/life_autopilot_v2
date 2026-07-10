import 'package:flutter/material.dart';

import '../models/task.dart';
import 'priority_chip.dart';

class TaskCard extends StatelessWidget {
  final Task task;

  final VoidCallback? onStart;

  final VoidCallback? onComplete;

  final VoidCallback? onSkip;

  final VoidCallback? onTap;

  const TaskCard({
    super.key,
    required this.task,
    this.onStart,
    this.onComplete,
    this.onSkip,
    this.onTap,
  });

  Color statusColor() {
    switch (task.status) {
      case TaskStatus.pending:
        return Colors.orange;

      case TaskStatus.inProgress:
        return Colors.blue;

      case TaskStatus.completed:
        return Colors.green;

      case TaskStatus.skipped:
        return Colors.deepPurple;

      case TaskStatus.missed:
        return Colors.red;
    }
  }

  IconData statusIcon() {
    switch (task.status) {
      case TaskStatus.pending:
        return Icons.schedule;

      case TaskStatus.inProgress:
        return Icons.play_circle_fill;

      case TaskStatus.completed:
        return Icons.check_circle;

      case TaskStatus.skipped:
        return Icons.skip_next;

      case TaskStatus.missed:
        return Icons.cancel;
    }
  }

  String statusText() {
    switch (task.status) {
      case TaskStatus.pending:
        return "Pending";

      case TaskStatus.inProgress:
        return "In Progress";

      case TaskStatus.completed:
        return "Completed";

      case TaskStatus.skipped:
        return "Skipped";

      case TaskStatus.missed:
        return "Missed";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(
        vertical: 8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding:
              const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              /// Top Row
              Row(
                children: [

                  Expanded(
                    child: Text(
                      task.title,
                      style:
                          const TextStyle(
                        fontSize: 20,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),

                  PriorityChip(
                    priority:
                        task.priority,
                  ),
                ],
              ),

              const SizedBox(height: 10),

              /// Time
              Row(
                children: [

                  const Icon(
                    Icons.access_time,
                    size: 18,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    "${TimeOfDay.fromDateTime(task.startDateTime).format(context)}"
                    " - "
                    "${TimeOfDay.fromDateTime(task.endDateTime).format(context)}",
                  ),
                ],
              ),

              const SizedBox(height: 8),

              /// Category
              Row(
                children: [

                  const Icon(
                    Icons.category,
                    size: 18,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    task.category.name
                        .toUpperCase(),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [

                  Chip(
                    avatar: Icon(
                      statusIcon(),
                      color:
                          statusColor(),
                      size: 18,
                    ),
                    label: Text(
                      statusText(),
                    ),
                  ),

                  if (task.missedCount >
                      0)
                    const Chip(
                      avatar: Icon(
                        Icons.warning,
                        color:
                            Colors.red,
                      ),
                      label: Text(
                        "Previously Missed",
                      ),
                    ),

                  if (task.isFlexible)
                    const Chip(
                      avatar: Icon(
                        Icons.auto_awesome,
                        color:
                            Colors.blue,
                      ),
                      label: Text(
                        "AI Managed",
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 18),

              Row(
                children: [

                  if (task.status ==
                          TaskStatus
                              .pending ||
                      task.status ==
                          TaskStatus
                              .inProgress)
                    Expanded(
                      child:
                          ElevatedButton.icon(
                        onPressed:
                            onStart,
                        icon:
                            const Icon(
                          Icons
                              .play_arrow,
                        ),
                        label:
                            const Text(
                          "Start",
                        ),
                      ),
                    ),

                  if (task.status ==
                          TaskStatus
                              .pending ||
                      task.status ==
                          TaskStatus
                              .inProgress)
                    const SizedBox(
                        width: 10),

                  if (task.status !=
                      TaskStatus
                          .completed)
                    Expanded(
                      child:
                          ElevatedButton.icon(
                        onPressed:
                            onComplete,
                        icon:
                            const Icon(
                          Icons.check,
                        ),
                        label:
                            const Text(
                          "Complete",
                        ),
                      ),
                    ),

                  if (task.status ==
                          TaskStatus
                              .pending ||
                      task.status ==
                          TaskStatus
                              .inProgress)
                    IconButton(
                      onPressed:
                          onSkip,
                      icon: const Icon(
                        Icons.skip_next,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}