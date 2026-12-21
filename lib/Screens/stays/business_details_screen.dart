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

Future<void> _bookRoom(Room r) async {
    if (!_checkCanBook()) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkIn = await showDatePicker(
      context: context,
      initialDate: today.add(const Duration(days: 1)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: "Check-in day",
    );
    if (checkIn == null || !mounted) return;
    final x = await showModalBottomSheet<Booking>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _RoomSheet(business: b, room: r, checkIn: checkIn),
    );
    if (x != null) await _booked(x);
  }

  // ------------------------------------------------------------ restaurant
  Future<void> _reserve(List<MenuItem> menu) async {
    if (!_checkCanBook()) return;
    final lines = [
      for (final m in menu)
        if ((_cart[m.id] ?? 0) > 0) OrderLine(m.name, m.price, _cart[m.id]!),
    ];
    final x = await showModalBottomSheet<Booking>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _TableSheet(business: b, lines: lines),
    );
    if (x != null) {
      setState(_cart.clear);
      await _booked(x);
    }
  }

  Future<void> _order(List<MenuItem> menu) async {
    if (!_checkCanBook()) return;
    final lines = [
      for (final m in menu)
        if ((_cart[m.id] ?? 0) > 0) OrderLine(m.name, m.price, _cart[m.id]!),
    ];
    final x = await showModalBottomSheet<Booking>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) =>
          _OrderSheet(business: b, lines: lines, dishes: Map.of(_cart)),
    );
    if (x != null) {
      setState(_cart.clear);
      await _booked(x);
    }
  }

  Future<void> _writeReview() async {
    var stars = 5;
    final text = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text("Review ${b.name}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      tooltip: "$i stars",
                      onPressed: () => set(() => stars = i),
                      icon: Icon(
                        i <= stars ? Icons.star : Icons.star_border,
                        color: AppColors.gold,
                      ),
                    ),
                ],
              ),
              TextField(
                controller: text,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: "What did you like?",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text("Cancel"),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(d, true),
              style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
              child: const Text("Post"),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      try {
        await partners.addReview(_me!, b.id, stars, text.text);
        if (mounted) showSnack(context, "Thanks for your review!");
      } on BusinessException catch (e) {
        if (mounted) showSnack(context, e.message);
      }
    }
    text.dispose();
  }

  Future<(List<Room>, List<MenuItem>, List<Review>, bool)> _load() async => (
    await partners.rooms(b.id, onlyActive: true),
    await partners.menu(b.id),
    await partners.reviews(b.id),
    _me == null ? false : await partners.canReview(_me!.id, b.id),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageWidth(
      max: 960,
      child: ValueListenableBuilder<int>(
        valueListenable: partners.changes,
        builder: (_, _, _) => FutureBuilder(
          future: _load(),
          builder: (_, snap) {
            final (rooms, menu, reviews, canReview) =
                snap.data ??
                (const <Room>[], const <MenuItem>[], const <Review>[], false);
            final (avg, count) = ratingOf(reviews);
            final cartTotal = [
              for (final m in menu) m.price * (_cart[m.id] ?? 0),
            ].fold(0, (a, c) => a + c);
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 240,
                  foregroundColor: Colors.white,
                  backgroundColor: AppColors.ink,
                  leading: Padding(
                    padding: const EdgeInsets.all(8),
                    child: CircleAvatar(
                      backgroundColor: Colors.black38,
                      child: IconButton(
                        tooltip: "Back",
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        BusinessPhoto(b, radius: 0),
                        if (b.imageCredit != null)
                          Positioned(
                            right: 8,
                            bottom: 6,
                            child: Text(
                              b.imageCredit!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 9,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                  sliver: SliverList.list(
                    children: [
                      Text(b.name, style: serif(size: 26)),
                      Text(
                        "${b.city.label} · ${b.area}",
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (count > 0) ...[
                            Stars(avg),
                            Text("${avg.toStringAsFixed(1)} ($count reviews)"),
                          ],
                          if (b.discountPercent > 0)
                            Pill(
                              "${b.discountPercent}% off with Rihla",
                              color: AppColors.redSoft,
                              textColor: AppColors.red,
                            ),
                          if (!b.isVisible)
                            const Pill(
                              "Not live yet",
                              color: Color(0xFFFFF1D6),
                              textColor: Color(0xFF8A5A00),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(b.about, style: const TextStyle(height: 1.5)),
                      if (b.tags.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [for (final t in b.tags) Pill(t)],
                        ),
                      ],
                      if (b.openingHours != null) ...[
                        const SizedBox(height: 10),
                        Text("🕘 ${b.openingHours}"),
                      ],
                      if (b.policies != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          "ℹ️ ${b.policies}",
                          style: const TextStyle(
                            color: AppColors.muted,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => callNumber(context, b.phone),
                              icon: const Icon(Icons.call),
                              label: const Text("Call"),
                            ),
                          ),
                          if (b.mapUrl != null) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => openLink(context, b.mapUrl!),
                                icon: const Icon(Icons.map_outlined),
                                label: const Text("Map"),
                              ),
                            ),
                          ],
                        ],
                      ),
                      // ---------------- hotel rooms
                      if (b.isHotel) ...[
                        const SizedBox(height: 20),
                        Text("Rooms", style: serif(size: 22)),
                        if (rooms.isEmpty)
                          const Text("No rooms open for booking right now."),
                        for (final r in rooms)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (r.about.isNotEmpty) Text(r.about),
                                  Text(
                                    "Up to ${r.maxGuests} guests${r.amenities.isEmpty ? "" : " · ${r.amenities.join(", ")}"}",
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "${egp(r.pricePerNight)} / night",
                                              style: serif(size: 18),
                                            ),
                                            if (r.weekendPrice != null)
                                              Text(
                                                "Thu & Fri nights ${egp(r.weekendPrice!)}",
                                                style: const TextStyle(
                                                  color: AppColors.muted,
                                                  fontSize: 12,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      FilledButton(
                                        onPressed: () => _bookRoom(r),
                                        style: FilledButton.styleFrom(
                                          minimumSize: const Size(96, 44),
                                        ),
                                        child: const Text("Book"),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                      // ---------------- restaurant menu
                      if (!b.isHotel) ...[
                        const SizedBox(height: 20),
                        Text("Menu", style: serif(size: 22)),
                        const Text(
                          "Add dishes to order ahead (optional), then reserve your table.",
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        for (final m in menu)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              m.tags.isEmpty
                                  ? m.name
                                  : "${m.name}  ·  ${m.tags.join(" · ")}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              m.active
                                  ? "${m.about}\n${egp(m.price)}"
                                  : "${m.about}\nSold out today",
                              style: m.active
                                  ? null
                                  : const TextStyle(color: AppColors.red),
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: "Remove one ${m.name}",
                                  onPressed: (_cart[m.id] ?? 0) == 0
                                      ? null
                                      : () => setState(
                                          () => _cart[m.id] = _cart[m.id]! - 1,
                                        ),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text("${_cart[m.id] ?? 0}"),
                                IconButton(
                                  tooltip: "Add one ${m.name}",
                                  onPressed: !m.active
                                      ? null
                                      : () => setState(
                                          () => _cart[m.id] =
                                              (_cart[m.id] ?? 0) + 1,
                                        ),
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 8),
                        if (cartTotal > 0 && b.takesOrders) ...[
                          FilledButton.icon(
                            onPressed: () => _order(menu),
                            icon: const Icon(Icons.shopping_bag_outlined),
                            label: Text(
                              "Order ${b.offersDelivery ? "pickup or delivery" : "for pickup"} · ${egp(cartTotal)}",
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (!b.takesOrders)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Text(
                              "Not taking online orders right now – you can still reserve a table.",
                              style: TextStyle(color: AppColors.muted),
                            ),
                          ),
                        OutlinedButton.icon(
                          onPressed: () => _reserve(menu),
                          icon: const Icon(Icons.table_restaurant),
                          label: Text(
                            cartTotal > 0
                                ? "Reserve table · order ${egp(cartTotal)}"
                                : "Reserve a table",
                          ),
                        ),
                      ],
                      // ---------------- reviews
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: Text("Reviews", style: serif(size: 22)),
                          ),
                          if (canReview)
                            TextButton.icon(
                              onPressed: _writeReview,
                              icon: const Icon(Icons.rate_review_outlined),
                              label: const Text("Write a review"),
                            ),
                        ],
                      ),
                      if (reviews.isEmpty) const Text("No reviews yet."),
                      for (final r in reviews) ReviewTile(r),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}