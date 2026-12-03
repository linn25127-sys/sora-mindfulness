import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Clean Swiss/iOS Control Center vertical pill fader (zero gradients, crisp tactile contrast).
class VerticalTactileFader extends StatelessWidget {
  const VerticalTactileFader({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final double value;
  final ValueChanged<double> onChanged;

  void _handleGesture(Offset localPosition, double height) {
    final next = (1.0 - (localPosition.dy / height)).clamp(0.0, 1.0);
    if ((next > 0.02) != (value > 0.02)) {
      HapticFeedback.selectionClick();
    }
    onChanged(next < 0.04 ? 0.0 : next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final active = value > 0.01;
    const faderHeight = 136.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onVerticalDragUpdate: (details) =>
              _handleGesture(details.localPosition, faderHeight),
          onTapDown: (details) =>
              _handleGesture(details.localPosition, faderHeight),
          child: Container(
            height: faderHeight,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(22),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 90),
                  widthFactor: 1.0,
                  heightFactor: value.clamp(0.0, 1.0),
                  child: ColoredBox(
                    color: scheme.primary.withValues(
                      alpha: isDark ? 0.32 : 0.16,
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  child: Text(
                    active ? '${(value * 100).round()}%' : 'OFF',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: active
                          ? scheme.primary
                          : theme.textTheme.bodyMedium?.color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 14,
                  child: Icon(
                    icon,
                    size: 21,
                    color: active
                        ? scheme.primary
                        : theme.textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active
                ? scheme.onSurface
                : theme.textTheme.bodyMedium?.color,
          ),
        ),
      ],
    );
  }
}
