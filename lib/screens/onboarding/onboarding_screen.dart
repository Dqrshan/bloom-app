import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme/bloom_theme.dart';
import '../../theme/design_system.dart';
import '../../widgets/bloom_dial.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bloom_has_launched', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = BloomPalette.of(context);
    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: BloomMark(size: 66),
                ),
                const SizedBox(height: 24),
                Text('Welcome to Bloom', style: theme.textTheme.displayMedium),
                const SizedBox(height: 8),
                Text(
                  'Your cycle and daily notes in one place.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 32),
                for (final item in [
                  (
                    Icons.water_drop_outlined,
                    'Log your period',
                    'Start today or add previous dates.',
                  ),
                  (
                    Icons.edit_note_rounded,
                    'Keep a daily note',
                    'Record flow, mood, cramps and symptoms.',
                  ),
                  (
                    Icons.lock_outline_rounded,
                    'Choose what to share',
                    'Partner sync is optional. Your notes stay private.',
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(item.$1, color: p.period),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.$2, style: theme.textTheme.titleLarge),
                              const SizedBox(height: 4),
                              Text(item.$3, style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 32),
                BloomDesign.primaryButton(
                  context,
                  label: 'Get started',
                  onPressed: _finish,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
