class Insight {
  final int totalTasks;

  final int completedTasks;

  final int skippedTasks;

  final int missedTasks;

  final double completionRate;

  final double productivityScore;

  final int currentStreak;

  final String mostSkippedCategory;

  final String mostProductiveCategory;

  final String aiRecommendation;

  const Insight({
    required this.totalTasks,
    required this.completedTasks,
    required this.skippedTasks,
    required this.missedTasks,
    required this.completionRate,
    required this.productivityScore,
    required this.currentStreak,
    required this.mostSkippedCategory,
    required this.mostProductiveCategory,
    required this.aiRecommendation,
  });
}