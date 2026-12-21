import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";

import "../../models/business.dart";
import "../../services/auth_service.dart";
import "../../services/payment_service.dart";
import "../../theme.dart";
import "../../Widgets/common.dart";

/// Opens the checkout; null if the tourist goes back.
Future<TestCard?> openTestCheckout(
  BuildContext context, {
  required int amount,
  required String what,
}) => Navigator.push<TestCard>(
  context,
  MaterialPageRoute(
    builder: (_) => TestCheckoutScreen(amount: amount, what: what),
  ),
);

String _spaced(String digits) => [
  for (var i = 0; i < digits.length; i += 4)
    digits.substring(i, (i + 4).clamp(0, digits.length)),
].join(" ");

class TestCheckoutScreen extends StatefulWidget {
  final int amount;
  final String what;
  const TestCheckoutScreen({
    super.key,
    required this.amount,
    required this.what,
  });

  @override
  State<TestCheckoutScreen> createState() => _TestCheckoutScreenState();
}

class _TestCheckoutScreenState extends State<TestCheckoutScreen> {
  late final _name = TextEditingController(text: auth.currentUser.value?.name);
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvc = TextEditingController();
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _number, _expiry, _cvc]) {
      c.dispose();
    }
    super.dispose();
  }

  void _useTestCard(String number) => setState(() {
    if (_name.text.trim().isEmpty) _name.text = "Test User";
    _number.text = _spaced(number);
    _expiry.text = "12/${(DateTime.now().year + 3) % 100}";
    _cvc.text = "123";
    _error = null;
  });

  void _pay() {
    final parts = _expiry.text.split("/");
    final card = TestCard(
      number: _number.text,
      expMonth: int.tryParse(parts.first.trim()) ?? 0,
      expYear:
          2000 + (parts.length > 1 ? int.tryParse(parts[1].trim()) ?? 0 : 0),
      cvc: _cvc.text.trim(),
      name: _name.text,
    );
    final problem = testCardProblem(card);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    Navigator.pop(context, card);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pay in the app", style: serif(size: 22))),
      body: PageWidth(
        max: 560,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4D6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.gold),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.science_outlined, color: Color(0xFF8A5A14)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "TEST MODE – no real money is taken. Only the test cards "
                      "below work. Never type a real card here.",
                      style: TextStyle(
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(widget.what, style: const TextStyle(color: AppColors.muted)),
            Text(egp(widget.amount), style: serif(size: 32)),
            const SizedBox(height: 18),
            const Text(
              "Tap a test card:",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(key: number, value: c) in testCards.entries)
                  ActionChip(
                    key: Key("testcard-$number"),
                    avatar: Icon(
                      c.result == TestCardResult.approved
                          ? Icons.check_circle_outline
                          : Icons.cancel_outlined,
                      size: 18,
                      color: c.result == TestCardResult.approved
                          ? const Color(0xFF1E6B3A)
                          : AppColors.red,
                    ),
                    label: Text(
                      "${c.brand} ···· ${number.substring(12)} – ${switch (c.result) {
                        TestCardResult.approved => "works",
                        TestCardResult.declined => "declined",
                        TestCardResult.noFunds => "no money",
                      }}",
                    ),
                    onPressed: () => _useTestCard(number),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              key: const Key("cardName"),
              controller: _name,
              decoration: const InputDecoration(labelText: "Name on card"),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key("cardNumber"),
              controller: _number,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r"[\d ]")),
                LengthLimitingTextInputFormatter(19),
              ],
              decoration: const InputDecoration(
                labelText: "Test card number",
                hintText: "4242 4242 4242 4242",
                prefixIcon: Icon(Icons.credit_card),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _expiry,
                    keyboardType: TextInputType.datetime,
                    inputFormatters: [LengthLimitingTextInputFormatter(5)],
                    decoration: const InputDecoration(
                      labelText: "Expiry (MM/YY)",
                      hintText: "12/29",
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _cvc,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    decoration: const InputDecoration(labelText: "CVC"),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: AppColors.red)),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key("payButton"),
              onPressed: _pay,
              icon: const Icon(Icons.lock_outline),
              label: Text("Pay ${egp(widget.amount)} (test)"),
            ),
            const SizedBox(height: 8),
            const Text(
              "Only the last 4 digits are kept, to show on your booking.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
