import '../models/user.dart';
import '../models/workout_plan.dart';

class WorkoutGenerator {
  /// Generates a plan and a list of specific workouts based on the user's profile.
  static GeneratedData generate(User user) {
    // 1. Determine Split based on frequency
    bool is2Day = user.workoutFrequency['2_days'] == true;
    bool is4Day = user.workoutFrequency['4_days'] == true;
    bool is6Day = user.workoutFrequency['6_days'] == true;

    String splitName;
    Map<String, String> schedule;
    List<WorkoutTemplate> workouts;

    // 2. Determine Volume
    // 2. Determine Volume
    // Male: 4 sets. Female: 40% reduction -> 4 * 0.6 = 2.4 -> 2 sets
    int defaultSets = user.isMale ? 4 : 2;
    Map<String, dynamic> volumeSettings = {
      'setsPerExercise': defaultSets,
      'repRange': '8-12',
    };

    if (is2Day) {
      // Upper/Lower Split
      splitName = 'Upper/Lower Split';
      schedule = {'1': 'upper', '2': 'lower'};
      workouts = _generateUpperLower(defaultSets);
    } else if (is6Day) {
      // Arnold Split
      splitName = 'Arnold Split';
      schedule = {
        '1': 'chest_back',
        '2': 'shoulders_arms',
        '3': 'legs',
        '4': 'chest_back',
        '5': 'shoulders_arms',
        '6': 'legs',
      };
      workouts = _generateArnoldSplit(defaultSets);
    } else if (is4Day) {
      // 4 Day Split: Chest/Tri, Back/Bi, Legs, Shoulders/Abs
      splitName = 'Pro Split';
      schedule = {
        '1': 'chest_tri',
        '2': 'back_bi',
        '3': 'legs',
        '4': 'shoulders_abs',
      };
      workouts = _generateProSplit(defaultSets);
    } else {
      // Default 3 Day Split: Push, Pull, Legs
      splitName = 'PPL';
      schedule = {'1': 'push', '2': 'pull', '3': 'legs'};
      workouts = _generatePPL(defaultSets);
    }

    // 3. Create Plan Object
    final plan = WorkoutPlan(
      id: 'current',
      splitName: splitName,
      schedule: schedule,
      volumeSettings: volumeSettings,
    );

    return GeneratedData(plan: plan, workouts: workouts);
  }

  static List<WorkoutTemplate> _generatePPL(int sets) {
    return [
      WorkoutTemplate(
        id: 'push',
        name: 'Push Day',
        type: 'Strength',
        durationMinutes: 60,
        caloriesBurnedEstimate: 450,
        exercises: [
          Exercise(name: 'Bench Press', sets: sets, reps: '8-12'),
          Exercise(name: 'Overhead Press', sets: sets, reps: '8-12'),
          Exercise(name: 'Incline Dumbbell Press', sets: sets, reps: '10-12'),
          Exercise(name: 'Tricep Pushdowns', sets: sets, reps: '12-15'),
          Exercise(name: 'Lateral Raises', sets: sets, reps: '15-20'),
        ],
      ),
      WorkoutTemplate(
        id: 'pull',
        name: 'Pull Day',
        type: 'Strength',
        durationMinutes: 60,
        caloriesBurnedEstimate: 450,
        exercises: [
          Exercise(name: 'Deadlift', sets: sets, reps: '5-8'),
          Exercise(name: 'Pullups', sets: sets, reps: 'AMRAP'),
          Exercise(name: 'Barbell Row', sets: sets, reps: '8-10'),
          Exercise(name: 'Face Pulls', sets: sets, reps: '15-20'),
          Exercise(name: 'Bicep Curls', sets: sets, reps: '12-15'),
        ],
      ),
      WorkoutTemplate(
        id: 'legs',
        name: 'Leg Day',
        type: 'Strength',
        durationMinutes: 60,
        caloriesBurnedEstimate: 500,
        exercises: [
          Exercise(name: 'Squat', sets: sets, reps: '6-10'),
          Exercise(name: 'Leg Press', sets: sets, reps: '10-12'),
          Exercise(name: 'Romanian Deadlift', sets: sets, reps: '10-12'),
          Exercise(name: 'Leg Extensions', sets: sets, reps: '15-20'),
          Exercise(name: 'Calf Raises', sets: sets, reps: '20-25'),
        ],
      ),
    ];
  }

