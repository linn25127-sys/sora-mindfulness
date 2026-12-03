import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/mindfulness_models.dart';
import '../services/sora_audio_service.dart';

class SoraState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedTab = 0;

  // Breathwork
  BreathingTechnique _selectedTechnique = BreathingTechnique.presets.first;
  int _selectedMinutes = 3;
  bool _hapticPacing = true;
  MoodType _currentBeforeMood = MoodType.anxious;

  // Real-time Native Audio Engine State
  String _activeSongId = 'none';
  double _songVolume = 0.72;
  final Map<String, double> _soundLevels = {
    for (final layer in SoundLayer.all) layer.id: 0.0,
  };
  bool _isAudioPlaying = false;
  int _sleepTimerMinutes = 0;
  int _sleepRemainingSeconds = 0;
  Timer? _sleepTimer;

  // Progress & Journal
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

  String get activeSongId => _activeSongId;
  double get songVolume => _songVolume;
  Map<String, double> get soundLevels => Map.unmodifiable(_soundLevels);
  bool get isAudioPlaying => _isAudioPlaying;
  int get sleepTimerMinutes => _sleepTimerMinutes;
  int get sleepRemainingSeconds => _sleepRemainingSeconds;

  List<int> get weeklyMinutes => List.unmodifiable(_weeklyMinutes);
  int get todayMinutes => _weeklyMinutes.last;
  int get totalWeeklyMinutes => _weeklyMinutes.fold(0, (a, b) => a + b);
  int get streakDays => _streakDays;
  List<JournalEntry> get entries => List.unmodifiable(_entries);

  int get activeSoundCount => _soundLevels.values.where((v) => v > 0.01).length;

  CalmSong? get activeSong {
    for (final s in CalmSong.tracks) {
      if (s.id == _activeSongId) return s;
    }
    return null;
  }

  bool get hasAnySoundSelected =>
      _activeSongId != 'none' || activeSoundCount > 0;

  double get energyLevel {
    if (!_isAudioPlaying) return 0.0;
    final layerSum = _soundLevels.values.fold(0.0, (a, b) => a + b);
    final songPart = _activeSongId == 'none' ? 0.0 : _songVolume;
    return ((layerSum * 0.45 + songPart) / 1.4).clamp(0.18, 1.0);
  }

  String get nowPlayingTitle {
    if (activeSong != null) return activeSong!.title;
    if (activeSoundCount == 1) {
      final activeId = _soundLevels.entries
          .firstWhere((e) => e.value > 0.01)
          .key;
      return SoundLayer.all.firstWhere((l) => l.id == activeId).name;
    }
    if (activeSoundCount > 1) return '$activeSoundCount Ambient Layers';
    return 'Stillness';
  }

  double _currentMasterGain() {
    if (_sleepTimerMinutes > 0 && _sleepRemainingSeconds <= 30) {
      return (_sleepRemainingSeconds / 30.0).clamp(0.0, 1.0);
    }
    return 1.0;
  }

  void _syncAudio() {
    SoraAudioService.instance.sync(
      playing: _isAudioPlaying,
      masterGain: _currentMasterGain(),
      songId: _activeSongId,
      songVolume: _activeSongId == 'none' ? 0.0 : _songVolume,
      layers: _soundLevels,
    );
  }

  void toggleTheme(Brightness currentBrightness) {
    HapticFeedback.selectionClick();
    _themeMode = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    notifyListeners();
  }

  void setTab(int index) {
    if (_selectedTab == index) return;
    HapticFeedback.selectionClick();
    _selectedTab = index;
    notifyListeners();
  }

  void selectTechnique(BreathingTechnique technique) {
    HapticFeedback.selectionClick();
    _selectedTechnique = technique;
    notifyListeners();
  }

  void selectMinutes(int minutes) {
    HapticFeedback.selectionClick();
    _selectedMinutes = minutes;
    notifyListeners();
  }

  void setHapticPacing(bool enabled) {
    _hapticPacing = enabled;
    notifyListeners();
  }

  void setBeforeMood(MoodType mood) {
    HapticFeedback.selectionClick();
    _currentBeforeMood = mood;
    notifyListeners();
  }

  void launchQuickCalm({BreathingTechnique? technique, int? minutes}) {
    HapticFeedback.lightImpact();
    if (technique != null) _selectedTechnique = technique;
    if (minutes != null) _selectedMinutes = minutes;
    if (!_isAudioPlaying) {
      selectSong(CalmSong.tracks.first, applyDefaultLayers: true);
    }
    _selectedTab = 1;
    notifyListeners();
  }

  void selectSong(CalmSong song, {bool applyDefaultLayers = true}) {
    HapticFeedback.lightImpact();
    if (_activeSongId == song.id && _isAudioPlaying) {
      _isAudioPlaying = false;
      _syncAudio();
      notifyListeners();
      return;
    }
    _activeSongId = song.id;
    if (_songVolume < 0.15) _songVolume = 0.72;
    if (applyDefaultLayers) {
      for (final key in _soundLevels.keys) {
        _soundLevels[key] = song.defaultLayers[key] ?? 0.0;
      }
    }
    _isAudioPlaying = true;
    _syncAudio();
    notifyListeners();
  }

  void setSongVolume(double value) {
    _songVolume = value.clamp(0.0, 1.0);
    if (_songVolume > 0.01 && _activeSongId != 'none') {
      _isAudioPlaying = true;
    }
    _syncAudio();
    notifyListeners();
  }

  void setSoundLevel(String id, double value) {
    _soundLevels[id] = value.clamp(0.0, 1.0);
    if (value > 0.01) {
      _isAudioPlaying = true;
    } else if (!hasAnySoundSelected) {
      _isAudioPlaying = false;
      cancelSleepTimer();
    }
    _syncAudio();
    notifyListeners();
  }

  void toggleAudioPlayback() {
    HapticFeedback.lightImpact();
    if (!hasAnySoundSelected) {
      selectSong(CalmSong.tracks.first, applyDefaultLayers: true);
      return;
    }
    _isAudioPlaying = !_isAudioPlaying;
    if (!_isAudioPlaying) {
      _sleepTimer?.cancel();
    } else if (_sleepRemainingSeconds > 0) {
      _startSleepCountdown();
    }
    _syncAudio();
    notifyListeners();
  }

  void clearAudio() {
    HapticFeedback.selectionClick();
    _activeSongId = 'none';
    for (final key in _soundLevels.keys) {
      _soundLevels[key] = 0.0;
    }
    _isAudioPlaying = false;
    cancelSleepTimer();
    SoraAudioService.instance.stop();
    notifyListeners();
  }

  void setSleepTimer(int minutes) {
    HapticFeedback.selectionClick();
    _sleepTimer?.cancel();
    _sleepTimerMinutes = minutes;
    _sleepRemainingSeconds = minutes * 60;
    if (minutes > 0 && _isAudioPlaying) {
      _startSleepCountdown();
    }
    _syncAudio();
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
        _isAudioPlaying = false;
        _syncAudio();
        notifyListeners();
      } else {
        _sleepRemainingSeconds--;
        if (_sleepRemainingSeconds <= 30) {
          _syncAudio();
        }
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
    HapticFeedback.lightImpact();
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
    SoraAudioService.instance.stop();
    super.dispose();
  }
}
