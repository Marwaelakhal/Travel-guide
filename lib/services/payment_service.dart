// BACKEND 2 – TEST payments (no real money). Works like a payment company's
// "test mode": only the test card numbers below are accepted, so nobody can
// type a real card by mistake. Nothing is charged and no card number is saved
// (only the last 4 digits of the test card, to show on the booking).
// Later this can be swapped for a real provider (Paymob / Stripe) behind the
// same [PaymentGateway].
import "dart:math";

/// Thrown with a message that is safe to show on screen.
class PaymentException implements Exception {
  final String message;
  const PaymentException(this.message);
  @override
  String toString() => message;
}

/// What the test card does when charged.
enum TestCardResult { approved, declined, noFunds }

/// The only cards the test checkout accepts.
const testCards = <String, ({String brand, TestCardResult result})>{
  "4242424242424242": (brand: "Visa", result: TestCardResult.approved),
  "5555555555554444": (brand: "Mastercard", result: TestCardResult.approved),
  "4000000000000002": (brand: "Visa", result: TestCardResult.declined),
  "4000000000009995": (brand: "Visa", result: TestCardResult.noFunds),
};

/// A test card typed in the checkout (never saved).
class TestCard {
  final String number;
  final int expMonth;
  final int expYear; // 4 digits
  final String cvc;
  final String name;

  TestCard({
    required String number,
    required this.expMonth,
    required this.expYear,
    required this.cvc,
    required this.name,
  }) : number = number.replaceAll(RegExp(r"\D"), "");

  String get last4 =>
      number.length >= 4 ? number.substring(number.length - 4) : number;
  String get brand => testCards[number]?.brand ?? "Card";
}

/// Why this card can't be used, or null if it's fine.
String? testCardProblem(TestCard c, {DateTime? now}) {
  final today = now ?? DateTime.now();
  if (c.name.trim().isEmpty) return "Enter the name on the card.";
  if (!testCards.containsKey(c.number)) {
    return "Test mode: use one of the test cards shown (no real cards).";
  }
  if (c.expMonth < 1 || c.expMonth > 12) return "Check the expiry month.";
  final lastDay = DateTime(c.expYear, c.expMonth + 1, 0);
  if (lastDay.isBefore(DateTime(today.year, today.month, today.day))) {
    return "This card has expired.";
  }
  if (!RegExp(r"^\d{3}$").hasMatch(c.cvc)) return "CVC is 3 digits.";
  return null;
}

/// A finished (test) payment.
class PaymentReceipt {
  final String ref;
  final int amount;
  final String last4;
  final String brand;
  const PaymentReceipt(this.ref, this.amount, this.last4, this.brand);
}

/// Any payment provider implements this.
abstract class PaymentGateway {
  Future<PaymentReceipt> charge(TestCard card, int amount);
  Future<void> refund(String ref, int amount);
}

/// Pretends to be a payment company (a short wait, then approve / decline).
class TestPaymentGateway implements PaymentGateway {
  TestPaymentGateway({this.delay = const Duration(milliseconds: 900)});
  final Duration delay;
  final _random = Random();

  String _ref() =>
      "TEST-${List.generate(8, (_) => "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"[_random.nextInt(32)]).join()}";

  @override
  Future<PaymentReceipt> charge(TestCard card, int amount) async {
    final problem = testCardProblem(card);
    if (problem != null) throw PaymentException(problem);
    if (amount <= 0) throw const PaymentException("Nothing to pay.");
    await Future<void>.delayed(delay);
    switch (testCards[card.number]!.result) {
      case TestCardResult.declined:
        throw const PaymentException(
          "Card declined (test card). Try 4242 4242 4242 4242.",
        );
      case TestCardResult.noFunds:
        throw const PaymentException(
          "Not enough money on the card (test card). Try another card.",
        );
      case TestCardResult.approved:
        return PaymentReceipt(_ref(), amount, card.last4, card.brand);
    }
  }

  @override
  Future<void> refund(String ref, int amount) =>
      Future<void>.delayed(delay ~/ 3);
}

/// The app's payments: test mode for now.
PaymentGateway payments = TestPaymentGateway();

/// Hotel deposit: 20% of the total, rounded up to a whole pound.
int depositFor(int total) => (total * 0.2).ceil();
