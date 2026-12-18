// BACKEND 2 – Test payments (no real money).
import "package:flutter_test/flutter_test.dart";
import "package:travel_guide/services/payment_service.dart";

TestCard card(String number, {String name = "Tom"}) => TestCard(
  number: number,
  expMonth: 12,
  expYear: DateTime.now().year + 2,
  cvc: "123",
  name: name,
);

void main() {
  test("a test card shows its brand and last 4 digits", () {
    final c = card("4242 4242 4242 4242");
    expect(c.number, "4242424242424242");
    expect(c.last4, "4242");
    expect(c.brand, "Visa");
  });

  test("only test cards are accepted", () {
    expect(testCardProblem(card("4242 4242 4242 4242")), isNull);
    expect(testCardProblem(card("4111111111111111")), contains("Test mode"));
  });

  test("the name on the card is needed", () {
    expect(testCardProblem(card("4242424242424242", name: " ")), isNotNull);
  });
}
