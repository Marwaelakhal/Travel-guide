import "package:material_ui/material_ui.dart";

import "../../models/business.dart";
import "../../models/models.dart";
import "../../services/auth_service.dart";
import "../../services/business_service.dart";
import "../../theme.dart";
import "../../Utils/links.dart";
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

class _RoomSheet extends StatefulWidget {
  final Business business;
  final Room room;
  final DateTime checkIn;
  const _RoomSheet({
    required this.business,
    required this.room,
    required this.checkIn,
  });
  @override
  State<_RoomSheet> createState() => _RoomSheetState();
}

class _RoomSheetState extends State<_RoomSheet> {
  int _guests = 1;
  final _note = TextEditingController();
  final _phone = TextEditingController();
  int _nights = 1;
  late Future<int> _left = _count();

  /// 0 = pay at the hotel, 1 = 20% deposit now, 2 = all now (test payments).
  int _pay = 0;
  bool _busy = false;

  DateTime get _checkOut => widget.checkIn.add(Duration(days: _nights));
  Future<int> _count() =>
      partners.roomsLeft(widget.room.id, widget.checkIn, _checkOut);

  void _setNights(int n) => setState(() {
    _nights = n;
    _left = _count();
  });
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _confirm(int total) async {
    TestCard? card;
    if (_pay > 0) {
      card = await openTestCheckout(
        context,
        amount: _pay == 1 ? depositFor(total) : total,
        what: _pay == 1
            ? "20% deposit · ${widget.room.name} at ${widget.business.name}"
            : "${widget.room.name} at ${widget.business.name}",
      );
      if (card == null) return; // went back
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final x = await partners.bookRoom(
        auth.currentUser.value!,
        roomId: widget.room.id,
        checkIn: widget.checkIn,
        checkOut: _checkOut,
        guests: _guests,
        note: _note.text,
        phone: _phone.text,
        card: card,
        depositOnly: _pay == 1,
      );
      if (mounted) Navigator.pop(context, x);
    } on BusinessException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.room;
    final nights = _nights;
    final sub = r.stayPrice(widget.checkIn, nights);
    final weekendNights = [
      for (var i = 0; i < nights; i++) addDays(widget.checkIn, i),
    ].where(Room.isWeekendNight).length;
    final off = (sub * widget.business.discountPercent / 100).round();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: FutureBuilder<int>(
        future: _left,
        builder: (_, snap) {
          final left = snap.data;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(r.name, style: serif(size: 22)),
              Text("${shortDate(widget.checkIn)} → ${shortDate(_checkOut)}"),
              Row(
                children: [
                  Expanded(
                    child: Text("$nights night${nights == 1 ? "" : "s"}"),
                  ),
                  IconButton(
                    tooltip: "Fewer nights",
                    onPressed: nights > 1 ? () => _setNights(nights - 1) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    tooltip: "More nights",
                    onPressed: nights < 30
                        ? () => _setNights(nights + 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              if (left != null)
                Text(
                  left > 0
                      ? "$left room${left == 1 ? "" : "s"} left for these dates"
                      : "Full on these dates – change the nights or pick another day.",
                  style: TextStyle(
                    color: left > 0 ? const Color(0xFF1E6B3A) : AppColors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(child: Text("Guests")),
                  IconButton(
                    tooltip: "Fewer guests",
                    onPressed: _guests > 1
                        ? () => setState(() => _guests--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text("$_guests"),
                  IconButton(
                    tooltip: "More guests",
                    onPressed: _guests < r.maxGuests
                        ? () => setState(() => _guests++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              TextField(
                controller: _note,
                decoration: const InputDecoration(
                  labelText: "Note to the hotel (optional)",
                ),
              ),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Your phone (optional)",
                  helperText: "So the hotel can reach you about your arrival",
                ),
              ),
              const SizedBox(height: 12),
              Text(
                r.weekendPrice != null && weekendNights > 0
                    ? "$nights night${nights == 1 ? "" : "s"} ($weekendNights at the weekend price) = ${egp(sub)}"
                    : "${egp(r.pricePerNight)} × $nights night${nights == 1 ? "" : "s"} = ${egp(sub)}",
              ),
              if (off > 0)
                Text(
                  "Rihla offer −${egp(off)}",
                  style: const TextStyle(color: AppColors.red),
                ),
              Text("Total ${egp(sub - off)}", style: serif(size: 18)),
              const SizedBox(height: 8),
              const Text(
                "How do you want to pay?",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              RadioGroup<int>(
                groupValue: _pay,
                onChanged: (v) => setState(() => _pay = v ?? 0),
                child: Column(
                  children: [
                    const RadioListTile<int>(
                      key: Key("pay-at-hotel"),
                      value: 0,
                      dense: true,
                      title: Text("Pay at the hotel"),
                    ),
                    RadioListTile<int>(
                      key: const Key("pay-deposit"),
                      value: 1,
                      dense: true,
                      title: Text(
                        "Pay 20% deposit now (${egp(depositFor(sub - off))})",
                      ),
                      subtitle: Text(
                        "The rest, ${egp(sub - off - depositFor(sub - off))}, at the hotel",
                      ),
                    ),
                    RadioListTile<int>(
                      key: const Key("pay-full"),
                      value: 2,
                      dense: true,
                      title: Text("Pay all now (${egp(sub - off)})"),
                    ),
                  ],
                ),
              ),
              if (_pay > 0)
                const Text(
                  "Test payment – no real money. Refunded if the hotel declines or you cancel.",
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: AppColors.red)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy || left == null || left < 1
                    ? null
                    : () => _confirm(sub - off),
                child: Text(
                  _busy
                      ? "Please wait…"
                      : _pay == 0
                      ? "Send booking request"
                      : "Pay & send booking request",
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TableSheet extends StatefulWidget {
  final Business business;
  final List<OrderLine> lines;
  const _TableSheet({required this.business, required this.lines});
  @override
  State<_TableSheet> createState() => _TableSheetState();
}

class _TableSheetState extends State<_TableSheet> {
  late DateTime _when = DateTime.now()
      .add(const Duration(days: 1))
      .copyWith(hour: 19, minute: 0, second: 0, millisecond: 0, microsecond: 0);
  int _people = 2;
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (d != null) {
      setState(
        () => _when = _when.copyWith(year: d.year, month: d.month, day: d.day),
      );
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (t != null) {
      setState(() => _when = _when.copyWith(hour: t.hour, minute: t.minute));
    }
  }

  Future<void> _confirm() async {
    try {
      final x = await partners.reserveTable(
        auth.currentUser.value!,
        businessId: widget.business.id,
        time: _when,
        people: _people,
        items: widget.lines,
        note: _note.text,
      );
      if (mounted) Navigator.pop(context, x);
    } on BusinessException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sub = widget.lines.fold(0, (s, l) => s + l.total);
    final off = (sub * widget.business.discountPercent / 100).round();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Reserve a table", style: serif(size: 22)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(shortDate(_when)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(timeOf(_when)),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Expanded(child: Text("People")),
                IconButton(
                  tooltip: "Fewer people",
                  onPressed: _people > 1
                      ? () => setState(() => _people--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text("$_people"),
                IconButton(
                  tooltip: "More people",
                  onPressed: _people < 20
                      ? () => setState(() => _people++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: "Note (optional)",
                hintText: "Birthday, window table…",
              ),
            ),
            const SizedBox(height: 12),
            if (widget.lines.isEmpty)
              const Text("No dishes ordered ahead – you'll order at the table.")
            else ...[
              for (final l in widget.lines)
                Text("${l.qty} × ${l.name} – ${egp(l.total)}"),
              if (off > 0)
                Text(
                  "Rihla offer −${egp(off)}",
                  style: const TextStyle(color: AppColors.red),
                ),
              Text(
                "Total ${egp(sub - off)} · pay at the restaurant",
                style: serif(size: 18),
              ),
            ],
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.red)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _confirm,
              child: const Text("Send reservation"),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderSheet extends StatefulWidget {
  final Business business;
  final List<OrderLine> lines;
  final Map<String, int> dishes;
  const _OrderSheet({
    required this.business,
    required this.lines,
    required this.dishes,
  });
  @override
  State<_OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<_OrderSheet> {
  late OrderType _type = widget.business.offersPickup
      ? OrderType.pickup
      : OrderType.delivery;
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _note = TextEditingController();
  String? _error;
  bool _busy = false;

  /// Pay now in the app (test payments) or cash.
  bool _payNow = false;

  Future<void> _send(int total) async {
    TestCard? card;
    if (_payNow) {
      card = await openTestCheckout(
        context,
        amount: total,
        what: "Food order · ${widget.business.name}",
      );
      if (card == null) return; // went back
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final x = await partners.placeOrder(
        auth.currentUser.value!,
        businessId: widget.business.id,
        type: _type,
        dishes: widget.dishes,
        phone: _phone.text,
        address: _address.text,
        note: _note.text,
        card: card,
      );
      if (mounted) Navigator.pop(context, x);
    } on BusinessException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.business;
    final delivery = _type == OrderType.delivery;
    final sub = widget.lines.fold(0, (s, l) => s + l.total);
    final off = (sub * b.discountPercent / 100).round();
    final fee = delivery ? b.deliveryFee : 0;
    final short = delivery && sub - off < b.minOrder;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Your order", style: serif(size: 22)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (b.offersPickup)
                  ChoiceChip(
                    label: const Text("Pickup"),
                    selected: !delivery,
                    onSelected: (_) => setState(() => _type = OrderType.pickup),
                  ),
                if (b.offersDelivery)
                  ChoiceChip(
                    label: Text("Delivery · ${egp(b.deliveryFee)}"),
                    selected: delivery,
                    onSelected: (_) =>
                        setState(() => _type = OrderType.delivery),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key("orderPhone"),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: delivery
                    ? "Phone for the driver"
                    : "Phone (optional)",
              ),
            ),
            if (delivery)
              TextField(
                key: const Key("orderAddress"),
                controller: _address,
                decoration: const InputDecoration(
                  labelText: "Delivery address",
                  hintText: "Area, street, building, flat",
                ),
              ),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: "Note for the kitchen (optional)",
                hintText: "No onions, extra sauce…",
              ),
            ),
            const SizedBox(height: 12),
            for (final l in widget.lines)
              Text("${l.qty} × ${l.name} – ${egp(l.total)}"),
            if (off > 0)
              Text(
                "Rihla offer −${egp(off)}",
                style: const TextStyle(color: AppColors.red),
              ),
            if (fee > 0) Text("Delivery fee ${egp(fee)}"),
            Text("Total ${egp(sub - off + fee)}", style: serif(size: 18)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  key: const Key("pay-cash"),
                  label: Text(
                    delivery ? "Cash to the driver" : "Cash at pickup",
                  ),
                  selected: !_payNow,
                  onSelected: (_) => setState(() => _payNow = false),
                ),
                ChoiceChip(
                  key: const Key("pay-now"),
                  label: const Text("Pay now in the app"),
                  selected: _payNow,
                  onSelected: (_) => setState(() => _payNow = true),
                ),
              ],
            ),
            if (_payNow)
              const Text(
                "Test payment – no real money. Refunded if the restaurant declines.",
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            if (short)
              Text(
                "Delivery needs at least ${egp(b.minOrder)} of food.",
                style: const TextStyle(color: AppColors.red),
              ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.red)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy || short ? null : () => _send(sub - off + fee),
              child: Text(
                _busy
                    ? "Please wait…"
                    : _payNow
                    ? "Pay & place order"
                    : "Place order",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
