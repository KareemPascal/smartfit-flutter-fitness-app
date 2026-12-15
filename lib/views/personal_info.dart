import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/user_viewmodel.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();

  Color get _red => const Color(0xFFA9251A);
  Color get _field => const Color(0xFF393737);

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: _field,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer<UserViewModel>(
          builder: (context, viewModel, child) {
            final user = viewModel.user;

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Header
                      Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_red.withOpacity(0.2), Colors.transparent],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _red.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 64,
                              color: _red,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Personal Info',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Tell us about yourself to create\nyour personalized workout plan',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Basic Info Section
                      _SectionHeader(
                        title: 'Basic Information',
                        icon: Icons.badge_outlined,
                        color: _red,
                      ),
                      const SizedBox(height: 16),
                      _InfoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel('Name'),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _name,
                              decoration: _dec('Enter your name'),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _FieldLabel('Age'),
                                      const SizedBox(height: 8),
                                      TextField(
                                        controller: _age,
                                        keyboardType: TextInputType.number,
                                        decoration: _dec('21'),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _FieldLabel('Weight (kg)'),
                                      const SizedBox(height: 8),
                                      TextField(
                                        controller: _weight,
                                        keyboardType: TextInputType.number,
                                        decoration: _dec('80'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _FieldLabel('Height (cm)'),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _height,
                              keyboardType: TextInputType.number,
                              decoration: _dec('175'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Gender Section
                      _SectionHeader(
                        title: 'Gender',
                        icon: Icons.wc_rounded,
                        color: _red,
                      ),
                      const SizedBox(height: 16),
                      _InfoCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: _GenderButton(
                                label: 'Male',
                                icon: Icons.male_rounded,
                                selected: user.isMale,
                                onTap: () => viewModel.setGender(male: true),
                                color: _red,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _GenderButton(
                                label: 'Female',
                                icon: Icons.female_rounded,
                                selected: user.isFemale,
                                onTap: () => viewModel.setGender(male: false),
                                color: _red,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Training Frequency Section
                      _SectionHeader(
                        title: 'Training Frequency',
                        icon: Icons.calendar_today_rounded,
                        color: _red,
                        subtitle: 'How many days per week can you train?',
                      ),
                      const SizedBox(height: 16),
                      _InfoCard(
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _FrequencyChip(
                              label: '2 Days',
                              subtitle: 'Upper/Lower',
                              selected:
                                  user.workoutFrequency['2_days'] ?? false,
                              onTap: () => viewModel.setFrequency('2_days'),
                              color: _red,
                            ),
                            _FrequencyChip(
                              label: '3 Days',
                              subtitle: 'Push/Pull/Legs',
                              selected:
                                  user.workoutFrequency['3_days'] ?? false,
                              onTap: () => viewModel.setFrequency('3_days'),
                              color: _red,
                            ),
                            _FrequencyChip(
                              label: '4 Days',
                              subtitle: 'Pro Split',
                              selected:
                                  user.workoutFrequency['4_days'] ?? false,
                              onTap: () => viewModel.setFrequency('4_days'),
                              color: _red,
                            ),
                            _FrequencyChip(
                              label: '6 Days',
                              subtitle: 'Arnold Split',
                              selected:
                                  user.workoutFrequency['6_days'] ?? false,
                              onTap: () => viewModel.setFrequency('6_days'),
                              color: _red,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Goals Section
                      _SectionHeader(
                        title: 'Fitness Goals',
                        icon: Icons.flag_rounded,
                        color: _red,
                      ),
                      const SizedBox(height: 16),
                      _InfoCard(
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: user.goals.keys.map((k) {
                            return _GoalChip(
                              label: k,
                              selected: user.goals[k]!,
                              onTap: () => viewModel.setGoal(k),
                              color: _red,
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Consent Section
                      _InfoCard(
                        child: Row(
                          children: [
                            Checkbox(
                              value: user.consentGiven,
                              onChanged: (v) =>
                                  viewModel.setConsent(v ?? false),
                              activeColor: _red,
                            ),
                            const Expanded(
                              child: Text(
                                'I consent to data collection for personalized workouts',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () async {
                            viewModel.updateName(_name.text);
                            viewModel.updateAge(_age.text);
                            viewModel.updateWeight(_weight.text);
                            viewModel.updateHeight(_height.text);
                            final saved = await viewModel.saveProfile();
                            if (!mounted) return;
                            if (!saved) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(viewModel.errorMessage ??
                                      'Could not save your profile.'),
                                ),
                              );
                              return;
                            }
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/home',
                              (route) => false,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: viewModel.isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Continue',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Helper Widgets
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: Text(
              subtitle!,
              style: const TextStyle(fontSize: 13, color: Colors.white60),
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;

  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: child,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.white70,
      ),
    );
  }
}

class _GenderButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _GenderButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : const Color(0xFF2A2A2A),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? color : Colors.white54, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrequencyChip extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _FrequencyChip({
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: (MediaQuery.of(context).size.width - 60) / 2,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : const Color(0xFF2A2A2A),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : Colors.white70,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: selected ? color.withOpacity(0.8) : Colors.white38,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _GoalChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? color : const Color(0xFF2A2A2A),
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.white54,
          ),
        ),
      ),
    );
  }
}
