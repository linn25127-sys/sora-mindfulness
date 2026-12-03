import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class BreathingOrb extends StatelessWidget {
  const BreathingOrb({
    super.key,
    required this.expansion,
    required this.rotation,
    required this.phaseProgress,
    required this.phaseLabel,
    required this.countdownText,
    required this.isRunning,
  });

  final double expansion;
  final double rotation;
  final double phaseProgress;
  final String phaseLabel;
  final String countdownText;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RepaintBoundary(
      child: SizedBox(
        width: 280,
        height: 280,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(280, 280),
              painter: _OrganicOrbPainter(
                expansion: expansion,
                rotation: rotation,
                phaseProgress: isRunning ? phaseProgress : 0.0,
                primary: scheme.primary,
                accent: scheme.secondary,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.92, end: 1.0).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    phaseLabel,
                    key: ValueKey(phaseLabel),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                if (isRunning && countdownText.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    countdownText,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrganicOrbPainter extends CustomPainter {
  _OrganicOrbPainter({
    required this.expansion,
    required this.rotation,
    required this.phaseProgress,
    required this.primary,
    required this.accent,
  });

  final double expansion;
  final double rotation;
  final double phaseProgress;
  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.45;
    final eased = Curves.easeInOutSine.transform(expansion.clamp(0.0, 1.0));
    final coreRadius = maxRadius * (0.46 + 0.36 * eased);

    // Outer translucent atmospheric halo
    final haloRadius = coreRadius * 1.32;
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: 0.16 + 0.10 * eased),
            primary.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: haloRadius)),
    );

    // Track ring + animated phase progress arc
    final ringRadius = maxRadius * 0.98;
    canvas.drawCircle(
      center,
      ringRadius,
      Paint()
        ..color = primary.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    if (phaseProgress > 0.005) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: ringRadius),
        -math.pi / 2,
        phaseProgress.clamp(0.0, 1.0) * 2 * math.pi,
        false,
        Paint()
          ..color = accent.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // 8 blooming organic lotus petals (two counter-rotating layers)
    const petals = 8;
    final petalOffset = coreRadius * (0.14 + 0.28 * eased);
    final petalRadius = coreRadius * (0.58 + 0.12 * eased);
    for (var i = 0; i < petals; i++) {
      final dir = i.isEven ? 1.0 : -0.65;
      final angle = rotation * dir + (i * 2 * math.pi / petals);
      final pCenter = Offset(
        center.dx + math.cos(angle) * petalOffset,
        center.dy + math.sin(angle) * petalOffset,
      );
      final color = i.isEven
          ? primary.withValues(alpha: 0.20 + 0.12 * eased)
          : accent.withValues(alpha: 0.14 + 0.10 * eased);
      canvas.drawCircle(pCenter, petalRadius, Paint()..color = color);
    }

    // Floating calm dust motes orbiting slowly
    for (var i = 0; i < 6; i++) {
      final a = rotation * 1.4 + i * (math.pi / 3);
      final r = coreRadius * (1.02 + 0.18 * math.sin(rotation * 2 + i));
      final pt = Offset(
        center.dx + math.cos(a) * r,
        center.dy + math.sin(a) * r,
      );
      canvas.drawCircle(
        pt,
        2.2 + 1.2 * eased,
        Paint()..color = Colors.white.withValues(alpha: 0.28 + 0.22 * eased),
      );
    }

    // Core serene sphere with warm radial depth
    final corePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.28, -0.32),
        radius: 0.96,
        colors: [
          Color.lerp(primary, Colors.white, 0.24)!,
          primary,
          Color.lerp(primary, const Color(0xFF172920), 0.34)!,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius));
    canvas.drawCircle(center, coreRadius * 0.86, corePaint);

    // Delicate luminous inner ring
    canvas.drawCircle(
      center,
      coreRadius * 0.86,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(covariant _OrganicOrbPainter oldDelegate) {
    return oldDelegate.expansion != expansion ||
        oldDelegate.rotation != rotation ||
        oldDelegate.phaseProgress != phaseProgress ||
        oldDelegate.primary != primary;
  }
}
