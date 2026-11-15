// PART 4 – Login, Things to do & SOS report
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

import "helpers.dart";

void main() {
  testWidgets("Login screen shows first and checks the form", (tester) async {
    await pumpPhone(tester, signedIn: false);
    expect(find.text("Welcome back"), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, "Log in"));
    await tester.pump();
    expect(find.text("Enter your email"), findsOneWidget);
    expect(find.text("Enter your password"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Wrong password shows an error, sign up opens the app", (
    tester,
  ) async {
    await pumpPhone(tester, signedIn: false);
    await tester.enterText(find.byKey(const Key("email")), "demo@rafiq.app");
    await tester.enterText(find.byKey(const Key("password")), "wrong-pass");
    await tester.tap(find.widgetWithText(FilledButton, "Log in"));
    await tester.pumpAndSettle();
    expect(find.text("Wrong email or password."), findsOneWidget);

    await tester.tap(find.text("Sign up"));
    await tester.pump();
    await tester.enterText(find.byKey(const Key("name")), "Sara Ahmed");
    await tester.enterText(find.byKey(const Key("email")), "sara@test.com");
    await tester.enterText(find.byKey(const Key("password")), "secret12");
    await tester.tap(find.widgetWithText(FilledButton, "Create account"));
    await tester.pumpAndSettle();
    expect(find.text("Discover Egypt"), findsOneWidget);
    expect(find.textContaining("Sara 👋"), findsOneWidget);

    // Log out from the profile sheet -> back to login.
    await tester.tap(find.byTooltip("Profile"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Log out"));
    await tester.pumpAndSettle();
    expect(find.text("Welcome back"), findsOneWidget);
  });

  testWidgets("Continue as guest opens the dashboard", (tester) async {
    await pumpPhone(tester, signedIn: false);
    await tester.tap(find.text("Continue as guest"));
    await tester.pumpAndSettle();
    expect(find.text("Discover Egypt"), findsOneWidget);
  });

  testWidgets("Things to do and Report tabs open without errors", (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.tap(find.text("Things to do").last);
    await tester.pumpAndSettle();
    expect(find.text("Top 5 activities in Egypt"), findsOneWidget);
    await tester.tap(find.text("Report").last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