  static List<WorkoutTemplate> _generateProSplit(int sets) {
    return [
      WorkoutTemplate(
        id: 'chest_tri',
        name: 'Chest & Triceps',
        type: 'Hypertrophy',
        durationMinutes: 65,
        caloriesBurnedEstimate: 500,
        exercises: [
          Exercise(name: 'Bench Press', sets: sets, reps: '8-10'),
          Exercise(name: 'Incline Dumbbell Press', sets: sets, reps: '10-12'),
          Exercise(name: 'Cable Flys', sets: sets, reps: '12-15'),
          Exercise(name: 'Skullcrushers', sets: sets, reps: '10-12'),
          Exercise(name: 'Tricep Dips', sets: sets, reps: 'AMRAP'),
        ],
      ),
      WorkoutTemplate(
        id: 'back_bi',
        name: 'Back & Biceps',
        type: 'Hypertrophy',
        durationMinutes: 65,
        caloriesBurnedEstimate: 500,
        exercises: [
          Exercise(name: 'Lat Pulldown', sets: sets, reps: '10-12'),
          Exercise(name: 'Seated Row', sets: sets, reps: '10-12'),
          Exercise(name: 'Dumbbell Row', sets: sets, reps: '10-12'),
          Exercise(name: 'Barbell Curl', sets: sets, reps: '10-12'),
          Exercise(name: 'Hammer Curls', sets: sets, reps: '12-15'),
        ],
      ),
      WorkoutTemplate(
        id: 'shoulders_abs',
        name: 'Shoulders & Abs',
        type: 'Hypertrophy',
        durationMinutes: 55,
        caloriesBurnedEstimate: 400,
        exercises: [
          Exercise(name: 'Overhead Press', sets: sets, reps: '8-10'),
          Exercise(name: 'Lateral Raises', sets: sets, reps: '15-20'),
          Exercise(name: 'Front Raises', sets: sets, reps: '12-15'),
          Exercise(name: 'Plank', sets: 3, reps: '60s'),
          Exercise(name: 'Leg Raises', sets: 3, reps: '15-20'),
        ],
      ),
      WorkoutTemplate(
        id: 'legs',
        name: 'Leg Day',
        type: 'Strength',
        durationMinutes: 60,
        caloriesBurnedEstimate: 550,
        exercises: [
          Exercise(name: 'Squat', sets: sets, reps: '6-10'),
          Exercise(name: 'Leg Press', sets: sets, reps: '10-12'),
          Exercise(name: 'Lunges', sets: sets, reps: '12-15'),
          Exercise(name: 'Leg Curls', sets: sets, reps: '12-15'),
        ],
      ),
    ];
  }

  static List<WorkoutTemplate> _generateUpperLower(int sets) {
    return [
      WorkoutTemplate(
        id: 'upper',
        name: 'Upper Body',
        type: 'Strength',
        durationMinutes: 70,
        caloriesBurnedEstimate: 500,
        exercises: [
          Exercise(name: 'Bench Press', sets: sets, reps: '6-8'),
          Exercise(name: 'Overhead Press', sets: sets, reps: '6-8'),
          Exercise(name: 'Barbell Row', sets: sets, reps: '8-10'),
          Exercise(name: 'Lat Pulldown', sets: sets, reps: '10-12'),
          Exercise(name: 'Bicep Curls', sets: sets, reps: '10-12'),
          Exercise(name: 'Tricep Pushdowns', sets: sets, reps: '12-15'),
        ],
      ),
      WorkoutTemplate(
        id: 'lower',
        name: 'Lower Body',
        type: 'Strength',
        durationMinutes: 70,
        caloriesBurnedEstimate: 550,
        exercises: [
          Exercise(name: 'Squat', sets: sets, reps: '5-8'),
          Exercise(name: 'Romanian Deadlift', sets: sets, reps: '8-10'),
          Exercise(name: 'Leg Press', sets: sets, reps: '10-12'),
          Exercise(name: 'Leg Curls', sets: sets, reps: '12-15'),
          Exercise(name: 'Calf Raises', sets: sets, reps: '15-20'),
        ],
      ),
    ];
  }

  static List<WorkoutTemplate> _generateArnoldSplit(int sets) {
    return [
      WorkoutTemplate(
        id: 'chest_back',
        name: 'Chest & Back',
        type: 'Hypertrophy',
        durationMinutes: 75,
        caloriesBurnedEstimate: 550,
        exercises: [
          Exercise(name: 'Bench Press', sets: sets, reps: '8-10'),
          Exercise(name: 'Incline Dumbbell Press', sets: sets, reps: '10-12'),
          Exercise(name: 'Lat Pulldown', sets: sets, reps: '10-12'),
          Exercise(name: 'Barbell Row', sets: sets, reps: '8-10'),
          Exercise(name: 'Cable Flys', sets: sets, reps: '12-15'),
          Exercise(name: 'Face Pulls', sets: sets, reps: '15-20'),
        ],
      ),
      WorkoutTemplate(
        id: 'shoulders_arms',
        name: 'Shoulders & Arms',
        type: 'Hypertrophy',
        durationMinutes: 65,
        caloriesBurnedEstimate: 450,
        exercises: [
          Exercise(name: 'Overhead Press', sets: sets, reps: '8-10'),
          Exercise(name: 'Lateral Raises', sets: sets, reps: '12-15'),
          Exercise(name: 'Barbell Curl', sets: sets, reps: '10-12'),
          Exercise(name: 'Tricep Pushdowns', sets: sets, reps: '12-15'),
          Exercise(name: 'Hammer Curls', sets: sets, reps: '10-12'),
          Exercise(name: 'Skullcrushers', sets: sets, reps: '10-12'),
        ],
      ),
      WorkoutTemplate(
        id: 'legs',
        name: 'Legs',
        type: 'Hypertrophy',
        durationMinutes: 70,
        caloriesBurnedEstimate: 600,
        exercises: [
          Exercise(name: 'Squat', sets: sets, reps: '8-10'),
          Exercise(name: 'Leg Press', sets: sets, reps: '12-15'),
          Exercise(name: 'Romanian Deadlift', sets: sets, reps: '10-12'),
          Exercise(name: 'Leg Extensions', sets: sets, reps: '15-20'),
          Exercise(name: 'Leg Curls', sets: sets, reps: '12-15'),
          Exercise(name: 'Calf Raises', sets: sets, reps: '20-25'),
        ],
      ),
    ];
  }
}

class GeneratedData {
  final WorkoutPlan plan;
  final List<WorkoutTemplate> workouts;

  GeneratedData({required this.plan, required this.workouts});
}
