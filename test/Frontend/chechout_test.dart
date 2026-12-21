// FRONTEND – the TEST checkout: test cards only, real cards refused.
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

import "package:travel_guide/screens/stays/test_checkout.dart";
import "package:travel_guide/services/payment_service.dart";

/// Opens the checkout; [got] receives what it returns.
Future<void> openCheckout(
  WidgetTester tester,
  void Function(TestCard?) got,
) async {
  tester.view.physicalSize = const Size(900, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () async =>
              got(await openTestCheckout(c, amount: 648, what: "Deposit")),
          child: const Text("open"),
        ),
      ),
    ),
  );
  await tester.tap(find.text("open"));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("tap a test card and pay", (tester) async {
    TestCard? got;
    await openCheckout(tester, (c) => got = c);
    expect(find.textContaining("TEST MODE"), findsOneWidget);
    expect(find.text("648 EGP"), findsOneWidget);

    await tester.tap(find.byKey(const Key("testcard-4242424242424242")));
    await tester.pump();
    await tester.tap(find.byKey(const Key("payButton")));
    await tester.pumpAndSettle();
    expect(got?.last4, "4242");
    expect(find.textContaining("TEST MODE"), findsNothing); // closed
  });

  testWidgets("a real-looking card is refused", (tester) async {
    TestCard? got;
    await openCheckout(tester, (c) => got = c);
    await tester.enterText(find.byKey(const Key("cardName")), "Tom");
    await tester.enterText(
      find.byKey(const Key("cardNumber")),
      "4111 1111 1111 1111",
    );
    await tester.tap(find.byKey(const Key("payButton")));
    await tester.pump();
    expect(find.textContaining("no real cards"), findsOneWidget);
    expect(find.textContaining("TEST MODE"), findsOneWidget); // still open
    expect(got, isNull);
  });
}
