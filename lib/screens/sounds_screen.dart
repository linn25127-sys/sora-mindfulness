import 'package:material_ui/material_ui.dart';

import '../models/mindfulness_models.dart';
import '../state/sora_state.dart';
import '../widgets/sound_wave_visualizer.dart';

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
    final isDark = theme.brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 165),
      children: [
        // Header + Live Audio Control
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sounds & Music', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    '100% offline generative calm songs & nature mixer.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            IconButton.filled(
              onPressed: state.toggleAudioPlayback,
              icon: Icon(
                state.isAudioPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Live 60fps Harmonic Wave Visualizer Card
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: state.isAudioPlaying
                            ? scheme.primary
                            : scheme.outlineVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      state.isAudioPlaying
                          ? 'NOW PLAYING • ${state.nowPlayingTitle.toUpperCase()}'
                          : 'TAP ANY SONG OR LAYER TO PLAY',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 11,
                        letterSpacing: 0.9,
                        color: scheme.primary,
                      ),
                    ),
                    const Spacer(),
                    if (state.hasAnySoundSelected)
                      GestureDetector(
                        onTap: state.clearAudio,
                        child: Text(
                          'Clear',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.secondary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                SoundWaveVisualizer(
                  isPlaying: state.isAudioPlaying,
                  energy: state.energyLevel,
                  height: 60,
                ),
                if (state.activeSong != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.music_note_rounded,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text('Song level', style: theme.textTheme.bodyMedium),
                      Expanded(
                        child: Slider(
                          value: state.songVolume,
                          onChanged: state.setSongVolume,
                        ),
                      ),
                      Text(
                        '${(state.songVolume * 100).round()}%',
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Calm Ambient Songs
        Text('Calm Songs', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        ...CalmSong.tracks.map((song) {
          final selected = state.activeSongId == song.id;
          final playingThis = selected && state.isAudioPlaying;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: () => state.selectSong(song),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: selected
                      ? LinearGradient(
                          colors: isDark
                              ? song.gradientDark
                              : song.gradientLight,
                        )
                      : null,
                  color: selected ? null : scheme.surface,
                  border: Border.all(
                    color: selected
                        ? Colors.transparent
                        : scheme.outlineVariant.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.20)
                            : scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        playingThis
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: selected ? Colors.white : scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: selected ? Colors.white : null,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            song.subtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12.5,
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.82)
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.18)
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        song.moodTag,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),

        // Sleep Fade-Out Timer
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.bedtime_outlined,
                      color: scheme.secondary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sleep Fade-Out Timer',
                      style: theme.textTheme.titleMedium,
                    ),
                    const Spacer(),
                    if (state.sleepRemainingSeconds > 0)
                      Text(
                        _formatCountdown(state.sleepRemainingSeconds),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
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
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? scheme.secondary
                                  : scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              min == 0 ? 'Off' : '${min}m',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? scheme.onSecondary
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Nature Soundscape Mixer Layers
        Text(
          'Nature Mixer (${state.activeSoundCount} active)',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...SoundLayer.all.map((layer) {
          final level = state.soundLevels[layer.id] ?? 0.0;
          final active = level > 0.01;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              color: active
                  ? scheme.primaryContainer.withValues(alpha: 0.45)
                  : null,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: active
                                ? scheme.primary
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            layer.icon,
                            color: active ? scheme.onPrimary : scheme.onSurface,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                layer.name,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                layer.subtitle,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${(level * 100).round()}%',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: active ? scheme.primary : null,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: level,
                      onChanged: (v) => state.setSoundLevel(layer.id, v),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
