// PARTNER – workspace for hotel and restaurant owners. Hotels: overview,
// bookings, live room board. Restaurants: overview, kitchen orders, tables,
// menu. Both: reviews and their business listing.
import "package:material_ui/material_ui.dart";

import "../../models/business.dart";
import "../../services/auth_service.dart";
import "../../services/business_service.dart";
import "../../theme.dart";
import "../../widgets/business_widgets.dart";
import "../../widgets/common.dart";
import "../stays/business_details_screen.dart";
import "partner_forms.dart";
import "../notices_screen.dart";

part "partner_overview.dart";
part "partner_restaurant.dart";

class PartnerScreen extends StatelessWidget {
  const PartnerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final me = auth.currentUser.value!;
    final kind = me.role == UserRole.hotelOwner
        ? BusinessKind.hotel
        : BusinessKind.restaurant;
    return ValueListenableBuilder<int>(
      valueListenable: partners.changes,
      builder: (_, _, _) => FutureBuilder<Business?>(
        future: partners.businessOf(me.id),
        builder: (context, snap) {
          // Keep showing the dashboard (and the open tab) while it refreshes.
          if (!snap.hasData && snap.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final b = snap.data;
          if (b == null) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  kind == BusinessKind.hotel
                      ? "Add your hotel"
                      : "Add your restaurant",
                  style: serif(size: 22),
                ),
                actions: const [NoticeBell(), _LogoutButton()],
              ),
              body: Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.mintLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      "Welcome, ${me.firstName}! Fill in your details. The Rihla team checks "
                      "every new partner, agrees the deal with you, and then your "
                      "${kind == BusinessKind.hotel ? "hotel" : "restaurant"} appears to tourists.",
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                  Expanded(
                    child: BusinessFormScreen(kind: kind, embedded: true),
                  ),
                ],
              ),
            );
          }
          return _Shell(b, key: ValueKey(b.kind));
        },
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();
  @override
  Widget build(BuildContext context) => const IconButton(
    tooltip: "Log out",
    onPressed: _signOut,
    icon: Icon(Icons.logout),
  );
}

void _signOut() => auth.signOut();

typedef _Section = ({IconData icon, String label, String about, Widget page});

