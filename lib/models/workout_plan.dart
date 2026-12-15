import 'package:cloud_firestore/cloud_firestore.dart';

// Represents the High-level plan (PPL, Pro Split)
class WorkoutPlan {
  final String id;
  final String splitName; // "PPL", "Pro Split"
  final Map<String, String> schedule; // "1": "Push", "2": "Pull"
  final Map<String, dynamic> volumeSettings; // "sets": 3, "reps": "8-12"

  WorkoutPlan({
    required this.id,
    required this.splitName,
    required this.schedule,
    required this.volumeSettings,
  });

  factory WorkoutPlan.fromJson(Map<String, dynamic> json, String id) {
    return WorkoutPlan(
      id: id,
      splitName: json['splitName'] ?? 'Unknown Split',
      schedule: Map<String, String>.from(json['schedule'] ?? {}),
      volumeSettings: Map<String, dynamic>.from(json['volumeSettings'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'splitName': splitName,
      'schedule': schedule,
      'volumeSettings': volumeSettings,
    };
  }
}

// Represents a concrete workout definition (e.g. Push Day A)
class WorkoutTemplate {
  final String id;
  final String name;
  final String type; // Strength, Cardio
  final int durationMinutes;
  final int caloriesBurnedEstimate;
  final List<Exercise> exercises;

  WorkoutTemplate({
    required this.id,
    required this.name,
    required this.type,
    required this.durationMinutes,
    required this.caloriesBurnedEstimate,
    required this.exercises,
  });

  factory WorkoutTemplate.fromJson(Map<String, dynamic> json, String id) {
    return WorkoutTemplate(
      id: id,
      name: json['name'] ?? 'Untitled Workout',
      type: json['type'] ?? 'General',
      durationMinutes: json['durationMinutes'] ?? 0,
      caloriesBurnedEstimate: json['caloriesBurnedEstimate'] ?? 0,
      exercises:
          (json['exercises'] as List<dynamic>?)
              ?.map((e) => Exercise.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'durationMinutes': durationMinutes,
      'caloriesBurnedEstimate': caloriesBurnedEstimate,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }
}

// Represents a single completed session log
class WorkoutSession {
  final String id;
  final String workoutId;
  final String workoutName;
  final DateTime date;
  final int durationMinutes;
  final int totalVolume;
  final List<Exercise> exercisesCompleted;

  WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.date,
    required this.durationMinutes,
    required this.totalVolume,
    required this.exercisesCompleted,
  });

  factory WorkoutSession.fromJson(Map<String, dynamic> json, String id) {
    return WorkoutSession(
      id: id,
      workoutId: json['workoutId'] ?? '',
      workoutName: json['workoutName'] ?? 'Unknown Workout',
      date: (json['date'] as Timestamp).toDate(),
      durationMinutes: json['durationMinutes'] ?? 0,
      totalVolume: json['totalVolume'] ?? 0,
      exercisesCompleted:
          (json['exercises'] as List<dynamic>?)
              ?.map((e) => Exercise.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workoutId': workoutId,
      'workoutName': workoutName,
      'date': Timestamp.fromDate(date),
      'durationMinutes': durationMinutes,
      'totalVolume': totalVolume,
      'exercises': exercisesCompleted.map((e) => e.toJson()).toList(),
    };
  }
}

class Exercise {
  final String name;
  final int sets;
  final String reps;
  final double? weight; // Used for logging

  Exercise({
    required this.name,
    required this.sets,
    required this.reps,
    this.weight,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      name: json['name'] ?? '',
      sets: json['sets'] ?? 0,
      reps: json['reps'] ?? '0',
      weight: (json['weight'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'sets': sets, 'reps': reps, 'weight': weight};
  }
}
