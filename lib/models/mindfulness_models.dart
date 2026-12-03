import 'package:material_ui/material_ui.dart';

class BreathingTechnique {
  const BreathingTechnique({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.benefit,
    required this.inhaleSeconds,
    required this.holdSeconds,
    required this.exhaleSeconds,
    required this.holdAfterExhaleSeconds,
  });

  final String id;
  final String name;
  final String subtitle;
  final String benefit;
  final int inhaleSeconds;
  final int holdSeconds;
  final int exhaleSeconds;
  final int holdAfterExhaleSeconds;

  String get patternLabel {
    if (holdAfterExhaleSeconds > 0) {
      return '$inhaleSeconds-$holdSeconds-$exhaleSeconds-$holdAfterExhaleSeconds';
    }
    if (holdSeconds > 0) {
      return '$inhaleSeconds-$holdSeconds-$exhaleSeconds';
    }
    return '$inhaleSeconds-$exhaleSeconds';
  }

  static const List<BreathingTechnique> presets = [
    BreathingTechnique(
      id: 'sigh',
      name: 'Physiological Sigh',
      subtitle: 'Fast nervous system reset',
      benefit: 'Drops acute stress in 1–2 minutes',
      inhaleSeconds: 3,
      holdSeconds: 1,
      exhaleSeconds: 6,
      holdAfterExhaleSeconds: 0,
    ),
    BreathingTechnique(
      id: 'box',
      name: 'Box Breathing',
      subtitle: 'Balanced clarity & focus',
      benefit: 'Steadies heart rate before deep work',
      inhaleSeconds: 4,
      holdSeconds: 4,
      exhaleSeconds: 4,
      holdAfterExhaleSeconds: 4,
    ),
    BreathingTechnique(
      id: '478',
      name: '4-7-8 Unwind',
      subtitle: 'Deep evening relaxation',
      benefit: 'Quiets racing thoughts before sleep',
      inhaleSeconds: 4,
      holdSeconds: 7,
      exhaleSeconds: 8,
      holdAfterExhaleSeconds: 0,
    ),
    BreathingTechnique(
      id: 'coherent',
      name: 'Coherent Flow',
      subtitle: 'Gentle steady rhythm',
      benefit: 'Smooth heart-breath resonance',
      inhaleSeconds: 5,
      holdSeconds: 0,
      exhaleSeconds: 5,
      holdAfterExhaleSeconds: 0,
    ),
  ];
}

class SoundLayer {
  const SoundLayer({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String name;
  final String subtitle;
  final IconData icon;

  static const List<SoundLayer> all = [
    SoundLayer(
      id: 'rain',
      name: 'Soft Rain',
      subtitle: 'Gentle roof rainfall',
      icon: Icons.water_drop_outlined,
    ),
    SoundLayer(
      id: 'fireplace',
      name: 'Warm Hearth',
      subtitle: 'Crackling cedar embers',
      icon: Icons.local_fire_department_outlined,
    ),
    SoundLayer(
      id: 'forest',
      name: 'Pine Wind',
      subtitle: 'Breeze through leaves',
      icon: Icons.park_outlined,
    ),
    SoundLayer(
      id: 'ocean',
      name: 'Distant Tide',
      subtitle: 'Slow shoreline waves',
      icon: Icons.waves_outlined,
    ),
    SoundLayer(
      id: 'bowl',
      name: 'Singing Bowl',
      subtitle: 'Warm resonant chime',
      icon: Icons.notifications_none_rounded,
    ),
    SoundLayer(
      id: 'brown',
      name: 'Brown Noise',
      subtitle: 'Deep velvety focus',
      icon: Icons.graphic_eq_rounded,
    ),
  ];
}

class SoundPreset {
  const SoundPreset({
    required this.id,
    required this.name,
    required this.tagline,
    required this.icon,
    required this.mix,
  });

  final String id;
  final String name;
  final String tagline;
  final IconData icon;
  final Map<String, double> mix;

  static const List<SoundPreset> presets = [
    SoundPreset(
      id: 'rainy_cabin',
      name: 'Rainy Cabin',
      tagline: 'Rain + Hearth',
      icon: Icons.cabin_outlined,
      mix: {'rain': 0.72, 'fireplace': 0.48},
    ),
    SoundPreset(
      id: 'night_sleep',
      name: 'Midnight Drift',
      tagline: 'Ocean + Brown Noise',
      icon: Icons.bedtime_outlined,
      mix: {'ocean': 0.58, 'brown': 0.42},
    ),
    SoundPreset(
      id: 'forest_still',
      name: 'Forest Stillness',
      tagline: 'Pine Wind + Bowl',
      icon: Icons.spa_outlined,
      mix: {'forest': 0.65, 'bowl': 0.30},
    ),
    SoundPreset(
      id: 'deep_focus',
      name: 'Quiet Study',
      tagline: 'Soft Rain + Brown',
      icon: Icons.auto_stories_outlined,
      mix: {'rain': 0.38, 'brown': 0.55},
    ),
  ];
}

enum MoodType {
  calm('Calm', Icons.wb_twilight_rounded),
  focused('Focused', Icons.center_focus_weak_rounded),
  grateful('Grateful', Icons.favorite_border_rounded),
  tired('Tired', Icons.nights_stay_outlined),
  anxious('Anxious', Icons.air_rounded),
  stressed('Stressed', Icons.bolt_outlined);

  const MoodType(this.label, this.icon);
  final String label;
  final IconData icon;
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.timestamp,
    required this.mood,
    required this.note,
    this.sessionMinutes,
    this.beforeMood,
  });

  final String id;
  final DateTime timestamp;
  final MoodType mood;
  final String note;
  final int? sessionMinutes;
  final MoodType? beforeMood;
}
