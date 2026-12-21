import "package:material_ui/material_ui.dart";

import "../../models/business.dart";
import "../../models/models.dart";
import "../../services/auth_service.dart";
import "../../services/business_service.dart";
import "../../theme.dart";
import "../../utils/links.dart";
import "../../Widgets/business_widgets.dart";
import "../../Widgets/common.dart";
import "../partner/partner_screen.dart" show ReviewTile;
import "../../services/payment_service.dart";
import "my_bookings_screen.dart";
import "test_checkout.dart";

class BusinessDetailsScreen extends StatefulWidget {
  final Business business;
  const BusinessDetailsScreen({super.key, required this.business});
  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> {
  /// Restaurant pre-order: dish id -> quantity.
  final Map<String, int> _cart = {};

  Business get b => widget.business;
  AppUser? get _me => auth.currentUser.value;
  bool get _canBook =>
      _me != null && !_me!.isGuest && !_me!.isPartner && b.isVisible;

  bool _checkCanBook() {
    if (_canBook) return true;
    final msg = !b.isVisible
        ? "This listing is not live yet."
        : _me?.isPartner == true
        ? "Partner accounts can't book. Use a tourist account."
        : "Create a free account to book – it takes one minute.";
    showSnack(context, msg);
    return false;
  }

  Future<void> _booked(Booking x) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          color: Color(0xFF1E6B3A),
          size: 48,
        ),
        title: Text(x.isOrder ? "Order sent!" : "Request sent!"),
        content: Text(
          "${x.isOrder ? "${b.name} will accept your order and tell you when it's ready." : "${b.name} will confirm your booking soon."}\n\n"
          "${x.paymentText(egp)}"
          "${x.payRef == null ? "" : "\nPayment: ${x.cardBrand} ···· ${x.cardLast4} · ${x.payRef} (test)"}"
          "${x.amountPaid > 0 ? "\nIf it's declined or cancelled, you get it back." : ""}\n\n"
          "${x.isOrder ? "Order" : "Booking"} number: ${x.id}",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text("OK"),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(d);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
              );
            },
            style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
            child: const Text("My bookings"),
          ),
        ],
      ),
    );
  }
