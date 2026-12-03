import 'package:material_ui/material_ui.dart';

import '../models/mindfulness_models.dart';
import '../state/sora_state.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.state});

  final SoraState state;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _subtitle() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Start slowly. One calm breath sets the tone.';
    if (hour < 17) return 'Pause for three minutes and reset your focus.';
    return 'Let the day soften before you rest.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        // Top Greeting Header + Theme Toggle
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_greeting(), style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text(_subtitle(), style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 12),
            IconButton.filledTonal(
              onPressed: () => state.toggleTheme(theme.brightness),
              tooltip: 'Switch appearance',
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // 5-Second Quick Calm Hero Card (First Principle: Zero Friction)
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF284135), const Color(0xFF1A2A22)]
                  : [const Color(0xFF4F6F5E), const Color(0xFF395345)],
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'QUICK CALM • 3 MIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Release tension in\nunder two minutes',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Physiological Sigh with eyes-closed haptic pacing.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.84),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF263B30),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () => state.launchQuickCalm(
                  technique: BreathingTechnique.presets.first,
                  minutes: 3,
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 22),
                label: const Text(
                  'Begin Breathing',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Bento Row: Mindful Minutes + Gentle Streak
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.spa_outlined, color: scheme.primary, size: 22),
                      const SizedBox(height: 14),
                      Text(
                        '${state.todayMinutes} min',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('Mindful today', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.local_fire_department_outlined,
                        color: scheme.secondary,
                        size: 22,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '${state.streakDays} days',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('Gentle rhythm', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Quick Mood Check-In Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How does your mind feel right now?',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap once to set your starting state before breathing.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MoodType.values.map((mood) {
                    final selected = state.currentBeforeMood == mood;
                    return ChoiceChip(
                      label: Text(mood.label),
                      avatar: Icon(mood.icon, size: 17),
                      selected: selected,
                      onSelected: (_) => state.setBeforeMood(mood),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Quick Soundscapes Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Ambient Soundscapes', style: theme.textTheme.titleMedium),
            TextButton(
              onPressed: () => state.setTab(2),
              child: const Text('Mixer'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 122,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: SoundPreset.presets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final preset = SoundPreset.presets[index];
              return SizedBox(
                width: 164,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      state.applySoundPreset(preset);
                      state.setTab(2);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(preset.icon, color: scheme.primary, size: 24),
                          const Spacer(),
                          Text(
                            preset.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            preset.tagline,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        // Daily Reflection Quote Card
        Card(
          color: scheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY STILLNESS',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontSize: 11,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '“You do not have to control your thoughts. You only have to stop letting them control you.”',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
