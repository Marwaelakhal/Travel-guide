// PART 2 – Explore & place details
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

import "package:rafiq_egypt/data/egypt_data.dart";

import "helpers.dart";

void main() {
  testWidgets("Explore lists every place and search filters them", (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.tap(find.text("Explore"));
    await tester.pumpAndSettle();
    expect(find.text("${allPlaces.length} places"), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, "karnak");
    await tester.pumpAndSettle();
    expect(find.text("1 places"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Tapping a place opens its details page", (tester) async {
    await pumpPhone(tester);
    await tester.tap(find.text("Explore"));
    await tester.pumpAndSettle();
    await tester.tap(find.text(allPlaces.first.name).last);
    await tester.pumpAndSettle();
    expect(find.text("Highlights"), findsOneWidget);
    expect(find.text("Open map"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
