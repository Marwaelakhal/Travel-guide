// PARTNER – restaurant tools: the kitchen board for online orders, table
// reservations by day, the menu with a quick sold-out switch, and settings.
part of "partner_screen.dart";

String _ago(DateTime t) {
  final m = DateTime.now().difference(t).inMinutes;
  if (m < 1) return "just now";
  if (m < 60) return "$m min ago";
  return "${m ~/ 60} h ${m % 60} min ago";
}

/// Tables, pickup, delivery fee and minimum order.
Future<void> _orderSettings(BuildContext context, Business b) async {
  final tables = TextEditingController(text: "${b.tableCount}");
  final fee = TextEditingController(text: "${b.deliveryFee}");
  final min = TextEditingController(text: "${b.minOrder}");
  var pickup = b.offersPickup, delivery = b.offersDelivery;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => AlertDialog(
        title: const Text("Ordering settings"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key("setTables"),
                controller: tables,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Tables in the restaurant",
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Pickup orders"),
                value: pickup,
                onChanged: (v) => set(() => pickup = v),
              ),
              SwitchListTile(
                key: const Key("setDelivery"),
                contentPadding: EdgeInsets.zero,
                title: const Text("Delivery"),
                subtitle: const Text("Your own driver delivers"),
                value: delivery,
                onChanged: (v) => set(() => delivery = v),
              ),
              if (delivery) ...[
                TextField(
                  controller: fee,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Delivery fee (EGP)",
                  ),
                ),
                TextField(
                  controller: min,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Minimum order for delivery (EGP)",
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text("Back"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text("Save"),
          ),
        ],
      ),
    ),
  );
  if (ok != true || !context.mounted) return;
  try {
    await partners.saveBusiness(
      auth.currentUser.value!,
      b.copyWith(
        tableCount: int.tryParse(tables.text.trim()) ?? b.tableCount,
        offersPickup: pickup,
        offersDelivery: delivery,
        deliveryFee: int.tryParse(fee.text.trim()) ?? b.deliveryFee,
        minOrder: int.tryParse(min.text.trim()) ?? b.minOrder,
      ),
    );
    if (context.mounted) showSnack(context, "Settings saved");
  } on BusinessException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  }
}

// ------------------------------------------------------------------ orders
/// Kitchen board: New → Preparing → Ready → Done.
class _Orders extends StatelessWidget {
  final Business b;
  const _Orders(this.b);

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Booking>>(
    future: partners.bookingsOfBusiness(b.id),
    builder: (_, snap) {
      final all = (snap.data ?? const <Booking>[])
          .where((x) => x.isOrder)
          .toList();
      final today = dayOf(DateTime.now());
      List<Booking> by(BookingStatus s) =>
          all.where((x) => x.status == s).toList()
            ..sort((a, c) => a.createdAt.compareTo(c.createdAt));
      final done = all
          .where((x) => !x.isActive && dayOf(x.createdAt) == today)
          .toList();
      Widget lane(String title, List<Booking> list, String empty) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 6),
            child: Text("$title (${list.length})", style: serif(size: 18)),
          ),
          if (list.isEmpty)
            Text(empty, style: const TextStyle(color: AppColors.muted)),
          for (final x in list) _OrderTile(x),
        ],
      );
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      b.acceptingOrders
                          ? "Taking online orders"
                          : "Online orders paused",
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    value: b.acceptingOrders,
                    onChanged: (v) => partners.saveBusiness(
                      auth.currentUser.value!,
                      b.copyWith(acceptingOrders: v),
                    ),
                  ),
                  Text(
                    [
                      if (b.offersPickup) "Pickup",
                      if (b.offersDelivery)
                        "Delivery ${egp(b.deliveryFee)} (min ${egp(b.minOrder)})",
                      if (!b.offersPickup && !b.offersDelivery)
                        "Pickup and delivery are off",
                    ].join(" · "),
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _orderSettings(context, b),
                      icon: const Icon(Icons.tune),
                      label: const Text("Ordering settings"),
                    ),
                  ),
                ],
              ),
            ),
          ),
          lane("New", by(BookingStatus.pending), "No new orders."),
          lane("Preparing", by(BookingStatus.confirmed), "Nothing cooking."),
          lane("Ready", by(BookingStatus.ready), "Nothing waiting."),
          lane("Done today", done, "Nothing finished yet today."),
        ],
      );
    },
  );
}

class _OrderTile extends StatelessWidget {
  final Booking x;
  const _OrderTile(this.x);

