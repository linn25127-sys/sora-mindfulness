import 'package:material_ui/material_ui.dart';

import 'screens/breathe_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/sounds_screen.dart';
import 'screens/today_screen.dart';
import 'state/sora_state.dart';
import 'theme/sora_theme.dart';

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
      body: SafeArea(
        child: IndexedStack(index: state.selectedTab, children: screens),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.selectedTab,
        onDestinationSelected: state.setTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.air_outlined),
            selectedIcon: Icon(Icons.air_rounded),
            label: 'Breathe',
          ),
          NavigationDestination(
            icon: Icon(Icons.graphic_eq_outlined),
            selectedIcon: Icon(Icons.graphic_eq_rounded),
            label: 'Sounds',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book_rounded),
            label: 'Journal',
          ),
        ],
      ),
    );
  }
}
