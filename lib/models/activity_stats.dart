class ActivityStats {
  final int steps;
  final int stepGoal;
  final int calories;
  final int calorieGoal;
  final int activeMinutes;
  final int activeMinuteGoal;
  final String activeMinutesSubtitle;
  final int totalCalories;
  final String totalCaloriesSubtitle;

  ActivityStats({
    required this.steps,
    required this.stepGoal,
    required this.calories,
    required this.calorieGoal,
    required this.activeMinutes,
    required this.activeMinuteGoal,
    required this.activeMinutesSubtitle,
    required this.totalCalories,
    required this.totalCaloriesSubtitle,
  });

  // Factory to create default/dummy data for now
  factory ActivityStats.initial() {
    return ActivityStats(
      steps: 0,
      stepGoal: 5000,
      calories: 0,
      calorieGoal: 750,
      activeMinutes: 0,
      activeMinuteGoal: 60,
      activeMinutesSubtitle: 'No activity yet',
      totalCalories: 0,
      totalCaloriesSubtitle: 'Training + BMR',
    );
  }

  factory ActivityStats.fromJson(Map<String, dynamic> json) {
    return ActivityStats(
      steps: json['steps'] ?? 0,
      stepGoal: json['stepGoal'] ?? 5000,
      calories: json['calories'] ?? 0,
      calorieGoal: json['calorieGoal'] ?? 750,
      activeMinutes: json['activeMinutes'] ?? 0,
      activeMinuteGoal: json['activeMinuteGoal'] ?? 60,
      activeMinutesSubtitle: json['activeMinutesSubtitle'] ?? 'Moderate',
      totalCalories: json['totalCalories'] ?? 0,
      totalCaloriesSubtitle: json['totalCaloriesSubtitle'] ?? 'From Activity',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': DateTime.now().toIso8601String(),
      'steps': steps,
      'stepGoal': stepGoal,
      'calories': calories,
      'calorieGoal': calorieGoal,
      'activeMinutes': activeMinutes,
      'activeMinuteGoal': activeMinuteGoal,
      'activeMinutesSubtitle': activeMinutesSubtitle,
      'totalCalories': totalCalories,
      'totalCaloriesSubtitle': totalCaloriesSubtitle,
    };
  }
}
