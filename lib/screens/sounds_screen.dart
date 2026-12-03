import 'package:material_ui/material_ui.dart';

import '../models/mindfulness_models.dart';
import '../state/sora_state.dart';
import '../widgets/sound_wave_visualizer.dart';
import '../widgets/tactile_fader.dart';

class SoundsScreen extends StatelessWidget {
  const SoundsScreen({super.key, required this.state});

  final SoraState state;

  String _formatCountdown(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 165),
      children: [
        // Editorial Header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Soundscapes', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Drag the vertical faders to sculpt your calm.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: state.toggleAudioPlayback,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: state.isAudioPlaying ? scheme.primary : scheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: state.isAudioPlaying
                        ? scheme.primary
                        : scheme.outlineVariant,
                  ),
                ),
                child: Icon(
                  state.isAudioPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: state.isAudioPlaying
                      ? scheme.onPrimary
                      : scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Borderless Floating Harmonic Wave Ribbon
        SoundWaveVisualizer(
          isPlaying: state.isAudioPlaying,
          energy: state.energyLevel,
          height: 54,
        ),
        const SizedBox(height: 18),

        // Calm Ambient Songs (Clean Hairline Rows, zero heavy boxes)
        Row(
          children: [
            Text(
              'AMBIENT SONGS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.8,
                color: theme.textTheme.bodyMedium?.color,
              ),
            ),
            const Spacer(),
            if (state.hasAnySoundSelected)
              GestureDetector(
                onTap: state.clearAudio,
                child: Text(
                  'Silence all',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: scheme.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...CalmSong.tracks.map((song) {
          final selected = state.activeSongId == song.id;
          final playing = selected && state.isAudioPlaying;
          return GestureDetector(
            onTap: () => state.selectSong(song),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: selected ? scheme.primaryContainer : scheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected
                      ? scheme.primary.withValues(alpha: 0.45)
                      : scheme.outlineVariant,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 20,
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(song.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          song.subtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    song.moodTag,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
                      color: selected
                          ? scheme.primary
                          : theme.textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 22),

        // 2x3 Console Grid of Custom Vertical Tactile Pill Faders
        Text(
          'NATURE CONSOLE',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.8,
            color: theme.textTheme.bodyMedium?.color,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: SoundLayer.all.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 18,
            crossAxisSpacing: 12,
            mainAxisExtent: 168,
          ),
          itemBuilder: (context, i) {
            final layer = SoundLayer.all[i];
            return VerticalTactileFader(
              label: layer.name,
              icon: layer.icon,
              value: state.soundLevels[layer.id] ?? 0.0,
              onChanged: (v) => state.setSoundLevel(layer.id, v),
            );
          },
        ),
        const SizedBox(height: 24),

        // Sleep Fade-Out Timer Bar
        Row(
          children: [
            Text(
              'SLEEP FADE-OUT',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.8,
                color: theme.textTheme.bodyMedium?.color,
              ),
            ),
            const Spacer(),
            if (state.sleepRemainingSeconds > 0)
              Text(
                _formatCountdown(state.sleepRemainingSeconds),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: scheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [0, 15, 30, 45, 60].map((min) {
            final selected = state.sleepTimerMinutes == min;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: GestureDetector(
                  onTap: () => state.setSleepTimer(min),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? scheme.primary : scheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? scheme.primary
                            : scheme.outlineVariant,
                      ),
                    ),
                    child: Text(
                      min == 0 ? 'Off' : '${min}m',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: selected ? scheme.onPrimary : scheme.onSurface,
                      ),
                    ),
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
