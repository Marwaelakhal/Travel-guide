import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";

import "package:travel_guide/Screens/splash_screen.dart";
import "package:travel_guide/main.dart";
import "package:travel_guide/navigation.dart";
import "package:travel_guide/services/auth_service.dart";
import "package:travel_guide/theme.dart";

Future<void> pumpPhone(
  WidgetTester tester, {
  bool signedIn = true,
  bool intro = false,
}) async {
  useGoogleFonts = false; // no internet in tests
  showSplash = false; // skip the logo animation
  introSeen.value = !intro;
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await auth.signOut();
  if (signedIn) await auth.signInAsGuest();
  await tester.pumpWidget(const RafiqApp());
  await tester.pump();
}

/// Scrolls [finder] into view, then taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
