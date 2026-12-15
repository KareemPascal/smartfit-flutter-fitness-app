import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/activity_stats.dart';
import '../services/drive_service.dart';
import '../services/firestore_service.dart';

class ActivityViewModel extends ChangeNotifier {
  final DriveService _driveService = DriveService();
  final FirestoreService _db = FirestoreService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ActivityStats _stats = ActivityStats.initial();
  ActivityStats get stats => _stats;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isBackingUp = false;
  bool get isBackingUp => _isBackingUp;

  String? _backupMessage;
  String? get backupMessage => _backupMessage;

  StreamSubscription<User?>? _authSub;
  String? _uid;

  // Activity stats are user-scoped: clear them when the signed-in account changes.
  ActivityViewModel() {
    _authSub = _auth.authStateChanges().listen((user) {
      if (user?.uid == _uid) return;
      _uid = user?.uid;
      reset();
      if (user != null) loadTodayStats();
    });
  }

  void reset() {
    _stats = ActivityStats.initial();
    _backupMessage = null;
    _isLoading = false;
    _isBackingUp = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> loadTodayStats() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final todayStats = await _db.getDailyActivity(user.uid);
      // Discard if the account changed while loading.
      if (_auth.currentUser?.uid != user.uid) return;
      if (todayStats != null) {
        _stats = todayStats;

        // Sanitize: Detect if we have the old "Mock" data (750 cals, 5000 steps, 72 mins)
        // and reset it if found. This fixes the issue for users with dirty DB data.
        if (_stats.calories == 750 &&
            _stats.steps == 5000 &&
            _stats.activeMinutes == 72) {
          print("Detected Mock Data in DB, cleaning up...");
          _stats = ActivityStats.initial(); // Now returns 0s
          await _db.saveDailyActivity(user.uid, _stats);
        }
      } else {
        // First time today: Save initial stats to DB
        _stats = ActivityStats.initial();
        await _db.saveDailyActivity(user.uid, _stats);
      }
    } catch (e) {
      print('Error loading activity: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> backupToDrive() async {
    // Only back up stats that belong to the signed-in account.
    if (_auth.currentUser == null || _auth.currentUser!.uid != _uid) return;
    _isBackingUp = true;
    _backupMessage = "Backing up to Google Drive...";
    notifyListeners();

    try {
      final result = await _driveService.backupData(
        'smartfit_backup_${DateTime.now().millisecondsSinceEpoch}.json',
        _stats.toJson(),
      );

      _isBackingUp = false;
      if (result == "Success") {
        _backupMessage = "Backup Successful!";
      } else {
        _backupMessage = "Backup Failed: $result";
      }
      notifyListeners();
    } catch (e) {
      _isBackingUp = false;
      _backupMessage = "Error: $e";
      notifyListeners();
    }
  }

  // Clear message after showing snackbar
  void clearMessage() {
    _backupMessage = null;
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadTodayStats();
  }
}
