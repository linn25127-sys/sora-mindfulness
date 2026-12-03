import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Atmospheric twilight horizon & delicate starlight canvas (60fps, RepaintBoundary isolated).
class AmbientMistBackground extends StatefulWidget {
  const AmbientMistBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AmbientMistBackground> createState() => _AmbientMistBackgroundState();
}

class _AmbientMistBackgroundState extends State<AmbientMistBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 34),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _HorizonPainter(
                    phase: _controller.value * 2 * math.pi,
                    accent: scheme.primary,
                    secondary: scheme.secondary,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _HorizonPainter extends CustomPainter {
  _HorizonPainter({
    required this.phase,
    required this.accent,
    required this.secondary,
    required this.isDark,
  });

  final double phase;
  final Color accent;
  final Color secondary;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    // Top atmospheric horizon glow
    final topCenter = Offset(
      size.width * (0.5 + 0.14 * math.sin(phase)),
      size.height * 0.06,
    );
    final topRadius = size.width * 0.92;
    canvas.drawCircle(
      topCenter,
      topRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            secondary.withValues(alpha: isDark ? 0.14 : 0.09),
            secondary.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: topCenter, radius: topRadius)),
    );

    // Subtle warm champagne whisper near lower horizon
    final warmCenter = Offset(
      size.width * (0.24 + 0.12 * math.cos(phase * 0.7)),
      size.height * 0.42,
    );
    final warmRadius = size.width * 0.70;
    canvas.drawCircle(
      warmCenter,
      warmRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: isDark ? 0.075 : 0.08),
            accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: warmCenter, radius: warmRadius)),
    );

    // Ultra-delicate twinkling starlight in dark mode
    if (isDark) {
      const stars = [
        (0.14, 0.09, 1.1, 0.0),
        (0.32, 0.16, 0.9, 1.2),
        (0.68, 0.08, 1.3, 2.4),
        (0.84, 0.19, 1.0, 3.6),
        (0.52, 0.23, 0.85, 4.8),
        (0.22, 0.31, 0.95, 5.5),
        (0.79, 0.33, 1.15, 0.9),
      ];
      for (final s in stars) {
        final twinkle = 0.22 + 0.38 * (0.5 + 0.5 * math.sin(phase * 2 + s.$4));
        canvas.drawCircle(
          Offset(size.width * s.$1, size.height * s.$2),
          s.$3,
          Paint()..color = Colors.white.withValues(alpha: twinkle),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HorizonPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.isDark != isDark;
  }
}
