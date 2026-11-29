import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";
import "package:google_fonts/google_fonts.dart";

import "package:travel_guide/main.dart";
import "package:travel_guide/services/auth_service.dart";

Future<void> pumpPhone(
  WidgetTester tester, {
  bool signedIn = true,
}) async {
  GoogleFonts.config.allowRuntimeFetching = false;

  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.reset);

  await auth.signOut();

  if (signedIn) await auth.signInAsGuest();

  await tester.pumpWidget(const MyApp());
  await tester.pump();
}

Future<void> tapVisible(
  WidgetTester tester,
  Finder finder,
) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
