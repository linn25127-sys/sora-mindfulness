import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Ultra-lightweight 60fps organic drifting watercolor mist background.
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
      duration: const Duration(seconds: 26),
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
                  painter: _MistPainter(
                    phase: _controller.value * 2 * math.pi,
                    primary: scheme.primary,
                    accent: scheme.secondary,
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

class _MistPainter extends CustomPainter {
  _MistPainter({
    required this.phase,
    required this.primary,
    required this.accent,
    required this.isDark,
  });

  final double phase;
  final Color primary;
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha1 = isDark ? 0.14 : 0.11;
    final alpha2 = isDark ? 0.10 : 0.08;

    final orb1Center = Offset(
      size.width * (0.18 + 0.10 * math.sin(phase)),
      size.height * (0.12 + 0.04 * math.cos(phase)),
    );
    final orb1Radius = size.width * 0.72;
    canvas.drawCircle(
      orb1Center,
      orb1Radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: alpha1),
            primary.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: orb1Center, radius: orb1Radius)),
    );

    final orb2Center = Offset(
      size.width * (0.86 + 0.08 * math.cos(phase * 0.8)),
      size.height * (0.28 + 0.05 * math.sin(phase * 0.8)),
    );
    final orb2Radius = size.width * 0.62;
    canvas.drawCircle(
      orb2Center,
      orb2Radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: alpha2),
            accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: orb2Center, radius: orb2Radius)),
    );
  }

  @override
  bool shouldRepaint(covariant _MistPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.isDark != isDark;
  }
}
