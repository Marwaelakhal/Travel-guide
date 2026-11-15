import "package:flutter/material.dart";

import "navigation.dart";
import "screens/activities_screen.dart";
import "screens/explore_screen.dart";
import "screens/home_screen.dart";
import "screens/login_screen.dart";
import "screens/report_screen.dart";
import "services/auth_service.dart";
import "theme.dart";

void main() => runApp(const RafiqApp());

class RafiqApp extends StatelessWidget {
  const RafiqApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: "Rafiq – Egypt Guide",
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    // On wide screens (web / desktop) keep the app phone-sized and centered.
    builder: (context, child) => ColoredBox(
      color: const Color(0xFFEDE7DC),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: child,
        ),
      ),
    ),
    // Nobody signed in -> login screen; signed in -> the app tabs.
    home: ValueListenableBuilder<AppUser?>(
      valueListenable: auth.currentUser,
      builder: (_, user, _) =>
          user == null ? const LoginScreen() : const MainShell(),
    ),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = Tabs.home;

  void _goTo(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(goTo: _goTo),
          const ExploreScreen(),
          const ActivitiesScreen(),
          const ReportScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          if (i == Tabs.explore && _tab != Tabs.explore) resetExplore();
          _goTo(i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: "Explore",
          ),
          NavigationDestination(
            icon: Icon(Icons.local_activity_outlined),
            selectedIcon: Icon(Icons.local_activity),
            label: "Things to do",
          ),
          NavigationDestination(
            icon: Icon(Icons.sos_outlined, color: Colors.red),
            selectedIcon: Icon(Icons.sos, color: Colors.red),
            label: "Report",
          ),
        ],
      ),
    );
  }
}
