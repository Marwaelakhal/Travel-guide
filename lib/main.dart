import "package:material_ui/material_ui.dart";

import "Frontend/theme.dart";
import "Frontend/navigation.dart";
import "Frontend/Screens/login_screen.dart";
import "Frontend/Screens/home_screen.dart";
import "Frontend/Screens/explore_screen.dart";
import "services/auth_service.dart";

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Travel App",
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),

      home: ValueListenableBuilder<AppUser?>(
        valueListenable: auth.currentUser,
        builder: (context, user, child) {
          if (user == null) {
            return const LoginScreen();
          }

          return const AppShell();
        },
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = Tabs.home;

  @override
  void initState() {
    super.initState();
    resetExplore();
  }

  void goTo(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(goTo: goTo),
          const ExploreScreen(),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: goTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: "Explore",
          ),
        ],
      ),
    );
  }
}