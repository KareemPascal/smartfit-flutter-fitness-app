class User {
  String? name;
  String? email;
  int? age;
  double? weight;
  double? height;
  bool isMale;
  bool isFemale;
  Map<String, bool> goals;
  Map<String, bool> workoutFrequency;
  bool consentGiven;

  // New Dynamic Fields
  String level; // Beginner, Intermediate, Advanced
  int totalWorkoutsCompleted;
  String? currentPlanId;
  double? bodyFat;
  double? muscleMass;

  User({
    this.name,
    this.email,
    this.age,
    this.weight,
    this.height,
    this.isMale = true,
    this.isFemale = false,
    Map<String, bool>? goals,
    Map<String, bool>? workoutFrequency,
    this.consentGiven = false,
    this.level = 'Beginner',
    this.totalWorkoutsCompleted = 0,
    this.currentPlanId,
    this.bodyFat,
    this.muscleMass,
  }) : goals = Map.of(
         goals ??
             {'Lose Weight': false, 'Gain Muscle': false, 'Keep Fit': false},
       ),
       workoutFrequency = Map.of(
         workoutFrequency ??
             {
               '2_days': false,
               '3_days': false,
               '4_days': false,
               '6_days': false,
               '5_days': false,
             },
       );

  bool get isValidHelper =>
      (name?.isNotEmpty ?? false) &&
      (age != null) &&
      (weight != null) &&
      (height != null);

  int get trainingDaysPerWeek {
    if (workoutFrequency.containsKey('2_days') && workoutFrequency['2_days']!)
      return 2;
    if (workoutFrequency.containsKey('3_days') && workoutFrequency['3_days']!)
      return 3;
    if (workoutFrequency.containsKey('4_days') && workoutFrequency['4_days']!)
      return 4;
    if (workoutFrequency.containsKey('5_days') && workoutFrequency['5_days']!)
      return 5;
    if (workoutFrequency.containsKey('6_days') && workoutFrequency['6_days']!)
      return 6;
    return 3; // Default
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'age': age,
      'weight': weight,
      'height': height,
      'isMale': isMale,
      'isFemale': isFemale,
      'goals': goals,
      'workoutFrequency': workoutFrequency,
      'consentGiven': consentGiven,
      'level': level,
      'totalWorkoutsCompleted': totalWorkoutsCompleted,
      'currentPlanId': currentPlanId,
      'bodyFat': bodyFat,
      'muscleMass': muscleMass,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      name: json['name'],
      email: json['email'],
      age: json['age'],
      weight: (json['weight'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
      isMale: json['isMale'] ?? false,
      isFemale: json['isFemale'] ?? false,
      workoutFrequency:
          (json['workoutFrequency'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v as bool),
          ) ??
          {
            '2_days': false,
            '3_days': false,
            '4_days': false,
            '6_days': false,
            '5_days': false,
          },
      goals:
          (json['goals'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v as bool),
          ) ??
          {'Lose Weight': false, 'Gain Muscle': false, 'Keep Fit': false},
      // Consent is never inferred: legacy accounts are asked explicitly.
      consentGiven: json['consentGiven'] == true,
      level: json['level'] ?? 'Beginner',
      totalWorkoutsCompleted: json['totalWorkoutsCompleted'] ?? 0,
      currentPlanId: json['currentPlanId'],
      bodyFat: (json['bodyFat'] as num?)?.toDouble(),
      muscleMass: (json['muscleMass'] as num?)?.toDouble(),
    );
  }
}