/// The partner's workspace: a dark side menu on wide screens (tablet, web)
/// and tabs on phones. Both show the same pages.
class _Shell extends StatefulWidget {
  final Business b;
  const _Shell(this.b, {super.key});
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: _sections.length,
    vsync: this,
  )..addListener(() => setState(() {}));

  Business get b => widget.b;

  List<_Section> get _sections => b.isHotel
      ? [
          (
            icon: Icons.dashboard_outlined,
            label: "Overview",
            about: "Today's overview of bookings, guests and money",
            page: _Overview(b),
          ),
          (
            icon: Icons.event_note_outlined,
            label: "Bookings",
            about: "Answer requests, check guests in and out",
            page: _Bookings(b),
          ),
          (
            icon: Icons.bed_outlined,
            label: "Rooms",
            about: "Every room and who is in it",
            page: _Rooms(b),
          ),
          (
            icon: Icons.star_outline,
            label: "Reviews",
            about: "What guests say – and your replies",
            page: _Reviews(b),
          ),
          (
            icon: Icons.storefront_outlined,
            label: "Business",
            about: "Your listing as tourists see it",
            page: BusinessFormScreen(kind: b.kind, business: b, embedded: true),
          ),
        ]
      : [
          (
            icon: Icons.dashboard_outlined,
            label: "Overview",
            about: "Today's overview of orders, tables and money",
            page: _Overview(b),
          ),
          (
            icon: Icons.soup_kitchen_outlined,
            label: "Orders",
            about: "Pickup and delivery orders, from new to done",
            page: _Orders(b),
          ),
          (
            icon: Icons.table_restaurant_outlined,
            label: "Tables",
            about: "Reservations by day",
            page: _Tables(b),
          ),
          (
            icon: Icons.restaurant_menu,
            label: "Menu",
            about: "Dishes, prices and what's sold out today",
            page: _Menu(b),
          ),
          (
            icon: Icons.star_outline,
            label: "Reviews",
            about: "What guests say – and your replies",
            page: _Reviews(b),
          ),
          (
            icon: Icons.storefront_outlined,
            label: "Business",
            about: "Your listing as tourists see it",
            page: BusinessFormScreen(kind: b.kind, business: b, embedded: true),
          ),
        ];

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _asTourist() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => BusinessDetailsScreen(business: b)),
  );

  @override
  Widget build(BuildContext context) {
    final sections = _sections;
    final pages = TabBarView(
      controller: _tabs,
      children: [for (final s in sections) s.page],
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 900) {
          return Scaffold(
            appBar: AppBar(
              title: Text(b.name, style: serif(size: 20)),
              actions: [
                IconButton(
                  tooltip: "See it as a tourist",
                  icon: const Icon(Icons.visibility_outlined),
                  onPressed: _asTourist,
                ),
                const NoticeBell(),
                const _LogoutButton(),
              ],
              bottom: TabBar(
                controller: _tabs,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: AppColors.ink,
                indicatorColor: AppColors.ink,
                tabs: [
                  for (final s in sections)
                    Tab(icon: Icon(s.icon), text: s.label),
                ],
              ),
            ),
            body: pages,
          );
        }
        final current = sections[_tabs.index];
        return Scaffold(
          backgroundColor: Colors.white,
          body: Row(
            children: [
              _SideNav(
                b: b,
                sections: sections,
                index: _tabs.index,
                onPick: (i) => _tabs.animateTo(i),
                onTourist: _asTourist,
              ),
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  current.label == "Overview"
                                      ? "Dashboard"
                                      : current.label,
                                  style: serif(size: 36),
                                ),
                                Text(
                                  current.about,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const NoticeBell(),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _soft,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  b.isHotel ? Icons.hotel : Icons.restaurant,
                                  size: 18,
                                  color: AppColors.ink,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  b.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(child: pages),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SideNav extends StatelessWidget {
  final Business b;
  final List<_Section> sections;
  final int index;
  final ValueChanged<int> onPick;
  final VoidCallback onTourist;
  const _SideNav({
    required this.b,
    required this.sections,
    required this.index,
    required this.onPick,
    required this.onTourist,
  });

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, bool on, VoidCallback tap) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Material(
            color: on ? _lime : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: tap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(icon, color: on ? AppColors.ink : Colors.white),
                    const SizedBox(width: 14),
                    Text(
                      label,
                      style: TextStyle(
                        color: on ? AppColors.ink : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return Container(
      width: 250,
      color: AppColors.ink,
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: RihlaLogo(size: 56),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text.rich(
              TextSpan(
                style: serif(size: 30).copyWith(color: Colors.white),
                children: const [
                  TextSpan(text: "Rihla"),
                  TextSpan(
                    text: " partner",
                    style: TextStyle(color: _lime, fontSize: 18),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 24),
            child: Text(
              b.isHotel ? "Hotel management" : "Restaurant management",
              style: const TextStyle(color: Colors.white70, letterSpacing: 1),
            ),
          ),
          for (final (i, s) in sections.indexed)
            item(s.icon, s.label, i == index, () => onPick(i)),
          const Spacer(),
          item(
            Icons.visibility_outlined,
            "See it as a tourist",
            false,
            onTourist,
          ),
          item(Icons.logout, "Log out", false, auth.signOut),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ actions
/// Changes a booking's status and says what happened in plain words.
Future<void> _setStatus(
  BuildContext context,
  Booking x,
  BookingStatus s,
) async {
  try {
    final u = await partners.setBookingStatus(auth.currentUser.value!, x.id, s);
    if (!context.mounted) return;
    final hotel = x.kind == BusinessKind.hotel;
    final delivery = x.type == OrderType.delivery;
    showSnack(context, switch (s) {
      BookingStatus.confirmed => "Booking confirmed",
      BookingStatus.checkedIn =>
        "${x.userName} checked in · Room ${u.roomNumber}",
      BookingStatus.ready =>
        delivery ? "Order on the way" : "Order ready for pickup",
      BookingStatus.completed =>
        hotel
            ? "${x.userName} checked out"
            : x.isOrder
            ? (delivery ? "Order delivered" : "Order picked up")
            : "Visit completed",
      BookingStatus.noShow => "Marked as no-show",
      BookingStatus.declined => "Booking declined",
      BookingStatus.cancelled => "Booking cancelled",
      BookingStatus.pending => "Booking updated",
    });
  } on BusinessException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  }
}

/// The kitchen accepts a food order and says when it will be ready.
Future<void> _acceptOrder(BuildContext context, Booking x) async {
  final minutes = await showDialog<int>(
    context: context,
    builder: (c) => SimpleDialog(
      title: Text("Ready in how long?\n${x.userName} · ${x.type.label}"),
      children: [
        for (final m in const [10, 15, 20, 30, 45, 60])
          SimpleDialogOption(
            onPressed: () => Navigator.pop(c, m),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text("$m minutes"),
            ),
          ),
      ],
    ),
  );
  if (minutes == null || !context.mounted) return;
  try {
    await partners.acceptOrder(auth.currentUser.value!, x.id, minutes);
    if (context.mounted) {
      showSnack(context, "Order accepted · ready in $minutes min");
    }
  } on BusinessException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  }
}

/// Lets the hotel give an accepted guest another free room of the same type.
Future<void> _changeRoom(BuildContext context, Booking x) async {
  final free = await partners.freeUnits(
    x.roomId!,
    x.start,
    x.end!,
    exceptBookingId: x.id,
  );
  if (!context.mounted) return;
  final options = free.where((u) => u != x.roomNumber).toList();
  if (options.isEmpty) {
    showSnack(context, "No other ${x.roomName} is free on those dates.");
    return;
  }
  final pick = await showDialog<String>(
    context: context,
    builder: (c) => SimpleDialog(
      title: Text("Move ${x.userName} to…"),
      children: [
        for (final u in options)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(c, u),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text("Room $u"),
            ),
          ),
      ],
    ),
  );
  if (pick == null || !context.mounted) return;
  try {
    await partners.moveBooking(auth.currentUser.value!, x.id, pick);
    if (context.mounted) {
      showSnack(context, "${x.userName} moved to room $pick");
    }
  } on BusinessException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  }
}

ButtonStyle get _small =>
    FilledButton.styleFrom(minimumSize: const Size(88, 44));
ButtonStyle get _danger => OutlinedButton.styleFrom(
  foregroundColor: AppColors.red,
  minimumSize: const Size(88, 44),
);

/// The buttons the business sees on a booking, depending on its status.
/// [before] runs first (e.g. to close the sheet the buttons sit in).
List<Widget> bookingActions(
  BuildContext context,
  Booking x, {
  VoidCallback? before,
}) {
  VoidCallback go(Future<void> Function() f) => () {
    before?.call();
    f();
  };
  final hotel = x.kind == BusinessKind.hotel;
  final order = x.isOrder;
  final delivery = x.type == OrderType.delivery;
  final today = dayOf(DateTime.now());
  final arrived = !today.isBefore(dayOf(x.start));
  final outline = OutlinedButton.styleFrom(minimumSize: const Size(88, 44));
  return switch (x.status) {
    BookingStatus.pending => [
      OutlinedButton(
        onPressed: go(() => _setStatus(context, x, BookingStatus.declined)),
        style: _danger,
        child: const Text("Decline"),
      ),
      FilledButton(
        onPressed: go(
          () => order
              ? _acceptOrder(context, x)
              : _setStatus(context, x, BookingStatus.confirmed),
        ),
        style: _small,
        child: const Text("Accept"),
      ),
    ],
    // Food order being cooked.
    BookingStatus.confirmed when order => [
      OutlinedButton(
        onPressed: go(() => _setStatus(context, x, BookingStatus.cancelled)),
        style: _danger,
        child: const Text("Cancel"),
      ),
      FilledButton(
        onPressed: go(() => _setStatus(context, x, BookingStatus.ready)),
        style: _small,
        child: Text(delivery ? "Out for delivery" : "Mark ready"),
      ),
    ],
    BookingStatus.confirmed => [
      OutlinedButton(
        onPressed: go(() => _setStatus(context, x, BookingStatus.cancelled)),
        style: _danger,
        child: const Text("Cancel"),
      ),
      if (hotel)
        OutlinedButton(
          onPressed: go(() => _changeRoom(context, x)),
          style: outline,
          child: const Text("Change room"),
        ),
      if (arrived)
        OutlinedButton(
          onPressed: go(() => _setStatus(context, x, BookingStatus.noShow)),
          style: _danger,
          child: const Text("No-show"),
        ),
      if (arrived)
        FilledButton(
          onPressed: go(
            () => _setStatus(
              context,
              x,
              hotel ? BookingStatus.checkedIn : BookingStatus.completed,
            ),
          ),
          style: _small,
          child: Text(hotel ? "Check in" : "Guests came"),
        )
      else
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            "${hotel ? "Check-in" : "Table"} from ${shortDate(x.start)}",
            style: const TextStyle(color: AppColors.muted),
          ),
        ),
    ],
    BookingStatus.ready => [
      if (!delivery)
        OutlinedButton(
          onPressed: go(() => _setStatus(context, x, BookingStatus.noShow)),
          style: _danger,
          child: const Text("Didn't come"),
        ),
      FilledButton(
        onPressed: go(() => _setStatus(context, x, BookingStatus.completed)),
        style: _small,
        child: Text(delivery ? "Delivered" : "Picked up"),
      ),
    ],
    BookingStatus.checkedIn => [
      OutlinedButton(
        onPressed: go(() => _changeRoom(context, x)),
        style: outline,
        child: const Text("Change room"),
      ),
      FilledButton(
        onPressed: go(() => _setStatus(context, x, BookingStatus.completed)),
        style: _small,
        child: const Text("Check out"),
      ),
    ],
    _ => const [],
  };
}

class _DeskGroup extends StatelessWidget {
  final String title;
  final String empty;
  final List<Booking> list;
  final String Function(Booking) note;
  const _DeskGroup({
    required this.title,
    required this.empty,
    required this.list,
    required this.note,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$title (${list.length})",
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(empty, style: const TextStyle(color: AppColors.muted)),
          ),
        for (final x in list)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    x.userName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    "Room ${x.roomNumber ?? "–"} · ${x.roomName} · ${x.guests} guest${x.guests == 1 ? "" : "s"}",
                  ),
                  Text(note(x), style: const TextStyle(color: AppColors.muted)),
                  if (x.note.isNotEmpty)
                    Text(
                      "Note: ${x.note}",
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: bookingActions(context, x),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

// ------------------------------------------------------------------ bookings
class _Bookings extends StatefulWidget {
  final Business b;
  const _Bookings(this.b);
  @override
  State<_Bookings> createState() => _BookingsState();
}

class _BookingsState extends State<_Bookings> {
  String _filter = "New";

  Map<String, List<BookingStatus>> get _filters => {
    "New": [BookingStatus.pending],
    "Confirmed": [BookingStatus.confirmed],
    if (widget.b.isHotel) "In the hotel": [BookingStatus.checkedIn],
    "Completed": [BookingStatus.completed],
    "Closed": [
      BookingStatus.declined,
      BookingStatus.cancelled,
      BookingStatus.noShow,
    ],
    "All": BookingStatus.values,
  };

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Booking>>(
    future: partners.bookingsOfBusiness(widget.b.id),
    builder: (_, snap) {
      final all = snap.data ?? const <Booking>[];
      final list = all
          .where((x) => _filters[_filter]!.contains(x.status))
          .toList();
      // Upcoming stays first, by arrival day.
      if (_filter == "Confirmed" || _filter == "In the hotel") {
        list.sort((a, b) => a.start.compareTo(b.start));
      }
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final f in _filters.keys)
                ChoiceChip(
                  label: Text(
                    f == "New"
                        ? "New (${all.where((x) => x.status == BookingStatus.pending).length})"
                        : f,
                  ),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text("No bookings here yet.", textAlign: TextAlign.center),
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

// ------------------------------------------------------------------ rooms
/// Live board: every single room and who is in it on the chosen night.
class _Rooms extends StatefulWidget {
  final Business b;
  const _Rooms(this.b);
  @override
  State<_Rooms> createState() => _RoomsState();
}

enum _UnitState { free, booked, inside, closed }

class _RoomsState extends State<_Rooms> {
  DateTime _night = dayOf(DateTime.now());

  Future<void> _pickNight() async {
    final today = dayOf(DateTime.now());
    final d = await showDatePicker(
      context: context,
      initialDate: _night,
      firstDate: addDays(today, -30),
      lastDate: addDays(today, 365),
      helpText: "Show rooms on",
    );
    if (d != null) setState(() => _night = dayOf(d));
  }

  Future<void> _closeRoom(Room r, String unit) async {
    final reason = TextEditingController();
    var nights = 1;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text("Close room $unit"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "From ${shortDate(_night)}. Guests can't book it meanwhile.",
              ),
              Row(
                children: [
                  Expanded(
                    child: Text("$nights night${nights == 1 ? "" : "s"}"),
                  ),
                  IconButton(
                    tooltip: "Fewer nights",
                    onPressed: nights > 1 ? () => set(() => nights--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    tooltip: "More nights",
                    onPressed: nights < 60 ? () => set(() => nights++) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              TextField(
                key: const Key("blockReason"),
                controller: reason,
                decoration: const InputDecoration(
                  labelText: "Why? (repairs, cleaning…)",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text("Back"),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text("Close room"),
            ),
          ],
        ),
      ),
    );
    // Not disposed here: the dialog is still animating closed.
    final why = reason.text;
    if (ok != true || !mounted) return;
    try {
      await partners.blockRoom(
        auth.currentUser.value!,
        roomId: r.id,
        roomNumber: unit,
        start: _night,
        end: addDays(_night, nights),
        reason: why,
      );
      if (mounted) showSnack(context, "Room $unit closed");
    } on BusinessException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  /// What happens when the owner taps one room on the board.
  void _openUnit(Room r, String unit, Booking? x, RoomBlock? k) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Room $unit · ${r.name}", style: serif(size: 22)),
              Text("Night of ${shortDate(_night)}"),
              const SizedBox(height: 12),
              if (x != null)
                BookingCard(
                  x,
                  showGuest: true,
                  actions: bookingActions(
                    context,
                    x,
                    before: () => Navigator.pop(c),
                  ),
                )
              else if (k != null) ...[
                Text(
                  "Closed: ${k.reason}\n${shortDate(k.start)} → open again ${shortDate(k.end)}",
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () async {
                    Navigator.pop(c);
                    await partners.unblockRoom(auth.currentUser.value!, k.id);
                    if (mounted) showSnack(context, "Room $unit is open again");
                  },
                  child: const Text("Open it again"),
                ),
              ] else ...[
                const Text("Free – nobody is booked in this room that night."),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(c);
                    _closeRoom(r, unit);
                  },
                  icon: const Icon(Icons.block),
                  label: const Text("Close this room"),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.b;
    final today = dayOf(DateTime.now());
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RoomFormScreen(businessId: b.id)),
        ),
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("Add room type"),
      ),
      body: FutureBuilder(
        future: Future.wait([
          partners.rooms(b.id),
          partners.bookingsOfBusiness(b.id),
          partners.blocks(b.id),
        ]),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final rooms = snap.data![0] as List<Room>;
          final bookings = snap.data![1] as List<Booking>;
          final closed = snap.data![2] as List<RoomBlock>;
          if (rooms.isEmpty) {
            return const Center(child: Text("Add your first room type."));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: "Night before",
                    onPressed: () =>
                        setState(() => _night = addDays(_night, -1)),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: _pickNight,
                      child: Column(
                        children: [
                          Text(
                            _night == today
                                ? "Tonight"
                                : "Night of ${shortDate(_night)}",
                            style: serif(size: 18),
                          ),
                          if (_night == today)
                            Text(
                              shortDate(_night),
                              style: const TextStyle(color: AppColors.muted),
                            ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: "Next night",
                    onPressed: () =>
                        setState(() => _night = addDays(_night, 1)),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  _Legend(_UnitState.free),
                  _Legend(_UnitState.booked),
                  _Legend(_UnitState.inside),
                  _Legend(_UnitState.closed),
                ],
              ),
              const SizedBox(height: 8),
              for (final r in rooms) _roomCard(r, bookings, closed),
            ],
          );
        },
      ),
    );
  }

  Widget _roomCard(Room r, List<Booking> bookings, List<RoomBlock> closed) {
    final mine = bookings.where((x) => x.roomId == r.id).toList();
    final waiting = mine
        .where((x) => x.status == BookingStatus.pending && x.staysOn(_night))
        .length;
    var free = 0;
    final tiles = <Widget>[];
    for (final u in r.units) {
      final x = mine
          .where(
            (x) =>
                x.roomNumber == u &&
                (x.status == BookingStatus.confirmed ||
                    x.status == BookingStatus.checkedIn) &&
                x.staysOn(_night),
          )
          .firstOrNull;
      final k = closed
          .where(
            (k) => k.roomId == r.id && k.roomNumber == u && k.covers(_night),
          )
          .firstOrNull;
      final state = x != null
          ? (x.status == BookingStatus.checkedIn
                ? _UnitState.inside
                : _UnitState.booked)
          : k != null
          ? _UnitState.closed
          : _UnitState.free;
      if (state == _UnitState.free) free++;
      final (bg, fg) = _colors(state);
      tiles.add(
        InkWell(
          key: Key("unit-$u"),
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openUnit(r, u, x, k),
          child: Container(
            width: 96,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  u,
                  style: TextStyle(fontWeight: FontWeight.w800, color: fg),
                ),
                Text(
                  switch (state) {
                    _UnitState.free => "Free",
                    _UnitState.booked => x!.userName,
                    _UnitState.inside => x!.userName,
                    _UnitState.closed => k!.reason,
                  },
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: fg),
                ),
                Text(switch (state) {
                  _UnitState.free => "",
                  _UnitState.booked => "Booked",
                  _UnitState.inside => "In room",
                  _UnitState.closed => "Closed",
                }, style: TextStyle(fontSize: 11, color: fg)),
              ],
            ),
          ),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    r.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: "Edit ${r.name}",
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RoomFormScreen(businessId: widget.b.id, room: r),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: "Delete ${r.name}",
                  icon: const Icon(Icons.delete_outline, color: AppColors.red),
                  onPressed: () => _confirmDelete(r, mine),
                ),
              ],
            ),
            Text(
              "${egp(r.pricePerNight)} / night"
              "${r.weekendPrice == null ? "" : " · Thu & Fri ${egp(r.weekendPrice!)}"}"
              " · up to ${r.maxGuests} guests${r.active ? "" : " · closed for booking"}",
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              "$free of ${r.count} free"
              "${waiting > 0 ? " · $waiting waiting for your reply" : ""}",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: tiles),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Room r, List<Booking> mine) async {
    if (mine.any((x) => x.isActive)) {
      showSnack(
        context,
        "${r.name} has bookings. Turn off \"Open for booking\" instead.",
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text("Delete ${r.name}?"),
        content: const Text("Tourists won't see this room type any more."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text("Keep"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (ok == true) await partners.deleteRoom(auth.currentUser.value!, r.id);
  }
}

(Color, Color) _colors(_UnitState s) => switch (s) {
  _UnitState.free => (const Color(0xFFDDF3E4), const Color(0xFF1E6B3A)),
  _UnitState.booked => (const Color(0xFFFFF1D6), const Color(0xFF8A5A00)),
  _UnitState.inside => (const Color(0xFFDCEBFA), const Color(0xFF1B4F8A)),
  _UnitState.closed => (const Color(0xFFE6E6E6), const Color(0xFF555555)),
};

class _Legend extends StatelessWidget {
  final _UnitState s;
  const _Legend(this.s);
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors(s);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: fg),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(switch (s) {
          _UnitState.free => "Free",
          _UnitState.booked => "Booked",
          _UnitState.inside => "Guest inside",
          _UnitState.closed => "Closed",
        }, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

// ------------------------------------------------------------------ reviews
class _Reviews extends StatelessWidget {
  final Business b;
  const _Reviews(this.b);

  Future<void> _reply(BuildContext context, Review r) async {
    final text = TextEditingController(text: r.reply);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text("Reply to ${r.userName}"),
        content: TextField(
          key: const Key("replyText"),
          controller: text,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: "Thank you for staying with us…",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text("Back"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text("Post reply"),
          ),
        ],
      ),
    );
    final t = text.text;
    if (ok != true) return;
    await partners.replyToReview(auth.currentUser.value!, b.id, r.userId, t);
    if (context.mounted) {
      showSnack(context, t.trim().isEmpty ? "Reply removed" : "Reply posted");
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Review>>(
    future: partners.reviews(b.id),
    builder: (_, snap) {
      final list = snap.data ?? const <Review>[];
      if (list.isEmpty) {
        return const Center(
          child: Text(
            "No reviews yet. Guests can review after a completed visit.",
          ),
        );
      }
      final (avg, count) = ratingOf(list);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Text(avg.toStringAsFixed(1), style: serif(size: 34)),
              const SizedBox(width: 10),
              Stars(avg, size: 22),
              const SizedBox(width: 8),
              Text("$count reviews"),
            ],
          ),
          const SizedBox(height: 8),
          for (final r in list)
            ReviewTile(r, onReply: () => _reply(context, r)),
        ],
      );
    },
  );
}

class ReviewTile extends StatelessWidget {
  final Review r;

  /// Shown to the business only: answer the review in public.
  final VoidCallback? onReply;
  const ReviewTile(this.r, {super.key, this.onReply});
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.userName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Stars(r.stars.toDouble()),
            ],
          ),
          if (r.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(r.text),
            ),
          Text(
            shortDate(r.date),
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
          if (r.reply != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.mintLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text("Reply from the owner: ${r.reply}"),
            ),
          if (onReply != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onReply,
                icon: const Icon(Icons.reply),
                label: Text(r.reply == null ? "Reply" : "Edit reply"),
              ),
            ),
        ],
      ),
    ),
  );
}
