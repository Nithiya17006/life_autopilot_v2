import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final int completed;
  final int pending;
  final int inProgress;
  final int skipped;
  final int missed;

  const SummaryCard({
    super.key,
    required this.completed,
    required this.pending,
    required this.inProgress,
    required this.skipped,
    required this.missed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const Text(
              "Today's Summary",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [

                Expanded(
                  child: _buildTile(
                    icon: Icons.check_circle,
                    color: Colors.green,
                    title: "Completed",
                    value: completed,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _buildTile(
                    icon: Icons.play_circle_fill,
                    color: Colors.blue,
                    title: "In Progress",
                    value: inProgress,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Row(
              children: [

                Expanded(
                  child: _buildTile(
                    icon: Icons.schedule,
                    color: Colors.orange,
                    title: "Pending",
                    value: pending,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _buildTile(
                    icon: Icons.skip_next,
                    color: Colors.deepPurple,
                    title: "Skipped",
                    value: skipped,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            _buildTile(
              icon: Icons.cancel,
              color: Colors.red,
              title: "Missed",
              value: missed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required Color color,
    required String title,
    required int value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [

          CircleAvatar(
            radius: 18,
            backgroundColor:
                color.withOpacity(.18),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}