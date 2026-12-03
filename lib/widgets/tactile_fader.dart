import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Sculpted vertical pill fader (Endel / iOS Control Center tactile feel).
/// Drag vertically or tap to adjust level cleanly — zero stock Material sliders.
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
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: active
                    ? scheme.primary.withValues(alpha: 0.42)
                    : scheme.outlineVariant,
              ),
            ),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Fluid animated fill level
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 90),
                  widthFactor: 1.0,
                  heightFactor: value.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          scheme.primary.withValues(alpha: 0.36),
                          scheme.primary.withValues(alpha: 0.16),
                        ],
                      ),
                    ),
                  ),
                ),
                // Top percentage pill
                Positioned(
                  top: 12,
                  child: Text(
                    active ? '${(value * 100).round()}%' : 'OFF',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: active
                          ? scheme.primary
                          : theme.textTheme.bodyMedium?.color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                // Bottom tactile icon
                Positioned(
                  bottom: 14,
                  child: Icon(
                    icon,
                    size: 22,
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
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active
                ? scheme.onSurface
                : theme.textTheme.bodyMedium?.color,
          ),
        ),
      ],
    );
  }
}
