class Exercise {
  final String title;
  final List<String> sets;

  Exercise({required this.title, required this.sets});

  // Factory for potential JSON/DB
  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      title: json['title'] as String,
      sets: List<String>.from(json['sets']),
    );
  }

  Map<String, dynamic> toJson() => {'title': title, 'sets': sets};
}

class Workout {
  final String id;
  final String name;
  final String type; // e.g., "Push", "Pull", "Legs"
  final int durationMinutes;
  final int caloriesBurned;
  final List<Exercise> exercises;

  Workout({
    required this.id,
    required this.name,
    required this.type,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.exercises,
  });

  factory Workout.initial() {
    return Workout(
      id: '1',
      name: "Today’s Workout",
      type: "Push",
      durationMinutes: 45,
      caloriesBurned: 450,
      exercises: [
        Exercise(
          title: 'Incline Barbell Bench Press',
          sets: ['12–10 Reps', '10–8 Reps', '8–6 Reps', '6 Reps'],
        ),
        Exercise(
          title: 'Flat Dumbbell Bench Press',
          sets: ['12–10 Reps', '10–8 Reps', '8–6 Reps', '6 Reps'],
        ),
        Exercise(
          title: 'Dumbbell Flyes',
          sets: ['12–10 Reps', '10–8 Reps', '8–6 Reps', '6 Reps'],
        ),
        Exercise(
          title: 'Overhead Press',
          sets: ['12–10 Reps', '10–8 Reps', '8–6 Reps', '6 Reps'],
        ),
        Exercise(
          title: 'Lateral Raises',
          sets: ['12–10 Reps', '10–8 Reps', '8–6 Reps'],
        ),
        Exercise(
          title: 'Triceps Pushdowns',
          sets: ['12–10 Reps', '10–8 Reps', '8–6 Reps'],
        ),
        Exercise(
          title: 'Overhead Triceps Extensions',
          sets: ['12–10 Reps', '10–8 Reps', '8–6 Reps'],
        ),
      ],
    );
  }
}
