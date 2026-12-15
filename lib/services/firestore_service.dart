import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/workout_plan.dart';
import '../models/activity_stats.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ================= USER PROFILE =================
  Future<void> saveUser(User user, String uid) async {
    // Merge so fields this model doesn't know about are never wiped.
    await _db.collection('users').doc(uid).set(user.toJson(), SetOptions(merge: true));
  }

  Future<User?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return User.fromJson(doc.data()!);
    }
    return null;
  }

  // ================= WORKOUT PLANS =================
  Future<void> savePlan(String uid, WorkoutPlan plan) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('generatedPlan')
        .doc('current')
        .set(plan.toJson());
  }

  Future<WorkoutPlan?> getCurrentPlan(String uid) async {
    final doc = await _db
        .collection('users')
        .doc(uid)
        .collection('generatedPlan')
        .doc('current')
        .get();

    if (doc.exists && doc.data() != null) {
      return WorkoutPlan.fromJson(doc.data()!, doc.id);
    }
    return null;
  }

  // ================= WORKOUT DEFINITIONS =================
  Future<void> saveWorkoutTemplate(String uid, WorkoutTemplate workout) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('workouts')
        .doc(workout.id)
        .set(workout.toJson());
  }

  Future<List<WorkoutTemplate>> getWorkouts(String uid) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('workouts')
        .get();

    return snapshot.docs
        .map((doc) => WorkoutTemplate.fromJson(doc.data(), doc.id))
        .toList();
  }

  // ================= ACTIVITY STATS =================
  Future<void> saveDailyActivity(String uid, ActivityStats stats) async {
    // ID is today's date YYYY-MM-DD
    final dateId = DateTime.now().toIso8601String().split('T')[0];
    await _db
        .collection('users')
        .doc(uid)
        .collection('activity')
        .doc(dateId)
        .set(stats.toJson());
  }

  Future<ActivityStats?> getDailyActivity(String uid) async {
    final dateId = DateTime.now().toIso8601String().split('T')[0];
    final doc = await _db
        .collection('users')
        .doc(uid)
        .collection('activity')
        .doc(dateId)
        .get();

    if (doc.exists && doc.data() != null) {
      return ActivityStats.fromJson(doc.data()!);
    }
    return null;
  }

  // ================= HISTORY LOGS =================
  // ================= HISTORY LOGS =================
  Future<void> logSession(
    String uid,
    WorkoutSession session,
    int caloriesBurned,
  ) async {
    // Use a transaction to ensure atomic updates and level promotion
    await _db.runTransaction((transaction) async {
      // Read current user data
      final userRef = _db.collection('users').doc(uid);
      final userDoc = await transaction.get(userRef);

      if (!userDoc.exists) return;

      final currentWorkouts =
          (userDoc.data()?['totalWorkoutsCompleted'] ?? 0) as int;
      final newTotal = currentWorkouts + 1;
      final currentLevel = userDoc.data()?['level'] ?? 'Beginner';

      String newLevel = currentLevel;

      // Level Logic:
      // Beginner -> Intermediate (Threshold: 20)
      if (currentLevel == 'Beginner' && newTotal >= 21) {
        newLevel = 'Intermediate';
      }
      // Intermediate -> Advanced (Threshold: 50)
      else if (currentLevel == 'Intermediate' && newTotal >= 51) {
        newLevel = 'Advanced';
      }

      // 1. Add to History (cannot use transaction for .add but ok significantly)
      // We will do the history add outside or just independent.
      // Actually .add returns a Future<DocumentReference>, let's just do it normally outside scope
      // or use a specific doc ID if we wanted strict transactional history, but loose is fine.

      // 2. Update User Level & Count
      transaction.update(userRef, {
        'totalWorkoutsCompleted': newTotal,
        'level': newLevel,
      });

      // 3. Update Activity Stats
      final dateId = DateTime.now().toIso8601String().split('T')[0];
      final stepsEstimate = session.durationMinutes * 10;

      final activityRef = _db
          .collection('users')
          .doc(uid)
          .collection('activity')
          .doc(dateId);

      // Use set with merge in transaction
      transaction.set(activityRef, {
        'activeMinutes': FieldValue.increment(session.durationMinutes),
        'calories': FieldValue.increment(caloriesBurned),
        'totalCalories': FieldValue.increment(caloriesBurned),
        'steps': FieldValue.increment(stepsEstimate),
        'date': dateId,
      }, SetOptions(merge: true));
    });

    // Add to history collection (separate from transaction is acceptable for this app scale)
    await _db
        .collection('users')
        .doc(uid)
        .collection('history')
        .add(session.toJson());
  }

  Future<List<WorkoutSession>> getHistory(String uid) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('history')
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => WorkoutSession.fromJson(doc.data(), doc.id))
        .toList();
  }

  // ================= PERSONAL RECORDS =================
  Future<void> savePersonalRecords(
    String uid,
    Map<String, double> records,
  ) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('personalRecords')
        .doc('current')
        .set({'records': records});
  }

  Future<Map<String, double>> getPersonalRecords(String uid) async {
    final doc = await _db
        .collection('users')
        .doc(uid)
        .collection('personalRecords')
        .doc('current')
        .get();

    if (doc.exists && doc.data() != null) {
      final data = doc.data()!['records'] as Map<String, dynamic>?;
      if (data != null) {
        return data.map(
          (key, value) => MapEntry(key, (value as num).toDouble()),
        );
      }
    }
    return {};
  }

  // ================= WORKOUT DAY TRACKING =================
  Future<int> getCurrentWorkoutDay(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return doc.data()!['currentWorkoutDay'] ?? 1;
    }
    return 1;
  }

  Future<void> saveCurrentWorkoutDay(String uid, int day) async {
    await _db.collection('users').doc(uid).update({'currentWorkoutDay': day});
  }

  // ================= CHECK-INS =================
  Future<void> saveCheckIn(
    String uid,
    double weight,
    double muscleMassPercent,
    double fatPercent,
  ) async {
    final batch = _db.batch();

    // 1. Create Check-in Document
    final checkInRef = _db
        .collection('users')
        .doc(uid)
        .collection('checkins')
        .doc(); // Auto-ID

    batch.set(checkInRef, {
      'date': FieldValue.serverTimestamp(),
      'weight': weight,
      'muscleMassPercent': muscleMassPercent,
      'fatPercent': fatPercent,
    });

    // 2. Update User Profile with new stats
    final userRef = _db.collection('users').doc(uid);
    batch.update(userRef, {
      'weight': weight,
      'muscleMassPercent':
          muscleMassPercent, // Add these to user model later if needed mainly for display
      'bodyFatPercent': fatPercent,
      'lastCheckInDate': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}
