import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class BreathingOrb extends StatelessWidget {
  const BreathingOrb({
    super.key,
    required this.expansion,
    required this.rotation,
    required this.phaseLabel,
    required this.countdownText,
    required this.isRunning,
  });

  /// 0.0 (fully exhaled) to 1.0 (fully inhaled)
  final double expansion;

  /// Continuous slow angle in radians for organic drift
  final double rotation;
  final String phaseLabel;
  final String countdownText;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 268,
      height: 268,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(268, 268),
            painter: _OrganicOrbPainter(
              expansion: expansion,
              rotation: rotation,
              primary: scheme.primary,
              accent: scheme.secondary,
              surface: scheme.surface,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                phaseLabel,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              if (isRunning && countdownText.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  countdownText,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _OrganicOrbPainter extends CustomPainter {
  _OrganicOrbPainter({
    required this.expansion,
    required this.rotation,
    required this.primary,
    required this.accent,
    required this.surface,
  });

  final double expansion;
  final double rotation;
  final Color primary;
  final Color accent;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.46;
    final eased = Curves.easeInOutSine.transform(expansion.clamp(0.0, 1.0));
    final coreRadius = maxRadius * (0.48 + 0.38 * eased);

    // Outer breathing halo
    final haloPaint = Paint()
      ..color = primary.withValues(alpha: 0.10 + 0.08 * eased)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, coreRadius * 1.24, haloPaint);

    // Subtle concentric guide ring
    final guidePaint = Paint()
      ..color = primary.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, maxRadius * 0.96, guidePaint);

    // 6 overlapping organic lotus petals that bloom smoothly with breath
    const petalCount = 6;
    final petalOffset = coreRadius * (0.14 + 0.24 * eased);
    final petalRadius = coreRadius * (0.64 + 0.10 * eased);

    for (var i = 0; i < petalCount; i++) {
      final angle = rotation + (i * 2 * math.pi / petalCount);
      final petalCenter = Offset(
        center.dx + math.cos(angle) * petalOffset,
        center.dy + math.sin(angle) * petalOffset,
      );
      final petalColor = i.isEven
          ? primary.withValues(alpha: 0.22 + 0.10 * eased)
          : accent.withValues(alpha: 0.16 + 0.08 * eased);
      canvas.drawCircle(petalCenter, petalRadius, Paint()..color = petalColor);
    }

    // Core serene sphere with warm radial gradient
    final corePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.3),
        radius: 0.95,
        colors: [
          Color.lerp(primary, Colors.white, 0.20)!,
          primary,
          Color.lerp(primary, const Color(0xFF1F352B), 0.28)!,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius));
    canvas.drawCircle(center, coreRadius * 0.88, corePaint);

    // Crisp delicate inner ring
    final innerRing = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, coreRadius * 0.88, innerRing);
  }

  @override
  bool shouldRepaint(covariant _OrganicOrbPainter oldDelegate) {
    return oldDelegate.expansion != expansion ||
        oldDelegate.rotation != rotation ||
        oldDelegate.primary != primary ||
        oldDelegate.accent != accent;
  }
}
