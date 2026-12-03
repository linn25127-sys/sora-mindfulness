import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Museum-grade kinetic silk-ring breathing sculpture inspired by Apple Mindfulness & Endel.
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
        width: 300,
        height: 300,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(300, 300),
              painter: _SilkSculpturePainter(
                expansion: expansion,
                rotation: rotation,
                phaseProgress: isRunning ? phaseProgress : 0.0,
                accent: scheme.primary,
                secondary: scheme.secondary,
                isDark: isDark,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.94, end: 1.0).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    phaseLabel,
                    key: ValueKey(phaseLabel),
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1A1612),
                      fontSize: 22,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                if (isRunning && countdownText.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    countdownText,
                    style: TextStyle(
                      color: (isDark ? Colors.white : const Color(0xFF1A1612))
                          .withValues(alpha: 0.68),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.8,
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

class _SilkSculpturePainter extends CustomPainter {
  _SilkSculpturePainter({
    required this.expansion,
    required this.rotation,
    required this.phaseProgress,
    required this.accent,
    required this.secondary,
    required this.isDark,
  });

  final double expansion;
  final double rotation;
  final double phaseProgress;
  final Color accent;
  final Color secondary;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.45;
    final eased = Curves.easeInOutSine.transform(expansion.clamp(0.0, 1.0));
    final coreR = maxR * (0.42 + 0.36 * eased);

    // 1. Soft atmospheric bloom behind sculpture
    final bloomR = coreR * 1.45;
    canvas.drawCircle(
      center,
      bloomR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(
              alpha: (isDark ? 0.18 : 0.16) * (0.5 + 0.5 * eased),
            ),
            secondary.withValues(alpha: (isDark ? 0.08 : 0.06) * eased),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: bloomR)),
    );

    // 2. Whisper-thin outer compass track & luminous phase arc
    final trackR = maxR * 0.96;
    canvas.drawCircle(
      center,
      trackR,
      Paint()
        ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    if (phaseProgress > 0.004) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: trackR),
        -math.pi / 2,
        phaseProgress.clamp(0.0, 1.0) * 2 * math.pi,
        false,
        Paint()
          ..color = accent.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );
    }

    // 3. Harmonic woven silk ellipses (6 counter-rotating translucent loops)
    const loops = 6;
    for (var i = 0; i < loops; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      final dir = i.isEven ? 1.0 : -0.7;
      canvas.rotate(rotation * dir + (i * math.pi / loops));

      final rx = coreR * (0.94 + 0.18 * eased);
      final ry = coreR * (0.64 + 0.24 * eased);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: rx * 2,
        height: ry * 2,
      );

      final color = i.isEven ? accent : secondary;
      canvas.drawOval(
        rect,
        Paint()
          ..color = color.withValues(
            alpha: isDark ? 0.10 + 0.07 * eased : 0.12 + 0.08 * eased,
          )
          ..style = PaintingStyle.fill,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..color = color.withValues(
            alpha: isDark ? 0.30 + 0.16 * eased : 0.34 + 0.14 * eased,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      canvas.restore();
    }

    // 4. Inner glass-pearl core
    final innerR = coreR * 0.72;
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.35),
          radius: 1.0,
          colors: isDark
              ? [
                  accent.withValues(alpha: 0.32),
                  const Color(0xFF151C28).withValues(alpha: 0.88),
                ]
              : [
                  Colors.white.withValues(alpha: 0.92),
                  accent.withValues(alpha: 0.24),
                ],
        ).createShader(Rect.fromCircle(center: center, radius: innerR)),
    );
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..color = (isDark ? Colors.white : accent).withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _SilkSculpturePainter oldDelegate) {
    return oldDelegate.expansion != expansion ||
        oldDelegate.rotation != rotation ||
        oldDelegate.phaseProgress != phaseProgress ||
        oldDelegate.isDark != isDark;
  }
}
