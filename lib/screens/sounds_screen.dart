import 'package:material_ui/material_ui.dart';

import '../models/mindfulness_models.dart';
import '../state/sora_state.dart';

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
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Soundscapes', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Blend calm ambient layers for focus or sleep.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            FilledButton.tonalIcon(
              onPressed: state.toggleSoundPlayback,
              icon: Icon(
                state.isSoundPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
              label: Text(state.isSoundPlaying ? 'Pause' : 'Play'),
            ),
          ],
        ),
        const SizedBox(height: 22),

        // Curated 1-Tap Presets
        Text('Curated Blends', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: SoundPreset.presets.map((preset) {
            return ActionChip(
              avatar: Icon(preset.icon, size: 18, color: scheme.primary),
              label: Text(preset.name),
              onPressed: () => state.applySoundPreset(preset),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 22),

        // Sleep Fade-Out Timer Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      ],
                    ),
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
                Wrap(
                  spacing: 8,
                  children: [0, 15, 30, 45, 60].map((min) {
                    final selected = state.sleepTimerMinutes == min;
                    return ChoiceChip(
                      label: Text(min == 0 ? 'Off' : '${min}m'),
                      selected: selected,
                      onSelected: (_) => state.setSleepTimer(min),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Multi-Layer Mixer Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ambient Mixer (${state.activeSoundCount} active)',
              style: theme.textTheme.titleMedium,
            ),
            if (state.activeSoundCount > 0)
              TextButton(
                onPressed: state.clearSounds,
                child: const Text('Reset'),
              ),
          ],
        ),
        const SizedBox(height: 10),

        // Layer Sliders
        ...SoundLayer.all.map((layer) {
          final level = state.soundLevels[layer.id] ?? 0.0;
          final active = level > 0.01;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              color: active
                  ? scheme.primaryContainer.withValues(alpha: 0.42)
                  : null,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: active
                                ? scheme.primary
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            layer.icon,
                            color: active ? scheme.onPrimary : scheme.onSurface,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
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
                            color: active
                                ? scheme.primary
                                : theme.textTheme.bodyMedium?.color,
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
