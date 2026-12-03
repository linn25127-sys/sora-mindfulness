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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    BoxDecoration cleanSurface({double radius = 22}) => BoxDecoration(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.045),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 160),
      children: [
        // Crisp Minimal Top Bar
        Row(
          children: [
            Text(
              'Sora',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => state.toggleTheme(theme.brightness),
              child: Container(
                width: 38,
                height: 38,
                decoration: cleanSurface(radius: 19),
                child: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  size: 18,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Bold High-Contrast Swiss Editorial Heading
        Text(_greeting(), style: theme.textTheme.displaySmall),
        const SizedBox(height: 6),
        Text(
          'Take three minutes to slow your breath.',
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 24),

        // Clean Sculpted Hero Surface (Pure White in Light / Carbon in Dark — zero gradients!)
        Container(
          decoration: cleanSurface(radius: 26),
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'QUICK CALM • 3 MIN',
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.air_rounded, size: 20, color: scheme.primary),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Physiological Sigh',
                style: theme.textTheme.headlineMedium?.copyWith(fontSize: 23),
              ),
              const SizedBox(height: 6),
              Text(
                'Slow extended exhales with eyes-closed haptic pacing.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.onSurface,
                    foregroundColor: scheme.surface,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => state.launchQuickCalm(
                    technique: BreathingTechnique.presets.first,
                    minutes: 3,
                  ),
                  child: const Text(
                    'Start Session',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Clean 2-Column Stat Strip
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: cleanSurface(radius: 20),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.todayMinutes} min',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('Mindful today', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                decoration: cleanSurface(radius: 20),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.streakDays} days',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('Daily rhythm', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),

        // Calm Songs List (Apple Music / Stoic crisp rows)
        Row(
          children: [
            Text('Calm Songs', style: theme.textTheme.titleLarge),
            const Spacer(),
            GestureDetector(
              onTap: () => state.setTab(2),
              child: Text(
                'Mixer',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: cleanSurface(radius: 22),
          child: Column(
            children: List.generate(CalmSong.tracks.length, (index) {
              final song = CalmSong.tracks[index];
              final playing =
                  state.activeSongId == song.id && state.isAudioPlaying;
              final isLast = index == CalmSong.tracks.length - 1;
              return Column(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => state.selectSong(song),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: playing
                                  ? scheme.primary
                                  : scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: playing ? Colors.white : scheme.onSurface,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  song.title,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  song.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            song.moodTag,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                              color: playing
                                  ? scheme.primary
                                  : theme.textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      indent: 72,
                      color: scheme.outlineVariant,
                    ),
                ],
              );
            }),
          ),
        ),
        const SizedBox(height: 28),

        // Mood Check-In Pills
        Text('How do you feel?', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: MoodType.values.map((mood) {
            final selected = state.currentBeforeMood == mood;
            return GestureDetector(
              onTap: () => state.setBeforeMood(mood),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected ? scheme.onSurface : scheme.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  mood.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? scheme.surface : scheme.onSurface,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
