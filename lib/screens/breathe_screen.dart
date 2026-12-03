import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/mindfulness_models.dart';
import '../state/sora_state.dart';
import '../widgets/breathing_orb.dart';

enum _BreathPhase { inhale, hold, exhale, rest }

class BreatheScreen extends StatefulWidget {
  const BreatheScreen({super.key, required this.state});

  final SoraState state;

  @override
  State<BreatheScreen> createState() => _BreatheScreenState();
}

class _BreatheScreenState extends State<BreatheScreen>
    with TickerProviderStateMixin {
  late final AnimationController _breathController;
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
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _phaseTimer?.cancel();
    _breathController.dispose();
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
    _breathController.animateTo(
      0.25,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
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
    _breathController.animateTo(
      0.25,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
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
    if (!_isRunning) return 'Ready';
    switch (_phase) {
      case _BreathPhase.inhale:
        return 'Inhale';
      case _BreathPhase.hold:
        return 'Hold';
      case _BreathPhase.exhale:
        return 'Exhale';
      case _BreathPhase.rest:
        return 'Rest';
    }
  }

  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _showCompletionSheet(int minutes) async {
    var selectedAfterMood = MoodType.calm;
    final noteController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                8,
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
                    'Before: ${widget.state.currentBeforeMood.label}  •  $minutes min logged. How do you feel now?',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: MoodType.values.map((mood) {
                      return ChoiceChip(
                        label: Text(mood.label),
                        avatar: Icon(mood.icon, size: 17),
                        selected: selectedAfterMood == mood,
                        onSelected: (_) =>
                            setModalState(() => selectedAfterMood = mood),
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
                        borderRadius: BorderRadius.circular(16),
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
                          borderRadius: BorderRadius.circular(18),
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Text('Breathe', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          '${tech.name} (${tech.patternLabel}) • ${tech.benefit}',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),

        // 60fps Organic Breathing Orb
        Center(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _breathController,
              _rotationController,
            ]),
            builder: (context, _) {
              return BreathingOrb(
                expansion: _breathController.value,
                rotation: _rotationController.value * 2 * math.pi,
                phaseLabel: _phaseLabel(),
                countdownText: _phaseSecondsLeft > 0
                    ? '${_phaseSecondsLeft}s'
                    : '',
                isRunning: _isRunning,
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Session Remaining Time + Primary Start/Stop Button
        Center(
          child: Text(
            _formatTime(displaySeconds),
            style: theme.textTheme.titleLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: _isRunning ? _stopSession : _startSession,
              icon: Icon(
                _isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
              ),
              label: Text(
                _isRunning ? 'End Session' : 'Start Breathing',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),

        // Duration Picker + Eyes-Closed Haptic Toggle
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Session Duration', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  children: [1, 3, 5, 10].map((min) {
                    final selected = widget.state.selectedMinutes == min;
                    return ChoiceChip(
                      label: Text('$min min'),
                      selected: selected,
                      onSelected: _isRunning
                          ? null
                          : (_) {
                              widget.state.selectMinutes(min);
                              setState(() => _remainingSeconds = min * 60);
                            },
                    );
                  }).toList(),
                ),
                const Divider(height: 28),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Eyes-closed haptic pacing'),
                  subtitle: const Text(
                    'Gentle vibration cues on inhale, hold, and exhale',
                  ),
                  value: widget.state.hapticPacing,
                  onChanged: widget.state.setHapticPacing,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Technique Selector Cards
        Text('Breathing Techniques', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        ...BreathingTechnique.presets.map((item) {
          final selected = tech.id == item.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              color: selected
                  ? scheme.primaryContainer.withValues(alpha: 0.55)
                  : null,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _isRunning
                    ? null
                    : () => widget.state.selectTechnique(item),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: theme.textTheme.titleMedium),
                            const SizedBox(height: 3),
                            Text(
                              item.subtitle,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? scheme.primary
                              : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          item.patternLabel,
                          style: TextStyle(
                            color: selected
                                ? scheme.onPrimary
                                : scheme.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
