import '../models/task.dart';
import 'scheduling_rules.dart';

class PriorityEngine {
  /// Calculates AI priority score for scheduling
  static int calculateScore(Task task) {
    int score = 0;

    // ==========================
    // Base Priority
    // ==========================
    switch (task.priority) {
      case TaskPriority.high:
        score += SchedulingRules.highPriority;
        break;

      case TaskPriority.medium:
         score += SchedulingRules.mediumPriority;
         break;

      case TaskPriority.low:
         score += SchedulingRules.lowPriority;
         break;
    }

    // ==========================
    // Deadline Weight
    // ==========================
    if (task.deadline != null) {
      final hoursLeft =
          task.deadline!.difference(DateTime.now()).inHours;

      if (hoursLeft <= 0) {
  score += SchedulingRules.overdueBonus;
} else if (hoursLeft <= 24) {
  score += SchedulingRules.todayDeadlineBonus;
} else if (hoursLeft <= 48) {
  score += SchedulingRules.tomorrowDeadlineBonus;
} else if (hoursLeft <= 72) {
  score += SchedulingRules.weekDeadlineBonus;
} else {
  score += SchedulingRules.futureDeadlineBonus;
}
    }

    // ==========================
    // Missed Tasks
    // ==========================
    score += task.missedCount * SchedulingRules.missedMultiplier;

    // ==========================
    // Waiting Time
    // ==========================
    final waitingMinutes =
        DateTime.now()
            .difference(task.createdAt)
            .inMinutes;

    if (waitingMinutes > 0) {
      score += waitingMinutes ~/ 10;
    }

    // ==========================
    // Fixed Tasks
    // ==========================
    if (!task.isFlexible) {
      score += SchedulingRules.fixedTaskBonus;
    }

    // ==========================
    // Category Bonus
    // ==========================
    switch (task.category) {
  case TaskCategory.study:
    score += SchedulingRules.studyBonus;
    break;

  case TaskCategory.work:
    score += SchedulingRules.workBonus;
    break;

  case TaskCategory.health:
    score += SchedulingRules.healthBonus;
    break;

  case TaskCategory.fitness:
    score += SchedulingRules.fitnessBonus;
    break;

  case TaskCategory.personal:
    score += SchedulingRules.personalBonus;
    break;

  case TaskCategory.shopping:
    score += SchedulingRules.shoppingBonus;
    break;

  case TaskCategory.other:
    break;
}
    return score;
  }
}