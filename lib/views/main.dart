// lib/views/main.dart
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

// use relative imports because main.dart is inside the same folder
import './workouts.dart';
import './activity_tracker.dart';
import './my_splits.dart';
import './user_profile.dart';
import './login_screen.dart';
import './signup_screen.dart';
import './personal_info.dart';
import './find_gym.dart';

import 'package:provider/provider.dart';
import '../viewmodels/user_viewmodel.dart';
import '../viewmodels/activity_viewmodel.dart'; // Also providing ActivityViewModel globally for persistence if needed, or we can keep it local.
// Moving ActivityViewModel to global is safer for tab switching persistence.
import '../viewmodels/workout_viewmodel.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Configure Firebase Auth settings
  if (kDebugMode) {
    // Only for local testing with Firebase test phone numbers; release
    // builds always keep app verification on.
    await FirebaseAuth.instance.setSettings(appVerificationDisabledForTesting: true);
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserViewModel()),
        // Moving ActivityViewModel here to keep state when switching tabs
        ChangeNotifierProvider(create: (_) => ActivityViewModel()),
        ChangeNotifierProvider(create: (_) => WorkoutViewModel()),
      ],
      child: const SmartFitApp(),
    ),
  );
}

class SmartFitApp extends StatelessWidget {
  const SmartFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFA9251A);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartFit',
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),

      // Start at AuthWrapper to determine destination
      home: const _AuthWrapper(),

      routes: {
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignUpScreen(),
        '/personal': (_) => const PersonalInfoScreen(),
        '/home': (_) => const HomePage(),
        '/workouts': (_) => const WorkoutsScreen(),
        '/activity': (_) => const ActivityTrackerScreen(),
        '/splits': (_) => const RecommendedSplitsScreen(),
        '/profile': (_) => const UserProfileScreen(),
        '/gym': (_) => const FindGymScreen(),
      },
    );
  }
}

class _AuthWrapper extends StatefulWidget {
  const _AuthWrapper();

  @override
  State<_AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<_AuthWrapper> {
  bool _hasCheckedInitialAuth = false;

  @override
  void initState() {
    super.initState();
    _checkAndClearAuth();
  }

  Future<void> _checkAndClearAuth() async {
    if (!_hasCheckedInitialAuth) {
      _hasCheckedInitialAuth = true;

      // DEVELOPMENT ONLY: Commented out to fix signup bug
      // This was causing new users to be logged in as existing users
      // Uncomment ONLY for testing login screen on first launch
      // await FirebaseAuth.instance.signOut();
      // print('Forced logout for testing - you will see login screen');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final user = snapshot.data;
          if (user == null) {
            return const LoginScreen();
          }
          // User is logged in, load profile data
          return const _ConfigLoader();
        }
        // Waiting for auth state
        return const Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFFA9251A)),
          ),
        );
      },
    );
  }
}

class _ConfigLoader extends StatefulWidget {
  const _ConfigLoader();

  @override
  State<_ConfigLoader> createState() => _ConfigLoaderState();
}

class _ConfigLoaderState extends State<_ConfigLoader> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final userVM = Provider.of<UserViewModel>(context, listen: false);
    final activityVM = Provider.of<ActivityViewModel>(context, listen: false);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await userVM.loadUserProfile(uid);
      await activityVM.loadTodayStats();

      // Refresh workouts/plan to ensure we have the latest generated plan (Fix for PPL default bug)
      final workoutVM = Provider.of<WorkoutViewModel>(context, listen: false);
      workoutVM.refresh();
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFA9251A)),
        ),
      );
    }

    // Check profile completion to decide route
    final userVM = Provider.of<UserViewModel>(context, listen: false);
    final isComplete = userVM.isProfileComplete;

    if (isComplete) {
      return const HomePage();
    } else {
      return const PersonalInfoScreen();
    }
  }
}

