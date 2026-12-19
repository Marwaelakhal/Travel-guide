// FRONTEND 1 – Home (Figma design) and app shell
import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";

import "package:travel_guide/data/egypt_data.dart";

import "../helpers.dart";

void main() {
  testWidgets("Home shows the Figma tiles and sections without errors", (
    tester,
  ) async {
    await pumpPhone(tester);
    expect(find.text("Explore Egypt!"), findsOneWidget);
    for (final tile in [
      "Governorates",
      "Hotels",
      "Restaurants",
      "Culture",
      "My bookings",
      "Historical",
      "Activities",
      "Transport",
      "Saved Places",
    ]) {
      expect(find.text(tile), findsOneWidget, reason: tile);
    }
    for (final section in ["Popular Places", "Feel the culture"]) {
      await tester.scrollUntilVisible(
        find.text(section),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(section), findsOneWidget, reason: section);
    }
    expect(find.text("Karnak Temple"), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Historical tile opens Explore filtered to history", (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.tap(find.text("Historical"));
    await tester.pumpAndSettle();
    final history = allPlaces.where((p) => p.category == "History").length;
    expect(find.text("$history places"), findsOneWidget);
  });

  testWidgets("Governorates opens Explore for the chosen city", (tester) async {
    await pumpPhone(tester);
    await tester.tap(find.text("Governorates"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Cairo").last);
    await tester.pumpAndSettle();
    final cairo = allPlaces.where((p) => p.city.name == "cairo").length;
    expect(find.text("$cairo places"), findsOneWidget);
  });

  testWidgets("Bottom bar has the 4 Figma tabs", (tester) async {
    await pumpPhone(tester);
    for (final tab in ["Home", "Explore", "SOS", "Profile"]) {
      expect(find.text(tab), findsWidgets, reason: tab);
    }
    await tester.tap(find.text("Profile"));
    await tester.pumpAndSettle();
    expect(find.text("Log in or sign up"), findsOneWidget);
  });
}
