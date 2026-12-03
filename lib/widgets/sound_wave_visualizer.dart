import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Smooth 60fps flowing multi-strand harmonic sine wave ribbon for live audio.
class SoundWaveVisualizer extends StatefulWidget {
  const SoundWaveVisualizer({
    super.key,
    required this.isPlaying,
    required this.energy,
    this.height = 56,
    this.color,
  });

  final bool isPlaying;
  final double energy;
  final double height;
  final Color? color;

  @override
  State<SoundWaveVisualizer> createState() => _SoundWaveVisualizerState();
}

class _SoundWaveVisualizerState extends State<SoundWaveVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseColor = widget.color ?? scheme.primary;

    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _WaveRibbonPainter(
                phase: _controller.value * 2 * math.pi,
                amplitude: widget.isPlaying
                    ? widget.energy.clamp(0.18, 1.0)
                    : 0.06,
                primary: baseColor,
                accent: scheme.secondary,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WaveRibbonPainter extends CustomPainter {
  _WaveRibbonPainter({
    required this.phase,
    required this.amplitude,
    required this.primary,
    required this.accent,
  });

  final double phase;
  final double amplitude;
  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final maxAmp = size.height * 0.36 * amplitude;

    _drawWave(
      canvas,
      size,
      midY,
      maxAmp,
      freq: 2.0,
      speed: 1.0,
      color: primary.withValues(alpha: 0.72),
      strokeWidth: 2.2,
    );
    _drawWave(
      canvas,
      size,
      midY,
      maxAmp * 0.72,
      freq: 2.8,
      speed: -1.35,
      color: accent.withValues(alpha: 0.52),
      strokeWidth: 1.6,
    );
    _drawWave(
      canvas,
      size,
      midY,
      maxAmp * 0.45,
      freq: 3.6,
      speed: 0.7,
      color: primary.withValues(alpha: 0.30),
      strokeWidth: 1.3,
    );
  }

  void _drawWave(
    Canvas canvas,
    Size size,
    double midY,
    double amp, {
    required double freq,
    required double speed,
    required Color color,
    required double strokeWidth,
  }) {
    final path = Path();
    const steps = 64;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * size.width;
      // Taper cleanly at edges so the ribbon floats organically
      final envelope = math.sin(t * math.pi);
      final y =
          midY +
          math.sin((t * freq * 2 * math.pi) + phase * speed) * amp * envelope;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _WaveRibbonPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.amplitude != amplitude;
  }
}
