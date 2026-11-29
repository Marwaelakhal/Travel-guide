import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";

import "helpers.dart";

Finder field(String key) => find.descendant(
  of: find.byKey(Key(key)).last,
  matching: find.byType(TextField),
);

void main() {
  testWidgets("Login checks the form", (tester) async {
    await pumpPhone(tester, signedIn: false);
    expect(find.text("Login Account"), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(FilledButton, "Log In"));
    expect(find.text("Enter your email"), findsOneWidget);
    expect(find.text("Enter your password"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Wrong password, then sign up opens the app, then log out", (
    tester,
  ) async {
    await pumpPhone(tester, signedIn: false);
    await tester.enterText(field("email"), "demo@rafiq.app");
    await tester.enterText(field("password"), "wrong-pass");
    await tapVisible(tester, find.widgetWithText(FilledButton, "Log In"));
    expect(find.text("Wrong email or password."), findsOneWidget);

    await tapVisible(tester, find.text("Create New Account"));
    expect(find.text("Create Account"), findsOneWidget);
    await tester.enterText(field("name"), "Sara Ahmed");
    await tester.enterText(field("email"), "sara@test.com");
    await tester.enterText(field("password"), "secret12");
    await tester.enterText(field("confirm"), "secret12");
    await tapVisible(tester, find.widgetWithText(FilledButton, "Sign Up"));
    expect(find.text("Explore Egypt!"), findsOneWidget);
    expect(find.text("Hello, Sara"), findsOneWidget);

    await tapVisible(tester, find.byTooltip("Log out"));
    expect(find.text("Login Account"), findsOneWidget);
  });

  testWidgets("Forgot password sends a reset link and goes back", (
    tester,
  ) async {
    await pumpPhone(tester, signedIn: false);
    await tapVisible(tester, find.text("Forget Password?"));
    expect(find.text("Forgot Password?"), findsOneWidget);
    await tester.enterText(field("email"), "demo@rafiq.app");
    await tapVisible(tester, find.text("Send Reset Link"));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining("reset link was sent"), findsOneWidget);
    await tapVisible(tester, find.text("Back to Login"));
    expect(find.text("Login Account"), findsOneWidget);
  });

  testWidgets("Continue as guest opens the home", (tester) async {
    await pumpPhone(tester, signedIn: false);
    await tapVisible(tester, find.text("Continue as guest"));
    expect(find.text("Explore Egypt!"), findsOneWidget);
  });
}
