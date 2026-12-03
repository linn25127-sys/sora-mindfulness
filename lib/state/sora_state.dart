import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/mindfulness_models.dart';

class SoraState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedTab = 0;

  // Breathwork preferences
  BreathingTechnique _selectedTechnique = BreathingTechnique.presets.first;
  int _selectedMinutes = 3;
  bool _hapticPacing = true;
  MoodType _currentBeforeMood = MoodType.anxious;

  // Soundscape mixer state
  final Map<String, double> _soundLevels = {
    for (final layer in SoundLayer.all) layer.id: 0.0,
  };
  bool _isSoundPlaying = false;
  int _sleepTimerMinutes = 0; // 0 = Off
  int _sleepRemainingSeconds = 0;
  Timer? _sleepTimer;

  // Progress & journal state (seeded with realistic initial calm data)
  final List<int> _weeklyMinutes = [8, 12, 5, 15, 10, 18, 6];
  int _streakDays = 5;
  final List<JournalEntry> _entries = [
    JournalEntry(
      id: 'seed-1',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      mood: MoodType.calm,
      beforeMood: MoodType.stressed,
      sessionMinutes: 5,
      note: 'Five minutes of Physiological Sigh softened the tension in my shoulders.',
    ),
    JournalEntry(
      id: 'seed-2',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      mood: MoodType.grateful,
      note: 'Quiet evening rain and a slow cup of tea before bed.',
    ),
  ];

  ThemeMode get themeMode => _themeMode;
  int get selectedTab => _selectedTab;
  BreathingTechnique get selectedTechnique => _selectedTechnique;
  int get selectedMinutes => _selectedMinutes;
  bool get hapticPacing => _hapticPacing;
  MoodType get currentBeforeMood => _currentBeforeMood;

  Map<String, double> get soundLevels => Map.unmodifiable(_soundLevels);
  bool get isSoundPlaying => _isSoundPlaying;
  int get sleepTimerMinutes => _sleepTimerMinutes;
  int get sleepRemainingSeconds => _sleepRemainingSeconds;

  List<int> get weeklyMinutes => List.unmodifiable(_weeklyMinutes);
  int get todayMinutes => _weeklyMinutes.last;
  int get totalWeeklyMinutes => _weeklyMinutes.fold(0, (a, b) => a + b);
  int get streakDays => _streakDays;
  List<JournalEntry> get entries => List.unmodifiable(_entries);

  int get activeSoundCount => _soundLevels.values.where((v) => v > 0.01).length;

  void toggleTheme(Brightness currentBrightness) {
    _themeMode = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    notifyListeners();
  }

  void setTab(int index) {
    if (_selectedTab == index) return;
    _selectedTab = index;
    notifyListeners();
  }

  void selectTechnique(BreathingTechnique technique) {
    _selectedTechnique = technique;
    notifyListeners();
  }

  void selectMinutes(int minutes) {
    _selectedMinutes = minutes;
    notifyListeners();
  }

  void setHapticPacing(bool enabled) {
    _hapticPacing = enabled;
    notifyListeners();
  }

  void setBeforeMood(MoodType mood) {
    _currentBeforeMood = mood;
    notifyListeners();
  }

  void launchQuickCalm({BreathingTechnique? technique, int? minutes}) {
    if (technique != null) _selectedTechnique = technique;
    if (minutes != null) _selectedMinutes = minutes;
    _selectedTab = 1;
    notifyListeners();
  }

  void setSoundLevel(String id, double value) {
    _soundLevels[id] = value.clamp(0.0, 1.0);
    if (value > 0.01) {
      _isSoundPlaying = true;
    } else if (activeSoundCount == 0) {
      _isSoundPlaying = false;
      cancelSleepTimer();
    }
    notifyListeners();
  }

  void applySoundPreset(SoundPreset preset) {
    for (final key in _soundLevels.keys) {
      _soundLevels[key] = preset.mix[key] ?? 0.0;
    }
    _isSoundPlaying = true;
    notifyListeners();
  }

  void toggleSoundPlayback() {
    if (activeSoundCount == 0) {
      applySoundPreset(SoundPreset.presets.first);
      return;
    }
    _isSoundPlaying = !_isSoundPlaying;
    if (!_isSoundPlaying) {
      _sleepTimer?.cancel();
    } else if (_sleepRemainingSeconds > 0) {
      _startSleepCountdown();
    }
    notifyListeners();
  }

  void clearSounds() {
    for (final key in _soundLevels.keys) {
      _soundLevels[key] = 0.0;
    }
    _isSoundPlaying = false;
    cancelSleepTimer();
    notifyListeners();
  }

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    _sleepTimerMinutes = minutes;
    _sleepRemainingSeconds = minutes * 60;
    if (minutes > 0 && _isSoundPlaying) {
      _startSleepCountdown();
    }
    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimerMinutes = 0;
    _sleepRemainingSeconds = 0;
  }

  void _startSleepCountdown() {
    _sleepTimer?.cancel();
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sleepRemainingSeconds <= 1) {
        timer.cancel();
        _sleepRemainingSeconds = 0;
        _sleepTimerMinutes = 0;
        _isSoundPlaying = false;
        notifyListeners();
      } else {
        _sleepRemainingSeconds--;
        notifyListeners();
      }
    });
  }

  void completeSession({
    required int minutes,
    required MoodType afterMood,
    String? note,
  }) {
    final added = minutes < 1 ? 1 : minutes;
    if (_weeklyMinutes.last == 0) {
      _streakDays += 1;
    }
    _weeklyMinutes[_weeklyMinutes.length - 1] += added;
    _entries.insert(
      0,
      JournalEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        mood: afterMood,
        beforeMood: _currentBeforeMood,
        sessionMinutes: added,
        note: (note != null && note.trim().isNotEmpty)
            ? note.trim()
            : 'Completed $added min of ${_selectedTechnique.name}.',
      ),
    );
    notifyListeners();
  }

  void addJournalEntry({required MoodType mood, required String note}) {
    if (note.trim().isEmpty) return;
    _entries.insert(
      0,
      JournalEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        mood: mood,
        note: note.trim(),
      ),
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    super.dispose();
  }
}
