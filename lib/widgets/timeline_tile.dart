import 'package:flutter/material.dart';

import '../models/task.dart';
import 'task_card.dart';

class TimelineTile extends StatelessWidget {
  final Task task;

  final VoidCallback? onTap;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;
  final VoidCallback? onSkip;

  const TimelineTile({
    super.key,
    required this.task,
    this.onTap,
    this.onStart,
    this.onComplete,
    this.onSkip,
  });

  String formatTime(DateTime dt) {
    final hour =
        dt.hour.toString().padLeft(2, '0');

    final minute =
        dt.minute.toString().padLeft(2, '0');

    return "$hour:$minute";
  }

  bool get isCurrent {
    final now = DateTime.now();

    return now.isAfter(task.startDateTime) &&
        now.isBefore(task.endDateTime);
  }

  Color dotColor() {
    switch (task.status) {
      case TaskStatus.completed:
        return Colors.green;

      case TaskStatus.inProgress:
        return Colors.blue;

      case TaskStatus.pending:
        return Colors.orange;

      case TaskStatus.skipped:
        return Colors.deepPurple;

      case TaskStatus.missed:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        if (isCurrent)

          Container(
            margin:
                const EdgeInsets.only(
              bottom: 15,
            ),
            padding:
                const EdgeInsets.symmetric(
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius:
                  BorderRadius.circular(
                30,
              ),
            ),
            child: const Center(
              child: Text(
                "────────  NOW  ────────",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ),

        IntrinsicHeight(
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              SizedBox(
                width: 75,
                child: Column(
                  children: [

                    Text(
                      formatTime(
                        task.startDateTime,
                      ),
                      style:
                          const TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    Text(
                      formatTime(
                        task.endDateTime,
                      ),
                      style:
                          TextStyle(
                        color: Colors
                            .grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                children: [

                  AnimatedContainer(
                    duration:
                        const Duration(
                      milliseconds:
                          300,
                    ),
                    width: isCurrent
                        ? 18
                        : 14,
                    height: isCurrent
                        ? 18
                        : 14,
                    decoration:
                        BoxDecoration(
                      color:
                          dotColor(),
                      shape:
                          BoxShape
                              .circle,
                      boxShadow:
                          isCurrent
                              ? [
                                  BoxShadow(
                                    color: dotColor()
                                        .withOpacity(
                                            .4),
                                    blurRadius:
                                        12,
                                  ),
                                ]
                              : [],
                    ),
                  ),

                  Container(
                    width: 3,
                    height: 170,
                    color: Colors
                        .grey.shade300,
                  ),
                ],
              ),

              const SizedBox(width: 15),

              Expanded(
                child: TaskCard(
                  task: task,
                  onTap: onTap,
                  onStart: onStart,
                  onComplete:
                      onComplete,
                  onSkip: onSkip,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}