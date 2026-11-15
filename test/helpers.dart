import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

import "package:rafiq_egypt/main.dart";
import "package:rafiq_egypt/services/auth_service.dart";

/// Shared by every test file. Runs the app at a real phone size
/// (iPhone 14: 390 x 844). [signedIn] skips the login screen as a guest.
Future<void> pumpPhone(WidgetTester tester, {bool signedIn = true}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await auth.signOut();
  if (signedIn) await auth.signInAsGuest();
  await tester.pumpWidget(const RafiqApp());
  await tester.pump();
}
