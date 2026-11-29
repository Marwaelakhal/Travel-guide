import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";

import "package:travel_guide/data/egypt_data.dart";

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

  testWidgets("Popular place card on Home opens its details", (tester) async {
    await pumpPhone(tester);
    await tester.scrollUntilVisible(
      find.text("Popular Places"),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text("Karnak Temple").first);
    await tester.pumpAndSettle();
    expect(find.text("Highlights"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
