import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:material_ui/material_ui.dart";

import "data/repository.dart";
import "firebase_options.dart";

import "navigation.dart";
import "screens/admin/admin_screen.dart";
import "screens/explore_screen.dart";
import "screens/home_screen.dart";
import "screens/login_screen.dart";
import "screens/notices_screen.dart";
import "screens/splash_screen.dart";
import "screens/onboarding_screen.dart";
import "screens/partner/partner_screen.dart";
import "screens/profile_screen.dart";
import "screens/report_screen.dart";
import "screens/verify_email_screen.dart";
import "services/auth_service.dart";
import "services/business_service.dart";
import "services/firebase/firebase_auth_service.dart";
import "services/firebase/firebase_sync.dart";
import "services/firebase/firestore_store.dart";
import "services/notice_service.dart";
import "services/photo_service.dart";
import "services/report_service.dart";
import "theme.dart";
import "widgets/common.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  connectFirebase();
  notices.arrived.addListener(_popUp);
  runApp(const RafiqApp());
}

final _messenger = GlobalKey<ScaffoldMessengerState>();
final _navigator = GlobalKey<NavigatorState>();

/// A new notification arrived while the app is open: show it at the bottom.
void _popUp() {
  final n = notices.arrived.value;
  if (n == null) return;
  _messenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 6),
        content: Text("${n.title}\n${n.body}", maxLines: 3),
        action: SnackBarAction(
          label: "View",
          onPressed: () => _navigator.currentState?.push(
            MaterialPageRoute(builder: (_) => const NoticesScreen()),
          ),
        ),
      ),
    );
}

/// Points the app's services at the Rihla Egypt Firebase project: real
/// accounts, and every listing, booking, review, report and favourite is
/// saved in Firestore and updated live.
void connectFirebase() {
  final db = FirebaseFirestore.instance;
  final store = FirestoreStore(db);
  final business = LocalBusinessService(store: store);
  final places = LocalRepository(store: store);
  final reportBox = LocalReportService(store: store);
  auth = FirebaseAuthService(FirebaseAuth.instance, db);
  partners = business;
  repo = places;
  reports = reportBox;
  notices = NoticeService(store: store);
  photos = LocalPhotoService(
    store: store,
    fetch: (id) async => (await db.collection("images").doc(id).get()).data(),
  );
  FirebaseSync(
    db: db,
    auth: auth,
    partners: business,
    repo: places,
    reports: reportBox,
    notices: notices,
  ).start();
}

class RafiqApp extends StatelessWidget {
  const RafiqApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: "Rihla – Discover Egypt",
    debugShowCheckedModeBanner: false,
    scaffoldMessengerKey: _messenger,
    navigatorKey: _navigator,
    theme: buildTheme(),
    // Intro first, then login; signed in -> the app tabs.
    // The logo animation first, then the app.
    home: SplashGate(
      child: ValueListenableBuilder<bool>(
        valueListenable: introSeen,
        builder: (_, seen, _) => ValueListenableBuilder<AppUser?>(
          valueListenable: auth.currentUser,
          builder: (_, user, _) {
            // New accounts confirm their email first (stops fake emails).
            if (user != null && user.mustVerifyEmail) {
              return const VerifyEmailScreen();
            }
            if (user != null && user.isPartner) return const PartnerScreen();
            // The Rihla team lands on its dashboard; the tourist app is one tap away.
            if (user != null && user.isAdmin) return const AdminScreen();
            if (user != null) return const MainShell();
            return seen ? const LoginScreen() : const OnboardingScreen();
          },
        ),
      ),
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

  void _pick(int i) {
    if (i == Tabs.explore && _tab != Tabs.explore) resetExplore();
    _goTo(i);
  }

  static const _items = [
    (Icons.home_outlined, Icons.home, "Home"),
    (Icons.explore_outlined, Icons.explore, "Explore"),
    (Icons.warning_amber_outlined, Icons.warning_amber, "SOS"),
    (Icons.person_outline, Icons.person, "Profile"),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = IndexedStack(
      index: _tab,
      children: [
        PageWidth(max: 1100, child: HomeScreen(goTo: _goTo)),
        const PageWidth(max: 1100, child: ExploreScreen()),
        const PageWidth(max: 760, child: ReportScreen()),
        PageWidth(max: 760, child: ProfileScreen(goTo: _goTo)),
      ],
    );
    // Computer / tablet: menu on the side, page uses the whole window.
    if (MediaQuery.sizeOf(context).width >= wideBreakpoint) {
      final big = MediaQuery.sizeOf(context).width >= 1100;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _tab,
              onDestinationSelected: _pick,
              extended: big,
              labelType: big
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: big
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const RihlaLogo(size: 40),
                          const SizedBox(width: 10),
                          Text("Rihla", style: serif(size: 28)),
                        ],
                      )
                    : const RihlaLogo(size: 44),
              ),
              trailing: auth.currentUser.value?.isGuest == true
                  ? null
                  : const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: NoticeBell(),
                    ),
              destinations: [
                for (final (icon, selected, label) in _items)
                  NavigationRailDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: Text(label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: pages),
          ],
        ),
      );
    }
    return Scaffold(
      body: pages,
      // Phone: the 4 tabs of the Figma at the bottom.
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _pick,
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
          NavigationDestination(
            icon: Icon(Icons.warning_amber_outlined),
            selectedIcon: Icon(Icons.warning_amber),
            label: "SOS",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
