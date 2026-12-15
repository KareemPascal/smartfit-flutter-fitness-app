import 'dart:async';
import 'package:flutter/material.dart';

import 'package:firebase_auth/firebase_auth.dart';
import '../models/workout_plan.dart';
import '../services/firestore_service.dart';

class WorkoutViewModel extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  WorkoutTemplate? _currentWorkout;
  WorkoutTemplate? get currentWorkout => _currentWorkout;

  WorkoutPlan? _currentPlan;
  WorkoutPlan? get currentPlan => _currentPlan;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _currentDayIndex = 1; // Track current day in the split cycle

  StreamSubscription<User?>? _authSub;
  String? _uid;

  // Data is user-scoped: clear it whenever the signed-in account changes so a
  // second user on the same device never sees the previous user's plan.
  WorkoutViewModel() {
    _authSub = _auth.authStateChanges().listen((user) {
      if (user?.uid == _uid) return;
      _uid = user?.uid;
      reset();
      if (user != null) _loadData();
    });
  }

  void reset() {
    _currentWorkout = null;
    _currentPlan = null;
    _currentDayIndex = 1;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    // Load into locals and only publish if the same account is still signed
    // in after every await (the user may log out / switch mid-load).
    final uid = user.uid;
    bool stale() => _auth.currentUser?.uid != uid;
    try {
      final plan = await _db.getCurrentPlan(uid);
      if (stale()) return;

      WorkoutTemplate? workout;
      int dayIndex = 1;
      if (plan != null) {
        dayIndex = await _db.getCurrentWorkoutDay(uid);
        final allWorkouts = await _db.getWorkouts(uid);
        if (stale()) return;

        if (dayIndex > plan.schedule.length) dayIndex = 1;
        final workoutId = plan.schedule[dayIndex.toString()];
        if (workoutId != null && allWorkouts.isNotEmpty) {
          workout = allWorkouts.firstWhere((w) => w.id == workoutId, orElse: () => allWorkouts.first);
        } else if (allWorkouts.isNotEmpty) {
          workout = allWorkouts.first;
        }
      }
      _currentPlan = plan;
      _currentDayIndex = dayIndex;
      _currentWorkout = workout;
    } catch (e) {
      debugPrint('Error loading workout data: ${e.runtimeType}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void refresh() {
    _loadData();
  }

  Future<bool> completeWorkout() async {
    final user = _auth.currentUser;
    if (user == null || _currentWorkout == null) return false;

    _isLoading = true;
    notifyListeners();

    bool isEndOfSplit = false;

    try {
      // Create Session from Template
      final completedExercises = _currentWorkout!.exercises.map((e) {
        return Exercise(name: e.name, sets: e.sets, reps: e.reps, weight: 50.0);
      }).toList();

      final session = WorkoutSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        workoutId: _currentWorkout!.id,
        workoutName: _currentWorkout!.name,
        date: DateTime.now(),
        durationMinutes: _currentWorkout!.durationMinutes,
        totalVolume: 0,
        exercisesCompleted: completedExercises,
      );

      await _db.logSession(
        user.uid,
        session,
        _currentWorkout!.caloriesBurnedEstimate,
      );

      // Check if this was the last day
      final scheduleLength = _currentPlan?.schedule.length ?? 3;
      if (_currentDayIndex >= scheduleLength) {
        isEndOfSplit = true;
      }

      // Advance to next day in the split
      _currentDayIndex = (_currentDayIndex % scheduleLength) + 1;

      // Save the new day index to Firestore
      await _db.saveCurrentWorkoutDay(user.uid, _currentDayIndex);

      // Reload to get the next workout
      await _loadData();

      print("Workout Completed! Advanced to day $_currentDayIndex");
    } catch (e) {
      print("Complete Workout Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return isEndOfSplit;
  }

  Future<void> skipRestDay() async {
    final user = _auth.currentUser;
    if (user == null || _currentPlan == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final scheduleLength = _currentPlan!.schedule.length;

      // Advance to next day in the split
      _currentDayIndex = (_currentDayIndex % scheduleLength) + 1;

      // Save the new day index to Firestore
      await _db.saveCurrentWorkoutDay(user.uid, _currentDayIndex);

      // Reload to get the next workout
      await _loadData();

      print("Rest Day Skipped! Advanced to day $_currentDayIndex");
    } catch (e) {
      print("Skip Rest Day Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