// ===================== HOME PAGE =====================
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final int _index = 0;
  Color get _red => const Color(0xFFA9251A);
  Color get _green => const Color(0xFF0D7227);
  Color get _orange => const Color(0xFFE5A93F);

  void _onTap(int i) {
    if (i == _index) return;
    switch (i) {
      case 0:
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/workouts');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/activity');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/splits');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/gym');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer3<UserViewModel, ActivityViewModel, WorkoutViewModel>(
          builder: (context, userVM, activityVM, workoutVM, child) {
            final user = userVM.user;
            final stats = activityVM.stats;
            final userName = user.name ?? "";
            final calProgress = (stats.calories / stats.calorieGoal).clamp(
              0.0,
              1.0,
            );
            final stepProgress = (stats.steps / stats.stepGoal).clamp(0.0, 1.0);

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Welcome Header
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Welcome back,',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white60,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  userName.isNotEmpty ? userName : 'Athlete',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                Navigator.pushNamed(context, '/profile'),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Activity Stats Cards
                      Row(
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            color: _red,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Today\'s Activity',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _HomeStatCard(
                              icon: Icons.local_fire_department_rounded,
                              color: _red,
                              value: '${stats.calories}',
                              label: 'Calories',
                              progress: calProgress,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _HomeStatCard(
                              icon: Icons.directions_walk_rounded,
                              color: _green,
                              value: '${stats.steps}',
                              label: 'Steps',
                              progress: stepProgress,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Training Level Card
                      Row(
                        children: [
                          Icon(Icons.bolt_rounded, color: _orange, size: 22),
                          const SizedBox(width: 10),
                          const Text(
                            'Training Level',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _HomeLevelCard(
                        level: user.level,
                        completed: user.totalWorkoutsCompleted,
                        red: _red,
                      ),
                      const SizedBox(height: 24),

                      // Next Workout Card
                      Row(
                        children: [
                          Icon(
                            Icons.fitness_center_rounded,
                            color: _red,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Next Workout',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _HomeWorkoutCard(
                        workout: workoutVM.currentWorkout,
                        isLoading: workoutVM.isLoading,
                        onStart: () =>
                            Navigator.pushNamed(context, '/workouts'),
                        red: _red,
                        green: _green,
                      ),
                      const SizedBox(height: 24),

                      // Current Split Card
                      Row(
                        children: [
                          Icon(Icons.view_week_rounded, color: _red, size: 22),
                          const SizedBox(width: 10),
                          const Text(
                            'Your Split',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _HomeSplitCard(
                        plan: workoutVM.currentPlan,
                        onDetails: () =>
                            Navigator.pushNamed(context, '/splits'),
                        red: _red,
                      ),
                      const SizedBox(height: 100),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1A1A1A),
        selectedItemColor: _red,
        unselectedItemColor: Colors.white54,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center_rounded),
            label: 'Workouts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_fire_department_rounded),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.view_week_rounded),
            label: 'Splits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_rounded),
            label: 'Find Gym',
          ),
        ],
      ),
    );
  }
}

// ===================== HOME PAGE HELPER WIDGETS =====================

class _HomeStatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  final double progress;

  const _HomeStatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final intValue = int.tryParse(value);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (intValue != null)
            TweenAnimationBuilder<int>(
              duration: const Duration(seconds: 2),
              curve: Curves.easeOut,
              tween: IntTween(begin: 0, end: intValue),
              builder: (context, val, child) {
                return Text(
                  '$val',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                );
              },
            )
          else
            Text(
              value,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white60,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeLevelCard extends StatelessWidget {
  final String level;
  final int completed;
  final Color red;

  const _HomeLevelCard({
    required this.level,
    required this.completed,
    required this.red,
  });

  @override
  Widget build(BuildContext context) {
    int nextLevelThreshold = 100;
    if (level == 'Beginner') nextLevelThreshold = 20;
    if (level == 'Intermediate') nextLevelThreshold = 50;
    if (level == 'Advanced') nextLevelThreshold = 1000;

    final remaining = nextLevelThreshold - completed;
    final progress = (completed / nextLevelThreshold).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [red.withOpacity(0.15), Colors.transparent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: red.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed workouts completed',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: red.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(red),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$remaining workouts until next level',
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _HomeWorkoutCard extends StatelessWidget {
  final dynamic workout;
  final bool isLoading;
  final VoidCallback onStart;
  final Color red;
  final Color green;

  const _HomeWorkoutCard({
    required this.workout,
    required this.isLoading,
    required this.onStart,
    required this.red,
    required this.green,
  });

  @override
  Widget build(BuildContext context) {
    final title = workout?.name ?? "Rest Day";
    final hasWorkout = workout != null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hasWorkout ? red.withOpacity(0.2) : Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  hasWorkout
                      ? Icons.fitness_center_rounded
                      : Icons.bedtime_rounded,
                  color: hasWorkout ? red : Colors.white60,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (hasWorkout) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${workout.exercises?.length ?? 0} exercises',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white60,
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 4),
                      const Text(
                        'Take time to recover',
                        style: TextStyle(fontSize: 12, color: Colors.white60),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (hasWorkout) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: onStart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.play_arrow_rounded, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Start Workout',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeSplitCard extends StatelessWidget {
  final dynamic plan;
  final VoidCallback onDetails;
  final Color red;

  const _HomeSplitCard({
    required this.plan,
    required this.onDetails,
    required this.red,
  });

  @override
  Widget build(BuildContext context) {
    final name = plan?.splitName ?? "Loading...";
    final schedule = plan?.schedule as Map<String, dynamic>?;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.view_week_rounded, color: red, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (schedule != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${schedule.length} days per week',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white60,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onDetails,
                style: TextButton.styleFrom(
                  foregroundColor: red,
                  backgroundColor: red.withOpacity(0.15),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Details',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (schedule != null) ...[
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: schedule.entries.map((e) {
                  final day = e.key;
                  final type = e.value
                      .toString()
                      .replaceAll('_', ' ')
                      .toUpperCase();
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Day $day',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white60,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            type,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
