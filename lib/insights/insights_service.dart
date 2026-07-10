import '../database/database_service.dart';
import '../models/insight.dart';
import '../models/task.dart';

class InsightsService {

  static Future<Insight> generate() async {

    final tasks =
        await DatabaseService.getTasks();

    final total = tasks.length;

    final completed = tasks.where(
      (t) => t.status == TaskStatus.completed,
    ).length;

    final skipped = tasks.where(
      (t) => t.status == TaskStatus.skipped,
    ).length;

    final missed = tasks.where(
      (t) => t.status == TaskStatus.missed,
    ).length;

   final double completionRate =
      total == 0
        ? 0.0
        : completed / total;

    final productivityScore =
        _calculateProductivity(
      total,
      completed,
      skipped,
      missed,
    );

    final skippedCategory =
        _mostSkippedCategory(tasks);

    final productiveCategory =
        _mostCompletedCategory(tasks);

    final recommendation =
        _generateRecommendation(
      skippedCategory,
      productivityScore,
    );

    return Insight(
      totalTasks: total,
      completedTasks: completed,
      skippedTasks: skipped,
      missedTasks: missed,
      completionRate: completionRate,
      productivityScore: productivityScore,
      currentStreak: 0,
      mostSkippedCategory:
          skippedCategory,
      mostProductiveCategory:
          productiveCategory,
      aiRecommendation:
          recommendation,
    );
  }

  //------------------------------------------------

  static double _calculateProductivity(
    int total,
    int completed,
    int skipped,
    int missed,
  ) {

    if (total == 0) {
      return 100;
    }

    double score =
        (completed * 100) / total;

    score -= skipped * 3;

    score -= missed * 5;

    return score.clamp(0, 100);
  }

  //------------------------------------------------

  static String _mostSkippedCategory(
      List<Task> tasks) {

    final Map<String, int> counts = {};

    for (final task in tasks) {

      if (task.status != TaskStatus.skipped) {
        continue;
      }

      final key = task.category.name;

      counts[key] =
          (counts[key] ?? 0) + 1;
    }

    if (counts.isEmpty) {
      return "None";
    }

    return counts.entries.reduce(
      (a, b) =>
          a.value > b.value
              ? a
              : b,
    ).key;
  }

  //------------------------------------------------

  static String _mostCompletedCategory(
      List<Task> tasks) {

    final Map<String, int> counts = {};

    for (final task in tasks) {

      if (task.status != TaskStatus.completed) {
        continue;
      }

      final key = task.category.name;

      counts[key] =
          (counts[key] ?? 0) + 1;
    }

    if (counts.isEmpty) {
      return "None";
    }

    return counts.entries.reduce(
      (a, b) =>
          a.value > b.value
              ? a
              : b,
    ).key;
  }

  //------------------------------------------------

  static String _generateRecommendation(
    String skippedCategory,
    double score,
  ) {

    if (score > 90) {
      return
          "Excellent consistency. Keep your current schedule.";
    }

    if (skippedCategory == "fitness") {
      return
          "You often skip fitness tasks. Try scheduling them earlier.";
    }

    if (skippedCategory == "study") {
      return
          "Study sessions are frequently skipped. Break them into smaller sessions.";
    }

    if (score < 50) {
      return
          "Reduce your daily workload. Focus on fewer high-priority tasks.";
    }

    return
        "Maintain a balanced schedule and complete high-priority tasks first.";
  }
}