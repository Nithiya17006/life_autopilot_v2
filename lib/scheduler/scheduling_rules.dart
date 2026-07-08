class SchedulingRules {
  // ---------------- Working Hours ----------------

  static const int workStartHour = 7;
  static const int workEndHour = 22;

  // ---------------- Break Rules ----------------

  static const int breakAfterMinutes = 90;
  static const int breakDurationMinutes = 15;

  // ---------------- Priority Weights ----------------

  static const int highPriority = 100;
  static const int mediumPriority = 70;
  static const int lowPriority = 40;

  // ---------------- Deadline ----------------

  static const int overdueBonus = 200;
  static const int todayDeadlineBonus = 150;
  static const int tomorrowDeadlineBonus = 100;
  static const int weekDeadlineBonus = 70;
  static const int futureDeadlineBonus = 30;

  // ---------------- Missed Tasks ----------------

  static const int missedMultiplier = 30;

  // ---------------- Fixed Tasks ----------------

  static const int fixedTaskBonus = 40;

  // ---------------- Categories ----------------

  static const int studyBonus = 20;
  static const int workBonus = 15;
  static const int healthBonus = 12;
  static const int fitnessBonus = 10;
  static const int personalBonus = 5;
  static const int shoppingBonus = 2;
}