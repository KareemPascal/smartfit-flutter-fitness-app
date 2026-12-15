import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/workout_viewmodel.dart';
import '../viewmodels/user_viewmodel.dart';

class RecommendedSplitsScreen extends StatefulWidget {
  const RecommendedSplitsScreen({super.key});

  @override
  State<RecommendedSplitsScreen> createState() =>
      _RecommendedSplitsScreenState();
}

class _RecommendedSplitsScreenState extends State<RecommendedSplitsScreen> {
  final int _index = 3;
  Color get _red => const Color(0xFFA9251A);
  Color get _green => const Color(0xFF0D7227);

  void _onTap(int i) {
    if (i == _index) return;
    switch (i) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/workouts');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/activity');
        break;
      case 3:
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
        child: Consumer2<WorkoutViewModel, UserViewModel>(
          builder: (context, workoutVM, userVM, child) {
            final plan = workoutVM.currentPlan;
            final splitName = plan?.splitName ?? 'No Plan';
            final schedule = plan?.schedule ?? {};
            final isFemale = !userVM.user.isMale;

            // Get split info based on the split name
            final splitInfo = _getSplitInfo(splitName, isFemale);

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Header
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pushReplacementNamed(
                              context,
                              '/home',
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Text(
                            'Your Split',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Split Header Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _red.withOpacity(0.3),
                              _red.withOpacity(0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _red.withOpacity(0.5)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              splitInfo['name'] as String,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${schedule.length} Days a week • ${splitInfo['focus']}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Weekly Schedule Section
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_month_rounded,
                            color: _red,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Weekly Schedule',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Schedule Cards
                      ...(splitInfo['days'] as List<Map<String, String>>).map((
                        day,
                      ) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1A1A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF2A2A2A),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2A2A2A),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.calendar_today_rounded,
                                    color: _red,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        day['name']!,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        day['muscles']!,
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
                          ),
                        );
                      }),

                      const SizedBox(height: 24),

