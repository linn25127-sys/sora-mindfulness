import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Crisp geometric rosette breathing sculpture inspired by Apple Watch Mindfulness.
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return RepaintBoundary(
      child: SizedBox(
        width: 288,
        height: 288,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(288, 288),
              painter: _RosetteBreathPainter(
                expansion: expansion,
                rotation: rotation,
                phaseProgress: isRunning ? phaseProgress : 0.0,
                accent: scheme.primary,
                ink: scheme.onSurface,
                isDark: isDark,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    phaseLabel,
                    key: ValueKey(phaseLabel),
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1D1D1F),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.6,
                    ),
                  ),
                ),
                if (isRunning && countdownText.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    countdownText,
                    style: TextStyle(
                      color: (isDark ? Colors.white : const Color(0xFF1D1D1F))
                          .withValues(alpha: 0.65),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

class _RosetteBreathPainter extends CustomPainter {
  _RosetteBreathPainter({
    required this.expansion,
    required this.rotation,
    required this.phaseProgress,
    required this.accent,
    required this.ink,
    required this.isDark,
  });

  final double expansion;
  final double rotation;
  final double phaseProgress;
  final Color accent;
  final Color ink;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.45;
    final eased = Curves.easeInOutSine.transform(expansion.clamp(0.0, 1.0));

    // Precision outer hairline track & progress arc
    final trackR = maxR * 0.96;
    canvas.drawCircle(
      center,
      trackR,
      Paint()
        ..color = ink.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    if (phaseProgress > 0.004) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: trackR),
        -math.pi / 2,
        phaseProgress.clamp(0.0, 1.0) * 2 * math.pi,
        false,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // 6 clean overlapping translucent circles (Apple Watch Breathe geometry)
    const count = 6;
    final petalRadius = maxR * (0.28 + 0.17 * eased);
    final spread = maxR * (0.10 + 0.28 * eased);

    for (var i = 0; i < count; i++) {
      final angle = rotation + (i * 2 * math.pi / count);
      final pCenter = Offset(
        center.dx + math.cos(angle) * spread,
        center.dy + math.sin(angle) * spread,
      );
      canvas.drawCircle(
        pCenter,
        petalRadius,
        Paint()
          ..color = accent.withValues(alpha: isDark ? 0.24 : 0.16)
          ..style = PaintingStyle.fill,
      );
    }

    // Crisp center anchor disc
    final centerR = maxR * (0.34 + 0.08 * eased);
    canvas.drawCircle(
      center,
      centerR,
      Paint()
        ..color = (isDark ? const Color(0xFF161618) : Colors.white).withValues(
          alpha: 0.92,
        ),
    );
    canvas.drawCircle(
      center,
      centerR,
      Paint()
        ..color = ink.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _RosetteBreathPainter oldDelegate) {
    return oldDelegate.expansion != expansion ||
        oldDelegate.rotation != rotation ||
        oldDelegate.phaseProgress != phaseProgress ||
        oldDelegate.isDark != isDark;
  }
}
