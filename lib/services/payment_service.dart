// BACKEND 2 – TEST payments (no real money). Works like a payment company's
// "test mode": only the test card numbers below are accepted, so nobody can
// type a real card by mistake. Nothing is charged and no card number is saved
// (only the last 4 digits of the test card, to show on the booking).
// Later this can be swapped for a real provider (Paymob / Stripe) behind the
// same [PaymentGateway].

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