                      // Volume Section
                      Row(
                        children: [
                          Icon(Icons.bar_chart_rounded, color: _red, size: 22),
                          const SizedBox(width: 10),
                          const Text(
                            'Weekly Volume Per Muscle Group',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A1A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF2A2A2A)),
                        ),
                        child: Column(
                          children:
                              (splitInfo['volume']
                                      as List<Map<String, dynamic>>)
                                  .map((vol) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 16,
                                      ),
                                      child: _VolumeBar(
                                        muscle: vol['muscle'] as String,
                                        sets: vol['sets'] as String,
                                        fill: vol['fill'] as double,
                                        color: _red,
                                      ),
                                    );
                                  })
                                  .toList(),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Why This Split Section
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_rounded,
                            color: _green,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Why this split?',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A1A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF2A2A2A)),
                        ),
                        child: Column(
                          children: (splitInfo['benefits'] as List<String>).map(
                            (benefit) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: _green,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        benefit,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.white70,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ).toList(),
                        ),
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

  Map<String, dynamic> _getSplitInfo(String splitName, bool isFemale) {
    Map<String, dynamic> info;
    switch (splitName) {
      case 'Arnold Split':
        info = {
          'name': 'Arnold Split',
          'focus': 'High Volume',
          'days': [
            {'name': 'Day 1 & 4: Chest & Back', 'muscles': 'Chest, Back, Core'},
            {
              'name': 'Day 2 & 5: Shoulders & Arms',
              'muscles': 'Shoulders, Biceps, Triceps',
            },
            {
              'name': 'Day 3 & 6: Legs',
              'muscles': 'Quads, Hamstrings, Glutes, Calves',
            },
          ],
          'volume': [
            {'muscle': 'Chest', 'sets': '20 to 24 Sets', 'fill': 1.0},
            {'muscle': 'Back', 'sets': '20 to 24 Sets', 'fill': 1.0},
            {'muscle': 'Legs', 'sets': '20 to 24 Sets', 'fill': 1.0},
            {'muscle': 'Shoulders', 'sets': '16 to 20 Sets', 'fill': 0.85},
            {'muscle': 'Arms', 'sets': '16 to 20 Sets', 'fill': 0.85},
            {'muscle': 'Abs', 'sets': '10 to 14 Sets', 'fill': 0.6},
          ],
          'benefits': [
            'Optimal frequency of 2× per muscle group per week for maximum growth',
            'High volume approach allows for progressive overload',
            'Popularized by Arnold Schwarzenegger for building classic physique',
            'Great for intermediate to advanced lifters seeking maximum hypertrophy',
          ],
        };
        break;
      case 'Upper/Lower Split':
        info = {
          'name': 'Upper/Lower Split',
          'focus': 'Balanced Focus',
          'days': [
            {'name': 'Upper Body', 'muscles': 'Chest, Back, Shoulders, Arms'},
            {
              'name': 'Lower Body',
              'muscles': 'Quads, Hamstrings, Glutes, Calves',
            },
          ],
          'volume': [
            {'muscle': 'Chest', 'sets': '8 to 12 Sets', 'fill': 0.6},
            {'muscle': 'Back', 'sets': '8 to 12 Sets', 'fill': 0.6},
            {'muscle': 'Legs', 'sets': '10 to 14 Sets', 'fill': 0.7},
            {'muscle': 'Shoulders', 'sets': '6 to 10 Sets', 'fill': 0.5},
            {'muscle': 'Arms', 'sets': '6 to 10 Sets', 'fill': 0.5},
            {'muscle': 'Abs', 'sets': '6 to 10 Sets', 'fill': 0.5},
          ],
          'benefits': [
            'Perfect for beginners with limited time',
            'Simple structure easy to follow and progress',
            'Allows adequate recovery between sessions',
            'Can be expanded to 4 days as you progress',
          ],
        };
        break;
      case 'Pro Split':
        info = {
          'name': 'Pro Split (4 Day)',
          'focus': 'Advanced Training',
          'days': [
            {'name': 'Day 1: Chest & Triceps', 'muscles': 'Chest, Triceps'},
            {'name': 'Day 2: Back & Biceps', 'muscles': 'Back, Biceps'},
            {
              'name': 'Day 3: Legs',
              'muscles': 'Quads, Hamstrings, Glutes, Calves',
            },
            {'name': 'Day 4: Shoulders & Abs', 'muscles': 'Shoulders, Core'},
          ],
          'volume': [
            {'muscle': 'Chest', 'sets': '12 to 16 Sets', 'fill': 0.8},
            {'muscle': 'Back', 'sets': '12 to 16 Sets', 'fill': 0.8},
            {'muscle': 'Legs', 'sets': '14 to 18 Sets', 'fill': 0.9},
            {'muscle': 'Shoulders', 'sets': '10 to 14 Sets', 'fill': 0.7},
            {'muscle': 'Arms', 'sets': '10 to 14 Sets', 'fill': 0.7},
            {'muscle': 'Abs', 'sets': '8 to 12 Sets', 'fill': 0.6},
          ],
          'benefits': [
            'Balanced approach for consistent progress',
            'Each muscle group gets dedicated attention',
            'Synergistic muscle pairings optimize training',
            'Ideal for intermediate lifters',
          ],
        };
        break;
      default: // PPL
        info = {
          'name': 'Push - Pull - Legs (PPL)',
          'focus': 'Balanced Focus',
          'days': [
            {'name': 'Push Day', 'muscles': 'Chest, Shoulders, Triceps'},
            {'name': 'Pull Day', 'muscles': 'Back, Rear Delts, Biceps'},
            {'name': 'Leg Day', 'muscles': 'Quads, Hamstrings, Glutes, Calves'},
          ],
          'volume': [
            {'muscle': 'Chest', 'sets': '16 to 20 Sets', 'fill': 0.9},
            {'muscle': 'Back', 'sets': '16 to 20 Sets', 'fill': 0.9},
            {'muscle': 'Legs', 'sets': '16 to 20 Sets', 'fill': 0.9},
            {'muscle': 'Shoulders', 'sets': '14 to 18 Sets', 'fill': 0.8},
            {'muscle': 'Arms', 'sets': '12 to 16 Sets', 'fill': 0.7},
            {'muscle': 'Abs', 'sets': '8 to 12 Sets', 'fill': 0.5},
          ],
          'benefits': [
            'Optimal frequency of 2× per muscle group per week for maintaining muscle',
            'Balanced push/pull ratio prevents muscle imbalances',
            'Great for intermediate lifters seeking consistent progress',
            'Flexible scheduling fits most lifestyles',
          ],
        };
        break;
    }

    // Apply Female Volume Reduction (40% cut)
    if (isFemale) {
      final newVolume = (info['volume'] as List<dynamic>).map((vol) {
        // Assume format "20 to 24 Sets"
        final v = vol as Map<String, dynamic>;
        String sets = v['sets'] as String;
        return <String, dynamic>{...v, 'sets': _reduceVolumeString(sets)};
      }).toList();

      info['volume'] = newVolume;
    }

    return info;
  }

  String _reduceVolumeString(String original) {
    // Regex for "X to Y Sets"
    final regex = RegExp(r'(\d+)\s+to\s+(\d+)\s+Sets');
    final match = regex.firstMatch(original);

    if (match != null) {
      int min = int.parse(match.group(1)!);
      int max = int.parse(match.group(2)!);

      // Reduce by 40% (retain 60%)
      int newMin = (min * 0.6).round();
      int newMax = (max * 0.6).round();

      return '$newMin to $newMax Sets';
    }
    return original;
  }
}

class _VolumeBar extends StatelessWidget {
  final String muscle;
  final String sets;
  final double fill;
  final Color color;

  const _VolumeBar({
    required this.muscle,
    required this.sets,
    required this.fill,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              muscle,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            Text(
              sets,
              style: const TextStyle(fontSize: 12, color: Colors.white60),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fill,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
