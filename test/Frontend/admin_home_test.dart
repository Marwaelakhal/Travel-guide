import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";

import "package:travel_guide/services/auth_service.dart";
import "helpers.dart";

void main() {
  testWidgets("Home shows the new sections", (tester) async {
    await pumpPhone(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining("SAY IT IN ARABIC"), findsOneWidget);
    for (final title in [
      "Open now",
      "Plan your day",
      "Festivals and events",
      "Currency converter",
      "Travel safely",
    ]) {
      await tester.ensureVisible(find.text(title));
      expect(find.text(title), findsOneWidget);
    }
    // A tourist (guest) never sees the admin button.
    expect(find.byTooltip("Admin dashboard"), findsNothing);
  });

  testWidgets("A one-day plan opens its stops", (tester) async {
    await pumpPhone(tester);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text("Giza in one day"));
    expect(find.textContaining("Pyramids of Giza – arrive"), findsOneWidget);
  });

  testWidgets("Saving a place shows it in Saved places and Recently viewed", (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text("Karnak Temple").first);
    await tester.tap(find.byTooltip("Save place"));
    await tester.pumpAndSettle();
    expect(find.byTooltip("Remove from saved"), findsOneWidget);
    await tester.tap(find.byTooltip("Back"));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text("Recently viewed"));
    expect(find.text("Recently viewed"), findsOneWidget);
    expect(find.text("Saved places"), findsOneWidget);
  });

  testWidgets("Admin adds a place and moves through the tabs", (tester) async {
    await pumpPhone(tester, signedIn: false);
    await tester.runAsync(() => auth.signIn("admin@rafiq.app", "admin123"));
    await tester.pumpAndSettle();
    // Admins land straight on their dashboard.
    expect(find.text("Open reports"), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(Tab, "Places"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Add place"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key("placeName")), "Baron Palace");
    await tester.enterText(
      find.byKey(const Key("placeAbout")),
      "Belgian palace in Heliopolis.",
    );
    await tapVisible(tester, find.widgetWithText(FilledButton, "Add place"));
    expect(find.text("Baron Palace added"), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(Tab, "Reports"));
    await tester.pumpAndSettle();
    expect(find.textContaining("No reports yet"), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(Tab, "Users"));
    await tester.pumpAndSettle();
    expect(find.text("Rihla Admin"), findsOneWidget);
    expect(find.text("Demo Traveler"), findsOneWidget);
  });
}
