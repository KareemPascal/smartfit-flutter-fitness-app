import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/workout_plan.dart';

import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../services/workout_generator.dart';
import '../services/drive_service.dart';
import '../models/activity_stats.dart';

class UserViewModel extends ChangeNotifier {
  User _user = User();
  User get user => _user;

  // Login State
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  final auth.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final DriveService? _driveService;
  final FirestoreService _firestoreService;

  UserViewModel({
    auth.FirebaseAuth? authInstance,
    FirebaseFirestore? firestoreInstance,
    DriveService? driveService,
    FirestoreService? firestoreService,
  }) : _auth = authInstance ?? auth.FirebaseAuth.instance,
       _firestore = firestoreInstance ?? FirebaseFirestore.instance,
       _driveService = driveService,
       _firestoreService = firestoreService ?? FirestoreService() {
    // Clear all user-scoped state whenever the session ends or the account
    // changes, including sign-outs that don't go through logout().
    _authSub = _auth.authStateChanges().listen((u) {
      if (u?.uid != _profileUid) _clearUserState();
    });
  }

  StreamSubscription<auth.User?>? _authSub;

  void _clearUserState() {
    _user = User();
    _profileUid = null;
    _profileLoaded = false;
    _history = [];
    _personalRecords = {};
    _thisMonthCount = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void resetState() {
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// Returns true only if BOTH the Google/Drive and the Firebase sessions
  /// were ended, so the UI can warn and offer a retry otherwise.
  Future<bool> logout() async {
    var googleSignedOut = true;
    // Each sign-out in its own try, so one failing can't skip the other and
    // leave a Google/Drive session alive on a shared device.
    try {
      await (_driveService ?? DriveService()).signOut();
    } catch (e) {
      googleSignedOut = false;
      debugPrint('Google sign-out failed: ${e.runtimeType}');
    }
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('Firebase sign-out failed: ${e.runtimeType}');
    }
    // Clear local user data either way; other view models clear themselves via
    // authStateChanges(). Report failure if the Firebase session is still live,
    // so the UI never pretends the user is signed out.
    _clearUserState();
    return googleSignedOut && _auth.currentUser == null;
  }

  // Check if profile is fully set up
  bool get isProfileComplete {
    // Consent is part of completeness: accounts without it are routed to the
    // profile screen once to give it (saveProfile persists the flag).
    return _user.consentGiven &&
        (_user.name?.isNotEmpty ?? false) &&
        (_user.age ?? 0) > 0 &&
        (_user.weight ?? 0) > 0 &&
        (_user.height ?? 0) > 0;
  }

  // Personal Info State Helper
  // Note: typically we might use separate ViewModels for Login vs Profile,
  // but for a small app, a shared UserViewModel is fine.

  // Login with Firebase
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Authenticate with longer timeout
      final credential = await _auth
          .signInWithEmailAndPassword(email: email, password: password)
          .timeout(const Duration(seconds: 30));

      // 2. Load Profile (fail-safe)
      if (credential.user != null) {
        await loadUserProfile(credential.user!.uid);
      }

      return true;
    } on TimeoutException {
      _errorMessage = 'Connection timeout. Please check your internet.';
      print('Login Timeout Error');
      return false;
    } on auth.FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e);
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('network') ||
          errorStr.contains('connection') ||
          errorStr.contains('timeout') ||
          errorStr.contains('unreachable')) {
        _errorMessage = 'Network error. Please check your connection.';
      } else {
        _errorMessage = 'Login failed. Please try again.';
      }
      print('Login Exception: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Explicitly public for Main Wrapper to call
  // Which account the in-memory profile belongs to. A session can end without
  // logout() (token expiry, account deleted), so never reuse another uid's data.
  String? _profileUid;

  // True once the profile was read successfully OR confirmed not to exist.
  // A failed read must never be followed by a save, or the blank form would
  // overwrite the user's real profile.
  bool _profileLoaded = false;
  bool get profileLoadFailed => _profileUid != null && !_profileLoaded;

  User _freshUserFor(String uid) {
    final current = _auth.currentUser;
    return User(email: current?.email, name: current?.displayName);
  }

  Future<void> loadUserProfile(String uid) async {
    if (_profileUid != uid) {
      _user = _freshUserFor(uid);
      _history = [];
      _personalRecords = {};
      _thisMonthCount = 0;
      _profileUid = uid;
    }
    _profileLoaded = false;
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      final records = await _firestoreService.getPersonalRecords(uid);
      if (_auth.currentUser?.uid != uid) return; // account changed mid-load

      if (doc.exists && doc.data() != null) {
        _user = User.fromJson(doc.data()!);
      } else {
        // No profile yet (new sign-up): keep what sign-in just set for THIS
        // uid (anything from another account was reset above).
        _user.email = _auth.currentUser?.email;
      }
      _personalRecords = records;
      _profileLoaded = true;
    } catch (e) {
      debugPrint('Firestore load failed: ${e.runtimeType}');
      if (_auth.currentUser?.uid != uid) return;
      _user.email = _auth.currentUser?.email;
      _errorMessage = 'Could not load your profile. Check your connection and sign in again.';
    }

    // 3. Load History Stats (Async, don't block UI too long)
    fetchHistory();
    notifyListeners();
  }

  String _mapFirebaseError(auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This user has been disabled.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }

  // Sign Up with Firebase
  Future<bool> signUp(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Create Firebase Auth account - increased timeout for slower connections
      final credential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password)
          .timeout(const Duration(seconds: 30));

      if (credential.user != null) {
        _user.email = email;

        // Create initial minimal profile in Firestore
        try {
          await _firestoreService
              .saveUser(User(email: email), credential.user!.uid)
              .timeout(const Duration(seconds: 10));
          print(
            'User document created successfully for: ${credential.user!.uid}',
          );
        } catch (e) {
          print('SignUp Firestore Creation Error: $e');
          // Auth account exists, profile will be created when they complete Personal Info
        }

        // Sign out so user has to log in manually
        await _auth.signOut();
      }

      return true;
    } on TimeoutException {
      _errorMessage =
          'Connection timeout. Please check your internet and try again.';
      print('SignUp Timeout Error');
      return false;
    } on auth.FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Authentication failed.';
      print('Firebase SignUp Error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      // Check if it's a network-related error
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('network') ||
          errorStr.contains('connection') ||
          errorStr.contains('timeout') ||
          errorStr.contains('unreachable')) {
        _errorMessage = 'Config Error: Update google-services.json with SHA-1.';
      } else if (errorStr.contains('recaptcha')) {
        _errorMessage = 'Verification Failed: Update google-services.json.';
      } else {
        _errorMessage = 'Signup failed. Please try again.';
      }
      print('SignUp Error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Google Sign-In
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Trigger Google Sign In Flow via DriveService
      // Use injected service if available (for testing), otherwise create new
      final driveService = _driveService ?? DriveService();
      final googleUser = await driveService.signIn();

      if (googleUser == null) {
        // User cancelled
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // 2. Obtain Auth Details
      final googleAuth = await googleUser.authentication;

      // 3. Create Firebase Credential
      final credential = auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Sign in to Firebase
      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser != null) {
        // 5. Check if user exists in Firestore
        final doc = await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();

        if (!doc.exists) {
          // New User - Create default profile (same as SignUp)
          _user.email = firebaseUser.email;
          _user.name = firebaseUser.displayName; // Use Google name if available

          try {
            await _firestoreService.saveUser(
              User(email: firebaseUser.email, name: firebaseUser.displayName),
              firebaseUser.uid,
            );
          } catch (e) {
            print('Google SignUp Firestore Creation Error: $e');
          }
        }

        // Load Profile (whether new or existing)
        await loadUserProfile(firebaseUser.uid);
      }

      return true;
    } on auth.FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Google Sign-In failed.';
      print('Firebase Google Sign-In Error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      // Show actual error for debugging
      _errorMessage = 'Google Sign-In Info: $e';
      print('Google Sign-In Exception: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save Configured Profile (Called from Personal Info)
  /// Returns false (and saves nothing) without the user's consent to store
  /// their health data.
  Future<bool> saveProfile() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      _errorMessage = 'You are signed out. Please sign in again.';
      return false;
    }
    if (!_user.consentGiven) {
      _errorMessage = 'Please give consent to store your profile data before continuing.';
      return false;
    }
    if (_profileUid == currentUser.uid && !_profileLoaded) {
      _errorMessage = 'Your saved profile could not be loaded, so saving now could overwrite it. '
          'Check your connection and sign in again.';
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      await _saveUserToFirestore(currentUser.uid)
          .timeout(const Duration(seconds: 10));
      _errorMessage = null;
      return true;
    } catch (e) {
      debugPrint('Save Profile Error: ${e.runtimeType}');
      _errorMessage = 'Could not save your profile. Check your connection and try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveUserToFirestore(String uid) async {
    // 1. Generate Dynamic Plan based on current profile
    final generated = WorkoutGenerator.generate(_user);
    _user.currentPlanId = generated.plan.id;

    // 2. Save User Profile
    await _firestoreService.saveUser(_user, uid);

    // 3. Save Generated Plan & Workouts
    await _firestoreService.savePlan(uid, generated.plan);
    for (final w in generated.workouts) {
      await _firestoreService.saveWorkoutTemplate(uid, w);
    }

    // 4. For new users (0 workouts), reset today's activity to avoid orphaned data
    if (_user.totalWorkoutsCompleted == 0) {
      await _firestoreService.saveDailyActivity(uid, ActivityStats.initial());
    }
  }

  void updateName(String name) {
    _user.name = name;
    notifyListeners();
  }

  void updateAge(String age) {
    _user.age = int.tryParse(age);
    notifyListeners();
  }

  void updateWeight(String weight) {
    _user.weight = double.tryParse(weight);
    notifyListeners();
  }

  void updateHeight(String height) {
    _user.height = double.tryParse(height);
    notifyListeners();
  }

  void setGender({required bool male}) {
    _user.isMale = male;
    _user.isFemale = !male;
    notifyListeners();
  }

  void setFrequency(String key) {
    // Enforce single selection
    print("Setting frequency to: $key");
    _user.workoutFrequency.updateAll((k, v) => k == key);
    notifyListeners();
  }

  void setGoal(String key) {
    // Enforce single selection
    print("Setting goal to: $key");
    _user.goals.updateAll((k, v) => k == key);
    notifyListeners();
  }

  void setConsent(bool value) {
    _user.consentGiven = value;
    notifyListeners();
  }

  // History Stats
  List<WorkoutSession> _history = [];
  List<WorkoutSession> get history => _history;

  Map<String, double> _personalRecords = {};
  Map<String, double> get personalRecords => _personalRecords;

  int _thisMonthCount = 0;
  int get thisMonthCount => _thisMonthCount;

  Future<void> fetchHistory() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      final history = await _firestoreService.getHistory(uid);
      if (_auth.currentUser?.uid != uid) return;
      _history = history;
      _calculateStats();
      notifyListeners();
    } catch (e) {
      print('Fetch History Error: $e');
    }
  }

  void _calculateStats() {
    final now = DateTime.now();
    _thisMonthCount = 0;
    _personalRecords = {};

    for (final session in _history) {
      // Month Count
      if (session.date.year == now.year && session.date.month == now.month) {
        _thisMonthCount++;
      }

      // PRs
      for (final exercise in session.exercisesCompleted) {
        if (exercise.weight != null) {
          final currentMax = _personalRecords[exercise.name] ?? 0;
          if (exercise.weight! > currentMax) {
            _personalRecords[exercise.name] = exercise.weight!;
          }
        }
      }
    }
  }

  /// Increment personal records by 5kg for completed exercises
  Future<void> incrementPersonalRecords(List<String> exerciseNames) async {
    for (final name in exerciseNames) {
      final currentPR = _personalRecords[name] ?? 0;
      _personalRecords[name] = currentPR + 5.0; // Add 5kg
    }

    // Save to Firestore
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.savePersonalRecords(uid, _personalRecords);
    }

    notifyListeners();
  }

  // ================= CHECK-IN LOGIC =================
  bool shouldTriggerCheckIn() {
    if (_user.totalWorkoutsCompleted == 0) return false;
    final frequency = _user.trainingDaysPerWeek;
    if (frequency <= 0) return false;

    // Trigger if total completed is a multiple of frequency (e.g. 5, 10, 15 for 5-day week)
    return (_user.totalWorkoutsCompleted % frequency) == 0;
  }

  Future<void> saveCheckIn(double weight, double muscle, double fat) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    if (!_user.consentGiven) {
      throw StateError('Consent to store health data is required. Enable it in your profile.');
    }

    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.saveCheckIn(uid, weight, muscle, fat);

      // Update local state immediately
      _user.weight = weight;
      _user.muscleMass = muscle;
      _user.bodyFat = fat;

      notifyListeners();
    } catch (e) {
      print('Save Check-in Error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
