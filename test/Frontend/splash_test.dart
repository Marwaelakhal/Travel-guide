// FRONTEND – the opening logo animation hands over to the app.
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

import "package:travel_guide/screens/splash_screen.dart";

void main() {
  testWidgets("logo animation, then the app", (tester) async {
    showSplash = true;
    addTearDown(() => showSplash = false);
    await tester.pumpWidget(
      const MaterialApp(home: SplashGate(child: Text("the app"))),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text("RIHLA"), findsOneWidget);
    expect(find.text("DISCOVER EGYPT"), findsOneWidget);
    expect(find.text("the app"), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text("RIHLA"), findsNothing);
    expect(find.text("the app"), findsOneWidget);
  });
}
