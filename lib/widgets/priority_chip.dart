import 'package:flutter/material.dart';

import '../models/task.dart';

class PriorityChip extends StatelessWidget {
  final TaskPriority priority;

  const PriorityChip({
    super.key,
    required this.priority,
  });

  Color get color {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red;

      case TaskPriority.medium:
        return Colors.orange;

      case TaskPriority.low:
        return Colors.green;
    }
  }

  IconData get icon {
    switch (priority) {
      case TaskPriority.high:
        return Icons.local_fire_department;

      case TaskPriority.medium:
        return Icons.flag;

      case TaskPriority.low:
        return Icons.keyboard_arrow_down;
    }
  }

  String get text {
    switch (priority) {
      case TaskPriority.high:
        return "High";

      case TaskPriority.medium:
        return "Medium";

      case TaskPriority.low:
        return "Low";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        icon,
        size: 18,
        color: color,
      ),
      backgroundColor: color.withOpacity(.12),
      label: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}