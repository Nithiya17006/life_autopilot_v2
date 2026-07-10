import 'package:flutter/material.dart';

import '../models/task.dart';
import '../screens/current_task_screen.dart';

class NextTaskCard extends StatelessWidget {
  final Task? nextTask;

  const NextTaskCard({
    super.key,
    required this.nextTask,
  });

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

  String categoryText(TaskCategory category) {
    switch (category) {
      case TaskCategory.study:
        return "Study";
      case TaskCategory.work:
        return "Work";
      case TaskCategory.personal:
        return "Personal";
      case TaskCategory.health:
        return "Health";
      case TaskCategory.fitness:
        return "Fitness";
      case TaskCategory.shopping:
        return "Shopping";
      case TaskCategory.other:
        return "Other";
    }
  }

  bool isCurrentTask() {
    if (nextTask == null) return false;

    final now = DateTime.now();

    return now.isAfter(nextTask!.startDateTime) &&
        now.isBefore(nextTask!.endDateTime);
  }

  String cardTitle() {
    if (nextTask == null) return "";

    return isCurrentTask()
        ? "CURRENT TASK"
        : "UPCOMING TASK";
  }

  String statusText() {
    if (nextTask == null) return "";

    final now = DateTime.now();

    if (isCurrentTask()) {
      final remaining =
          nextTask!.endDateTime.difference(now);

      return "${remaining.inHours}h ${remaining.inMinutes % 60}m left";
    }

    if (now.isBefore(nextTask!.startDateTime)) {
      final diff =
          nextTask!.startDateTime.difference(now);

      if (diff.inHours > 0) {
        return "Starts in ${diff.inHours}h ${diff.inMinutes % 60}m";
      }

      return "Starts in ${diff.inMinutes} min";
    }

    return "Ready";
  }

  @override
  Widget build(BuildContext context) {
    if (nextTask == null) {
      return Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        child: const Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            children: [
              Icon(
                Icons.emoji_events,
                color: Colors.green,
                size: 70,
              ),
              SizedBox(height: 15),
              Text(
                "All Tasks Completed!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                "You're all caught up.\nEnjoy your day! 🎉",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 8,
      shadowColor: Colors.blue.withOpacity(.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Text(
                    cardTitle(),
                    style: const TextStyle(
                      color: Colors.indigo,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.auto_awesome,
                  color: Colors.amber.shade700,
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              nextTask!.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                const Icon(Icons.schedule, size: 18),
                const SizedBox(width: 8),
                Text(
                  "${TimeOfDay.fromDateTime(nextTask!.startDateTime).format(context)}"
                  " - "
                  "${TimeOfDay.fromDateTime(nextTask!.endDateTime).format(context)}",
                ),
              ],
            ),

            const SizedBox(height: 18),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [

                Chip(
                  avatar: const Icon(
                    Icons.flag,
                    size: 18,
                  ),
                  backgroundColor:
                      priorityColor(nextTask!.priority)
                          .withOpacity(.15),
                  label: Text(
                    "${priorityText(nextTask!.priority)} Priority",
                  ),
                ),

                Chip(
                  avatar: const Icon(
                    Icons.category,
                    size: 18,
                  ),
                  label: Text(
                    categoryText(nextTask!.category),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isCurrentTask()
                    ? Colors.green.shade50
                    : Colors.blue.shade50,
                borderRadius:
                    BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Icon(
                    isCurrentTask()
                        ? Icons.timer
                        : Icons.schedule,
                    color: isCurrentTask()
                        ? Colors.green
                        : Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      statusText(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius:
                    BorderRadius.circular(15),
              ),
              child: Row(
                children: const [
                  Icon(
                    Icons.lightbulb,
                    color: Colors.orange,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "AI Recommendation: Focus on this task before moving to anything else.",
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [

                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(
                      isCurrentTask()
                          ? Icons.check_circle
                          : Icons.play_arrow,
                    ),
                    label: Text(
                      isCurrentTask()
                          ? "CONTINUE"
                          : "START",
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize:
                          const Size.fromHeight(55),
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CurrentTaskScreen(
                            task: nextTask!,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 12),

                IconButton.filled(
                  tooltip: "Skip Task",
                  onPressed: () {
                    // Next milestone
                  },
                  icon: const Icon(
                    Icons.skip_next,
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