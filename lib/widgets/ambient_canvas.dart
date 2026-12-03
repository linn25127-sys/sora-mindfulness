import 'package:material_ui/material_ui.dart';

/// Pure, distraction-free Swiss canvas — zero AI gradients or artificial glow blobs.
class AmbientMistBackground extends StatelessWidget {
  const AmbientMistBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
  }
}
