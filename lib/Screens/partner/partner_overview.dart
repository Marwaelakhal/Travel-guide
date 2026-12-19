// PARTNER – the dashboard home: big numbers, weekly revenue, today's
// front desk (hotel) or kitchen (restaurant), and recent bookings.
part of "partner_screen.dart";

/// Highlight colour for the main number on the dashboard.
const _lime = Color(0xFFDCEF7A);
const _soft = Color(0xFFF1F2F4);

String _pct(int part, int whole) =>
    whole == 0 ? "0%" : "${(part * 100 / whole).round()}%";

const _weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
const _months = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
];

/// The day a booking's money belongs to (stay start, table time, order time).
DateTime _moneyDay(Booking x) => dayOf(x.start);

class _Overview extends StatelessWidget {
  final Business b;
  const _Overview(this.b);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: Future.wait([
      partners.earningsOf(b.id),
      partners.bookingsOfBusiness(b.id),
      partners.reviews(b.id),
      partners.rooms(b.id),
      partners.blocks(b.id),
    ]),
    builder: (_, snap) {
      if (!snap.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final e = snap.data![0] as Earnings;
      final list = snap.data![1] as List<Booking>;
      final (avg, count) = ratingOf(snap.data![2] as List<Review>);
      final rooms = snap.data![3] as List<Room>;
      final closed = snap.data![4] as List<RoomBlock>;
      final now = DateTime.now();
      final today = dayOf(now);

      // ---- money
      final counted = list.where((x) => x.counts).toList();
      int monthSum(int year, int month) => counted
          .where((x) => x.start.year == year && x.start.month == month)
          .fold(0, (s, x) => s + x.total);
      final thisMonth = monthSum(now.year, now.month);
      final prev = DateTime(now.year, now.month - 1);
      final lastMonth = monthSum(prev.year, prev.month);
      final change = lastMonth == 0
          ? "First month on Rihla"
          : "${thisMonth >= lastMonth ? "+" : "−"}${((thisMonth - lastMonth).abs() * 100 / lastMonth).round()}% vs ${_months[prev.month - 1]}";
      final week = [
        for (var i = 6; i >= 0; i--)
          (
            day: addDays(today, -i),
            value: counted
                .where((x) => _moneyDay(x) == addDays(today, -i))
                .fold(0, (s, x) => s + x.total),
          ),
      ];

      final pending = list
          .where((x) => x.status == BookingStatus.pending)
          .toList();
      final pendingValue = pending.fold(0, (s, x) => s + x.total);

      // ---- the four big numbers
      final List<Widget> kpis;
      Widget side;
      if (b.isHotel) {
        final units = rooms
            .where((r) => r.active)
            .fold(0, (s, r) => s + r.count);
        final taken = list
            .where(
              (x) =>
                  (x.status == BookingStatus.confirmed ||
                      x.status == BookingStatus.checkedIn) &&
                  x.staysOn(today),
            )
            .length;
        final closedTonight = closed.where((k) => k.covers(today)).length;
        final arrivals = list
            .where(
              (x) =>
                  x.status == BookingStatus.confirmed &&
                  x.end != null &&
                  !x.start.isAfter(today) &&
                  x.end!.isAfter(today),
            )
            .toList();
        final inHouse = list
            .where((x) => x.status == BookingStatus.checkedIn)
            .toList();
        final leaving = inHouse
            .where((x) => !x.end!.isAfter(addDays(today, 1)))
            .length;
        kpis = [
          _Kpi(
            "Occupancy tonight",
            _pct(taken, units),
            "$taken of $units rooms"
                "${closedTonight > 0 ? " · $closedTonight closed" : ""}",
            style: _KpiStyle.highlight,
          ),
          _Kpi(
            "Check-ins today",
            "${arrivals.length}",
            "$leaving check-out${leaving == 1 ? "" : "s"} by tomorrow",
          ),
          _Kpi("Revenue (${_months[now.month - 1]})", egp(thisMonth), change),
          _Kpi(
            "New requests",
            "${pending.length}",
            pending.isEmpty ? "All answered" : "${egp(pendingValue)} waiting",
            style: _KpiStyle.dark,
          ),
        ];
        side = _Panel(
          title: "Today at the front desk",
          trailing: shortDate(today),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DeskGroup(
                title: "Arriving",
                empty: "Nobody else arrives today.",
                list: arrivals,
                note: (x) => x.start.isBefore(today)
                    ? "Was due ${shortDate(x.start)}"
                    : "Arrives today",
              ),
              _DeskGroup(
                title: "In the hotel",
                empty: "No guests inside right now.",
                list: inHouse,
                note: (x) => x.end!.isAfter(today)
                    ? "Leaves ${shortDate(x.end!)}"
                    : "Leaves today",
              ),
            ],
          ),
        );
      } else {
        final ordersToday = list
            .where((x) => x.isOrder && dayOf(x.createdAt) == today)
            .toList();
        final cooking = list
            .where((x) => x.isOrder && x.status == BookingStatus.confirmed)
            .length;
        final ready = list
            .where((x) => x.isOrder && x.status == BookingStatus.ready)
            .length;
        final tables =
            list
                .where(
                  (x) =>
                      !x.isOrder &&
                      dayOf(x.start) == today &&
                      (x.status == BookingStatus.pending ||
                          x.status == BookingStatus.confirmed ||
                          x.status == BookingStatus.completed),
                )
                .toList()
              ..sort((a, c) => a.start.compareTo(c.start));
        kpis = [
          _Kpi(
            "Orders today",
            "${ordersToday.length}",
            "$cooking cooking · $ready ready",
            style: _KpiStyle.highlight,
          ),
          _Kpi(
            "Tables today",
            "${tables.length}",
            "${tables.fold(0, (s, x) => s + x.guests)} guests · ${b.tableCount} tables",
          ),
          _Kpi("Revenue (${_months[now.month - 1]})", egp(thisMonth), change),
          _Kpi(
            "New requests",
            "${pending.length}",
            pending.isEmpty ? "All answered" : "${egp(pendingValue)} waiting",
            style: _KpiStyle.dark,
          ),
        ];
        // Best sellers from accepted orders and pre-orders.
        final qty = <String, int>{};
        for (final x in counted) {
          for (final l in x.items) {
            qty[l.name] = (qty[l.name] ?? 0) + l.qty;
          }
        }
        final best = qty.entries.toList()
          ..sort((a, c) => c.value.compareTo(a.value));
        side = _Panel(
          title: "Kitchen right now",
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                key: const Key("acceptingOrders"),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  b.acceptingOrders
                      ? "Taking online orders"
                      : "Online orders paused",
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text("Pause when the kitchen is too busy"),
                value: b.acceptingOrders,
                onChanged: (v) => partners.saveBusiness(
                  auth.currentUser.value!,
                  b.copyWith(acceptingOrders: v),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Tables today",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              if (tables.isEmpty)
                const Text(
                  "No reservations today.",
                  style: TextStyle(color: AppColors.muted),
                ),
              for (final x in tables.take(4))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    "${timeOf(x.start)} · ${x.userName} · ${x.guests} people · ${x.statusText}",
                  ),
                ),
              const SizedBox(height: 10),
              const Text(
                "Best sellers",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              if (best.isEmpty)
                const Text(
                  "No sales yet.",
                  style: TextStyle(color: AppColors.muted),
                ),
              for (final (i, d) in best.take(3).indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text("${i + 1}. ${d.key} · ${d.value} sold"),
                ),
            ],
          ),
        );
      }

      final recent = [...list]
        ..sort((a, c) => c.createdAt.compareTo(a.createdAt));

      return LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 860;
          final chart = _Panel(
            title: "Weekly revenue",
            trailing: "Last 7 days",
            child: _WeeklyBars(week),
          );
          return ListView(
            padding: EdgeInsets.all(wide ? 28 : 16),
            children: [
              if (b.status != BusinessStatus.approved) ...[
                _StatusBanner(b),
                const SizedBox(height: 16),
              ],
              _KpiGrid(kpis, columns: wide ? 4 : 2),
              const SizedBox(height: 16),
              if (wide)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 3, child: chart),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: side),
                    ],
                  ),
                )
              else ...[
                side,
                const SizedBox(height: 16),
                chart,
              ],
              const SizedBox(height: 16),
              _Panel(
                title: "Recent bookings",
                trailing:
                    "${count == 0 ? "No reviews yet" : "★ ${avg.toStringAsFixed(1)} ($count reviews)"} · you receive ${egp(e.partnerNet)}",
                child: _RecentTable(recent.take(6).toList(), wide: wide),
              ),
              const SizedBox(height: 16),
              _Panel(
                title: "Your deal with Rihla",
                child: Text(
                  b.deal == DealType.commission
                      ? "Rihla takes ${b.dealLabel}. The rest is yours; guests pay you directly. "
                            "Commission so far: ${egp(e.commission)}."
                      : "Fixed listing fee: ${b.dealLabel}. No commission on bookings.",
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

class _StatusBanner extends StatelessWidget {
  final Business b;
  const _StatusBanner(this.b);
  @override
  Widget build(BuildContext context) {
    final (color, text) = switch (b.status) {
      BusinessStatus.pending => (
        const Color(0xFFFFF1D6),
        "Waiting for approval by the Rihla team. You can already add your ${b.isHotel ? "rooms" : "menu"} – tourists will see you once you're approved.",
      ),
      BusinessStatus.suspended => (
        AppColors.redSoft,
        "Your listing is paused by the Rihla team, so tourists can't see it. Contact Rihla to reopen it.",
      ),
      BusinessStatus.approved => (
        const Color(0xFFDDF3E4),
        "Live on Rihla – tourists can find and book you.",
      ),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(height: 1.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

enum _KpiStyle { plain, highlight, dark }

class _Kpi extends StatelessWidget {
  final String label, value, sub;
  final _KpiStyle style;
  const _Kpi(this.label, this.value, this.sub, {this.style = _KpiStyle.plain});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, subColor) = switch (style) {
      _KpiStyle.highlight => (_lime, AppColors.ink, AppColors.ink),
      _KpiStyle.dark => (AppColors.ink, Colors.white, _lime),
      _KpiStyle.plain => (_soft, AppColors.ink, AppColors.muted),
    };
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 13),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: fg,
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            sub,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: subColor, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  final List<Widget> items;
  final int columns;
  const _KpiGrid(this.items, {required this.columns});
  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: columns,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: columns == 4 ? 1.55 : 1.15,
    children: items,
  );
}

/// A soft rounded box with a title, like the cards on the dashboard.
class _Panel extends StatelessWidget {
  final String title;
  final String? trailing;
  final Widget child;
  const _Panel({required this.title, this.trailing, required this.child});
  @override
  Widget build(BuildContext context) => Material(
    color: _soft,
    borderRadius: BorderRadius.circular(22),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(title, style: serif(size: 20)),
              if (trailing != null)
                Text(
                  trailing!,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

/// One bar per day; today is dark, the rest light. Hover or long-press a
/// bar to see the exact amount.
class _WeeklyBars extends StatelessWidget {
  final List<({DateTime day, int value})> week;
  const _WeeklyBars(this.week);

  @override
  Widget build(BuildContext context) {
    final max = week.fold(0, (m, d) => d.value > m ? d.value : m);
    final total = week.fold(0, (s, d) => s + d.value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${egp(total)} this week",
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, d) in week.indexed)
                Expanded(
                  child: Tooltip(
                    message:
                        "${_weekdays[d.day.weekday - 1]} ${shortDate(d.day)}: ${egp(d.value)}",
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: max == 0 ? 4 : 4 + 136 * d.value / max,
                            decoration: BoxDecoration(
                              color: i == week.length - 1
                                  ? AppColors.ink
                                  : const Color(0xFFD9DCE1),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            i == week.length - 1
                                ? "Today"
                                : _weekdays[d.day.weekday - 1],
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecentTable extends StatelessWidget {
  final List<Booking> list;
  final bool wide;
  const _RecentTable(this.list, {required this.wide});

  String _date(Booking x) => x.isOrder
      ? "${shortDate(x.createdAt)}, ${timeOf(x.createdAt)}"
      : x.kind == BusinessKind.restaurant
      ? "${shortDate(x.start)}, ${timeOf(x.start)}"
      : shortDate(x.start);

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return const Text(
        "No bookings yet.",
        style: TextStyle(color: AppColors.muted),
      );
    }
    const head = TextStyle(color: AppColors.muted, fontSize: 13);
    if (!wide) {
      return Column(
        children: [
          for (final x in list)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          x.userName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          "${x.isOrder ? x.type.label : x.roomName ?? "Table"} · ${_date(x)} · ${egp(x.total)}",
                          style: head,
                        ),
                        if (x.total > 0) PayLine(x),
                      ],
                    ),
                  ),
                  BookingStatusPill(x.status, text: x.statusText),
                ],
              ),
            ),
        ],
      );
    }
    TableRow row(List<Widget> cells) => TableRow(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE3E5E8))),
      ),
      children: [
        for (final c in cells)
          Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: c),
      ],
    );
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3),
        1: FlexColumnWidth(3),
        2: FlexColumnWidth(3),
        3: FlexColumnWidth(2),
        4: FlexColumnWidth(2),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        row(const [
          Text("Guest", style: head),
          Text("Booking", style: head),
          Text("Date", style: head),
          Text("Amount", style: head),
          Text("Status", style: head),
        ]),
        for (final x in list)
          row([
            Text(
              x.userName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              x.isOrder
                  ? "${x.type.label} order"
                  : x.roomName == null
                  ? "Table for ${x.guests}"
                  : "${x.roomName}${x.roomNumber == null ? "" : " · ${x.roomNumber}"}",
            ),
            Text(_date(x)),
            Text(x.total == 0 ? "–" : egp(x.total)),
            Align(
              alignment: Alignment.centerLeft,
              child: BookingStatusPill(x.status, text: x.statusText),
            ),
          ]),
      ],
    );
  }
}