  @override
  Widget build(BuildContext context) {
    final late =
        x.status == BookingStatus.confirmed &&
        x.readyBy != null &&
        DateTime.now().isAfter(x.readyBy!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            late
                ? "Ordered ${_ago(x.createdAt)} · LATE – promised ${timeOf(x.readyBy!)}"
                : "Ordered ${_ago(x.createdAt)}",
            style: TextStyle(
              color: late ? AppColors.red : AppColors.muted,
              fontSize: 12,
              fontWeight: late ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
          BookingCard(
            x,
            showGuest: true,
            showCommission: true,
            actions: bookingActions(context, x),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ tables
class _Tables extends StatefulWidget {
  final Business b;
  const _Tables(this.b);
  @override
  State<_Tables> createState() => _TablesState();
}

class _TablesState extends State<_Tables> {
  DateTime _day = dayOf(DateTime.now());

  Future<void> _pick() async {
    final today = dayOf(DateTime.now());
    final d = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: addDays(today, -60),
      lastDate: addDays(today, 180),
      helpText: "Show reservations on",
    );
    if (d != null) setState(() => _day = dayOf(d));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Booking>>(
    future: partners.bookingsOfBusiness(widget.b.id),
    builder: (_, snap) {
      final list =
          (snap.data ?? const <Booking>[])
              .where((x) => !x.isOrder && dayOf(x.start) == _day)
              .toList()
            ..sort((a, c) => a.start.compareTo(c.start));
      final live = list.where((x) => x.isActive).toList();
      // Busiest hour: most active tables starting in the same hour.
      final perHour = <int, int>{};
      for (final x in live) {
        perHour[x.start.hour] = (perHour[x.start.hour] ?? 0) + 1;
      }
      final busiest = perHour.entries.fold<MapEntry<int, int>?>(
        null,
        (m, e) => m == null || e.value > m.value ? e : m,
      );
      final today = dayOf(DateTime.now());
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: "Day before",
                onPressed: () => setState(() => _day = addDays(_day, -1)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: InkWell(
                  onTap: _pick,
                  child: Text(
                    _day == today
                        ? "Today · ${shortDate(_day)}"
                        : shortDate(_day),
                    textAlign: TextAlign.center,
                    style: serif(size: 18),
                  ),
                ),
              ),
              IconButton(
                tooltip: "Next day",
                onPressed: () => setState(() => _day = addDays(_day, 1)),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Text(
            "${live.length} reservation${live.length == 1 ? "" : "s"} · "
            "${live.fold(0, (s, x) => s + x.guests)} guests · ${widget.b.tableCount} tables"
            "${busiest == null ? "" : " · busiest ${busiest.key}:00 (${busiest.value} tables)"}",
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          Align(
            child: TextButton.icon(
              onPressed: () => _orderSettings(context, widget.b),
              icon: const Icon(Icons.table_restaurant),
              label: const Text("Change number of tables"),
            ),
          ),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                "No reservations on this day.",
                textAlign: TextAlign.center,
              ),
            ),
          for (final x in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BookingCard(
                x,
                showGuest: true,
                showCommission: true,
                actions: bookingActions(context, x),
              ),
            ),
        ],
      );
    },
  );
}

// ------------------------------------------------------------------ menu
class _Menu extends StatelessWidget {
  final Business b;
  const _Menu(this.b);

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MenuItemFormScreen(businessId: b.id)),
      ),
      backgroundColor: AppColors.ink,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text("Add dish"),
    ),
    body: FutureBuilder<List<MenuItem>>(
      future: partners.menu(b.id),
      builder: (_, snap) {
        final items = snap.data ?? const <MenuItem>[];
        if (snap.connectionState == ConnectionState.done && items.isEmpty) {
          return const Center(child: Text("Add your first dish."));
        }
        final sections = <String>{for (final m in items) m.section};
        final soldOut = items.where((m) => !m.active).length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Text(
              "${items.length} dishes · $soldOut sold out today",
              style: const TextStyle(color: AppColors.muted),
            ),
            for (final s in sections) ...[
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 6),
                child: Text(s, style: serif(size: 18)),
              ),
              for (final m in items.where((m) => m.section == s))
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  decoration: m.active
                                      ? null
                                      : TextDecoration.lineThrough,
                                ),
                              ),
                              Text(
                                m.active
                                    ? egp(m.price)
                                    : "${egp(m.price)} · Sold out today",
                                style: TextStyle(
                                  color: m.active
                                      ? AppColors.muted
                                      : AppColors.red,
                                ),
                              ),
                              if (m.tags.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Wrap(
                                    spacing: 4,
                                    runSpacing: 4,
                                    children: [for (final t in m.tags) Pill(t)],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Tooltip(
                          message: m.active
                              ? "Mark ${m.name} sold out"
                              : "Put ${m.name} back on",
                          child: Switch(
                            key: Key("avail-${m.id}"),
                            value: m.active,
                            onChanged: (v) => partners.setDishAvailable(
                              auth.currentUser.value!,
                              m.id,
                              v,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: "Edit ${m.name}",
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  MenuItemFormScreen(businessId: b.id, item: m),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: "Delete ${m.name}",
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppColors.red,
                          ),
                          onPressed: () => partners.deleteMenuItem(
                            auth.currentUser.value!,
                            m.id,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}
