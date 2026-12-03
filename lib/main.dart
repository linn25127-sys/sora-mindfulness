import 'package:material_ui/material_ui.dart';

import 'screens/breathe_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/sounds_screen.dart';
import 'screens/today_screen.dart';
import 'state/sora_state.dart';
import 'theme/sora_theme.dart';
import 'widgets/ambient_canvas.dart';
import 'widgets/floating_nav_bar.dart';

void main() {
  runApp(const SoraApp());
}

class SoraApp extends StatefulWidget {
  const SoraApp({super.key});

  @override
  State<SoraApp> createState() => _SoraAppState();
}

class _SoraAppState extends State<SoraApp> {
  final SoraState _state = SoraState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Sora — Mindfulness',
          debugShowCheckedModeBanner: false,
          theme: SoraTheme.light(),
          darkTheme: SoraTheme.dark(),
          themeMode: _state.themeMode,
          home: _SoraHomeShell(state: _state),
        );
      },
    );
  }
}

class _SoraHomeShell extends StatelessWidget {
  const _SoraHomeShell({required this.state});

  final SoraState state;

  @override
  Widget build(BuildContext context) {
    final screens = [
      TodayScreen(state: state),
      BreatheScreen(state: state),
      SoundsScreen(state: state),
      JournalScreen(state: state),
    ];

    return Scaffold(
      extendBody: true,
      body: AmbientMistBackground(
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.025),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(state.selectedTab),
                  child: screens[state.selectedTab],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: FloatingSoraDock(state: state),
            ),
          ],
        ),
      ),
    );
  }
}
