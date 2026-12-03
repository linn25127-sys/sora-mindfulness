import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/mindfulness_models.dart';
import '../state/sora_state.dart';
import '../widgets/breathing_orb.dart';

enum _BreathPhase { inhale, hold, exhale, rest }

/// Full-screen distraction-free Breathwork Sanctuary.
class BreatheScreen extends StatefulWidget {
  const BreatheScreen({super.key, required this.state});

  final SoraState state;

  @override
  State<BreatheScreen> createState() => _BreatheScreenState();
}

class _BreatheScreenState extends State<BreatheScreen>
    with TickerProviderStateMixin {
  late final AnimationController _breathController;
  late final AnimationController _phaseProgressController;
  late final AnimationController _rotationController;

  bool _isRunning = false;
  _BreathPhase _phase = _BreathPhase.inhale;
  int _remainingSeconds = 180;
  int _phaseSecondsLeft = 0;
  Timer? _sessionTimer;
  Timer? _phaseTimer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.state.selectedMinutes * 60;
    _breathController = AnimationController(vsync: this, value: 0.25);
    _phaseProgressController = AnimationController(vsync: this, value: 0.0);
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 36),
    )..repeat();
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _phaseTimer?.cancel();
    _breathController.dispose();
    _phaseProgressController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _triggerHaptic(_BreathPhase phase) {
    if (!widget.state.hapticPacing) return;
    switch (phase) {
      case _BreathPhase.inhale:
        HapticFeedback.mediumImpact();
      case _BreathPhase.hold:
        HapticFeedback.selectionClick();
      case _BreathPhase.exhale:
        HapticFeedback.lightImpact();
      case _BreathPhase.rest:
        HapticFeedback.selectionClick();
    }
  }

  void _startSession() {
    final totalSeconds = widget.state.selectedMinutes * 60;
    setState(() {
      _isRunning = true;
      _remainingSeconds = totalSeconds;
    });

    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        _finishSession();
      } else {
        setState(() => _remainingSeconds--);
      }
    });

    _enterPhase(_BreathPhase.inhale);
  }

  void _stopSession() {
    _sessionTimer?.cancel();
    _phaseTimer?.cancel();
    _phaseProgressController.stop();
    _phaseProgressController.value = 0.0;
    _breathController.animateTo(
      0.25,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
    setState(() {
      _isRunning = false;
      _remainingSeconds = widget.state.selectedMinutes * 60;
      _phaseSecondsLeft = 0;
    });
  }

  void _finishSession() {
    _sessionTimer?.cancel();
    _phaseTimer?.cancel();
    _phaseProgressController.stop();
    _phaseProgressController.value = 0.0;
    _breathController.animateTo(
      0.25,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
    if (widget.state.hapticPacing) {
      HapticFeedback.heavyImpact();
    }
    final completedMinutes = widget.state.selectedMinutes;
    setState(() {
      _isRunning = false;
      _remainingSeconds = completedMinutes * 60;
      _phaseSecondsLeft = 0;
    });
    _showCompletionSheet(completedMinutes);
  }

  void _enterPhase(_BreathPhase next) {
    if (!_isRunning || !mounted) return;
    final tech = widget.state.selectedTechnique;
    int durationSec;
    double targetValue;

    switch (next) {
      case _BreathPhase.inhale:
        durationSec = tech.inhaleSeconds;
        targetValue = 1.0;
      case _BreathPhase.hold:
        durationSec = tech.holdSeconds;
        targetValue = 1.0;
      case _BreathPhase.exhale:
        durationSec = tech.exhaleSeconds;
        targetValue = 0.0;
      case _BreathPhase.rest:
        durationSec = tech.holdAfterExhaleSeconds;
        targetValue = 0.0;
    }

    if (durationSec <= 0) {
      _enterPhase(_nextPhase(next));
      return;
    }

    _triggerHaptic(next);
    setState(() {
      _phase = next;
      _phaseSecondsLeft = durationSec;
    });

    _breathController.animateTo(
      targetValue,
      duration: Duration(seconds: durationSec),
      curve: Curves.easeInOutSine,
    );
    _phaseProgressController
      ..duration = Duration(seconds: durationSec)
      ..forward(from: 0.0);

    _phaseTimer?.cancel();
    _phaseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isRunning) {
        timer.cancel();
        return;
      }
      if (_phaseSecondsLeft <= 1) {
        timer.cancel();
        _enterPhase(_nextPhase(next));
      } else {
        setState(() => _phaseSecondsLeft--);
      }
    });
  }

  _BreathPhase _nextPhase(_BreathPhase current) {
    switch (current) {
      case _BreathPhase.inhale:
        return _BreathPhase.hold;
      case _BreathPhase.hold:
        return _BreathPhase.exhale;
      case _BreathPhase.exhale:
        return _BreathPhase.rest;
      case _BreathPhase.rest:
        return _BreathPhase.inhale;
    }
  }

  String _phaseLabel() {
    if (!_isRunning) return 'TAP';
    switch (_phase) {
      case _BreathPhase.inhale:
        return 'INHALE';
      case _BreathPhase.hold:
        return 'HOLD';
      case _BreathPhase.exhale:
        return 'EXHALE';
      case _BreathPhase.rest:
        return 'REST';
    }
  }

  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _openConfigSheet() {
    if (_isRunning) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return ListenableBuilder(
          listenable: widget.state,
          builder: (context, _) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Breathing Pattern',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 14),
                    ...BreathingTechnique.presets.map((item) {
                      final selected =
                          widget.state.selectedTechnique.id == item.id;
                      return GestureDetector(
                        onTap: () => widget.state.selectTechnique(item),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected
                                  ? scheme.primary.withValues(alpha: 0.5)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    Text(
                                      item.subtitle,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                item.patternLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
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
                    const SizedBox(height: 8),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Eyes-closed haptic cues'),
                      value: widget.state.hapticPacing,
                      onChanged: widget.state.setHapticPacing,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showCompletionSheet(int minutes) async {
    var selectedAfterMood = MoodType.calm;
    final noteController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                6,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Session complete', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Before: ${widget.state.currentBeforeMood.label} • $minutes min logged. How do you feel now?',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: MoodType.values.map((mood) {
                      final selected = selectedAfterMood == mood;
                      return GestureDetector(
                        onTap: () =>
                            setModalState(() => selectedAfterMood = mood),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? scheme.primary
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            mood.label,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: selected
                                  ? scheme.onPrimary
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: noteController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Optional one-line reflection...',
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                        widget.state.completeSession(
                          minutes: minutes,
                          afterMood: selectedAfterMood,
                          note: noteController.text,
                        );
                        Navigator.of(context).pop();
                      },
                      child: const Text('Save Mindful Session'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    noteController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tech = widget.state.selectedTechnique;
    final displaySeconds = _isRunning
        ? _remainingSeconds
        : widget.state.selectedMinutes * 60;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 150),
      child: Column(
        children: [
          // Top minimal technique selector pill
          Row(
            children: [
              GestureDetector(
                onTap: _openConfigSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${tech.name} • ${tech.patternLabel}',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: scheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Text(
                _formatTime(displaySeconds),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),

          const Spacer(),

          // Centerpiece Kinetic Silk Breathing Sculpture
          GestureDetector(
            onTap: _isRunning ? _stopSession : _startSession,
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _breathController,
                _phaseProgressController,
                _rotationController,
              ]),
              builder: (context, _) {
                return BreathingOrb(
                  expansion: _breathController.value,
                  rotation: _rotationController.value * 2 * math.pi,
                  phaseProgress: _phaseProgressController.value,
                  phaseLabel: _phaseLabel(),
                  countdownText: _phaseSecondsLeft > 0
                      ? '${_phaseSecondsLeft}s'
                      : '',
                  isRunning: _isRunning,
                );
              },
            ),
          ),

          const Spacer(),

          // Minimal Duration Strip (fades out gently while breathing)
          AnimatedOpacity(
            opacity: _isRunning ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: _isRunning,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [1, 3, 5, 10].map((min) {
                  final selected = widget.state.selectedMinutes == min;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: GestureDetector(
                      onTap: () {
                        widget.state.selectMinutes(min);
                        setState(() => _remainingSeconds = min * 60);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? scheme.primary
                              : scheme.surface.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected
                                ? scheme.primary
                                : scheme.outlineVariant,
                          ),
                        ),
                        child: Text(
                          '${min}m',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? scheme.onPrimary
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Minimal Action Pill
          GestureDetector(
            onTap: _isRunning ? _stopSession : _startSession,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 14),
              decoration: BoxDecoration(
                color: _isRunning
                    ? scheme.surface.withValues(alpha: 0.85)
                    : scheme.primary,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: _isRunning ? scheme.outlineVariant : scheme.primary,
                ),
              ),
              child: Text(
                _isRunning ? 'End Session' : 'Begin Breathing',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: _isRunning ? scheme.onSurface : scheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
