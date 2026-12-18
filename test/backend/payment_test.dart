// BACKEND 2 – Test payments (no real money).
import "package:flutter_test/flutter_test.dart";
import "package:travel_guide/services/payment_service.dart";

TestCard card(
  String number, {
  int month = 12,
  int? year,
  String cvc = "123",
  String name = "Tom",
}) => TestCard(
  number: number,
  expMonth: month,
  expYear: year ?? DateTime.now().year + 2,
  cvc: cvc,
  name: name,
);

void main() {
  final gateway = TestPaymentGateway(delay: Duration.zero);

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

  test("an expired card is refused", () {
    final c = card("4242424242424242", month: 6, year: 2030);
    expect(testCardProblem(c, now: DateTime(2030, 6, 30)), isNull);
    expect(testCardProblem(c, now: DateTime(2030, 7, 1)), contains("expired"));
  });

  test("the expiry month must be 1 to 12", () {
    expect(testCardProblem(card("4242424242424242", month: 13)), isNotNull);
  });

  test("the CVC must be 3 digits", () {
    expect(testCardProblem(card("4242424242424242", cvc: "12")), isNotNull);
    expect(testCardProblem(card("4242424242424242", cvc: "12a")), isNotNull);
  });

  test("a good card gives a test receipt", () async {
    final r = await gateway.charge(card("4242424242424242"), 500);
    expect(r.ref, startsWith("TEST-"));
    expect(r.amount, 500);
    expect(r.last4, "4242");
  });

  test("an empty payment is refused", () {
    expect(
      () => gateway.charge(card("4242424242424242"), 0),
      throwsA(isA<PaymentException>()),
    );
  });

  test("a declined card stops the payment and says why", () {
    expect(
      () => gateway.charge(card("4000000000000002"), 500),
      throwsA(predicate((e) => "$e".contains("declined"))),
    );
    expect(
      () => gateway.charge(card("4000000000009995"), 500),
      throwsA(predicate((e) => "$e".contains("Not enough money"))),
    );
  });

  test("a payment can be refunded", () async {
    final r = await gateway.charge(card("5555555555554444"), 500);
    await expectLater(gateway.refund(r.ref, r.amount), completes);
  });

  test("deposit is 20% rounded up", () {
    expect(depositFor(3240), 648);
    expect(depositFor(101), 21);
  });
}
