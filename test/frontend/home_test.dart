// FRONTEND 1 – Home dashboard & app shell
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

import "package:rafiq_egypt/data/egypt_data.dart";

import "../helpers.dart";

void main() {
  testWidgets("Dashboard shows every section without layout errors", (
    tester,
  ) async {
    await pumpPhone(tester);
    expect(find.text("Discover Egypt"), findsOneWidget);
    for (final section in [
      "Choose your city",
      "Plan your day in Giza",
      "Ticket prices at a glance",
      "Did you know?",
      "Taste of Egypt",
      "Luxor ⇄ Aswan",
      "Traveler essentials",
      "Had a problem?",
    ]) {
      await tester.scrollUntilVisible(
        find.text(section),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(section), findsOneWidget, reason: section);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets("Museums shortcut opens Explore filtered to museums", (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.tap(find.text("Museums"));
    await tester.pumpAndSettle();
    final museums = allPlaces.where((p) => p.category == "Museum").length;
    expect(find.text("$museums places"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("City card opens Explore for that city", (tester) async {
    await pumpPhone(tester);
    await tester.scrollUntilVisible(
      find.text("Cairo").first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text("Cairo").first);
    await tester.pumpAndSettle();
    final cairo = allPlaces.where((p) => p.city.name == "cairo").length;
    expect(find.text("$cairo places"), findsOneWidget);
  });
}
