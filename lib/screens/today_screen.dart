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

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 165),
      children: [
        // Editorial Top Bar
        Row(
          children: [
            Text(
              'SORA',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 3.4,
                color: scheme.primary,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => state.toggleTheme(theme.brightness),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.72),
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  size: 18,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),

        // Large Refined Editorial Greeting (No Box!)
        Text(_greeting(), style: theme.textTheme.displaySmall),
        const SizedBox(height: 8),
        Text(
          'Take a quiet moment. Everything else can wait.',
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14.5),
        ),
        const SizedBox(height: 36),

        // Sculpted Centerpiece Sanctuary Action (No generic gradient rectangle!)
        Center(
          child: GestureDetector(
            onTap: () => state.launchQuickCalm(
              technique: BreathingTechnique.presets.first,
              minutes: 3,
            ),
            child: Container(
              width: 212,
              height: 212,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.25, -0.3),
                  radius: 0.95,
                  colors: isDark
                      ? [scheme.primary.withValues(alpha: 0.24), scheme.surface]
                      : [Colors.white, scheme.primary.withValues(alpha: 0.14)],
                ),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.35),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(
                      alpha: isDark ? 0.14 : 0.12,
                    ),
                    blurRadius: 42,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.air_rounded, size: 28, color: scheme.primary),
                  const SizedBox(height: 14),
                  Text(
                    'Breathe',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 23,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '3 MIN • QUICK CALM',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                      color: theme.textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 36),

        // Borderless Hairline Metric Strip (Clean Editorial Rhythm)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _MinimalMetric(
                  value: '${state.todayMinutes} min',
                  label: 'MINDFUL TODAY',
                ),
              ),
              Container(width: 1, height: 32, color: scheme.outlineVariant),
              Expanded(
                child: _MinimalMetric(
                  value: '${state.streakDays} days',
                  label: 'GENTLE STREAK',
                ),
              ),
              Container(width: 1, height: 32, color: scheme.outlineVariant),
              Expanded(
                child: _MinimalMetric(
                  value: state.currentBeforeMood.label,
                  label: 'MIND STATE',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),

        // Soundscape Discs (Circular Editorial Audio Triggers)
        Row(
          children: [
            Text(
              'CALM SONGS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.8,
                color: theme.textTheme.bodyMedium?.color,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => state.setTab(2),
              child: Text(
                'Open Mixer',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: CalmSong.tracks.map((song) {
            final isPlayingThis =
                state.activeSongId == song.id && state.isAudioPlaying;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: GestureDetector(
                  onTap: () => state.selectSong(song),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isPlayingThis
                              ? scheme.primaryContainer
                              : scheme.surface,
                          border: Border.all(
                            color: isPlayingThis
                                ? scheme.primary
                                : scheme.outlineVariant,
                            width: isPlayingThis ? 1.5 : 1.0,
                          ),
                        ),
                        child: Icon(
                          isPlayingThis ? Icons.pause_rounded : song.icon,
                          size: 26,
                          color: isPlayingThis
                              ? scheme.primary
                              : scheme.onSurface.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        song.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: isPlayingThis
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isPlayingThis
                              ? scheme.primary
                              : scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        song.moodTag,
                        style: TextStyle(
                          fontSize: 9.5,
                          letterSpacing: 1.0,
                          color: theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 32),

        // Subtle Mood Check-in Strip
        Text(
          'CHECK IN',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.8,
            color: theme.textTheme.bodyMedium?.color,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: MoodType.values.map((mood) {
            final selected = state.currentBeforeMood == mood;
            return GestureDetector(
              onTap: () => state.setBeforeMood(mood),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected ? scheme.primary : scheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                  ),
                ),
                child: Text(
                  mood.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: selected ? scheme.onPrimary : scheme.onSurface,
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

class _MinimalMetric extends StatelessWidget {
  const _MinimalMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            letterSpacing: 1.0,
            color: theme.textTheme.bodyMedium?.color,
          ),
        ),
      ],
    );
  }
}
