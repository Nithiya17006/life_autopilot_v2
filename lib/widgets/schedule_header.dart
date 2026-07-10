import 'package:flutter/material.dart';

class ScheduleHeader extends StatelessWidget {
  final int totalTasks;
  final int completed;
  final int remaining;

  const ScheduleHeader({
    super.key,
    required this.totalTasks,
    required this.completed,
    required this.remaining,
  });

  String _today() {
    final now = DateTime.now();

    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];

    const days = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ];

    return "${days[now.weekday - 1]}, "
        "${months[now.month - 1]} "
        "${now.day}";
  }

  Widget buildStat(
    String title,
    int value,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(.08),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [

            Icon(
              icon,
              color: color,
              size: 28,
            ),

            const SizedBox(height: 10),

            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        const Text(
          "Today's Timeline",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          _today(),
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 24),

        Row(
          children: [

            buildStat(
              "Today's Tasks",
              totalTasks,
              Colors.blue,
              Icons.today,
            ),

            const SizedBox(width: 12),

            buildStat(
              "Completed",
              completed,
              Colors.green,
              Icons.check_circle,
            ),

            const SizedBox(width: 12),

            buildStat(
              "Remaining",
              remaining,
              Colors.orange,
              Icons.schedule,
            ),
          ],
        ),

        const SizedBox(height: 28),

        const Divider(
          thickness: 1,
        ),
      ],
    );
  }
}