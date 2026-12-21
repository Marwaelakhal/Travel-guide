import "package:material_ui/material_ui.dart";

import "../../data/repository.dart";
import "../../main.dart" show MainShell;
import "../../models/business.dart";
import "../../models/models.dart";
import "../../services/auth_service.dart";
import "../../services/business_service.dart";
import "../../services/report_service.dart";
import "../../theme.dart";
import "../../Widgets/business_widgets.dart";
import "../../Widgets/common.dart";
import "../stays/business_details_screen.dart";
import "place_form_screen.dart";
import "../notices_screen.dart";

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (auth.currentUser.value?.isAdmin != true) {
      return Scaffold(
        appBar: AppBar(title: const Text("Admin")),
        body: const Center(child: Text("Only admins can open this page.")),
      );
    }
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const RihlaLogo(size: 34),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  "Admin dashboard",
                  overflow: TextOverflow.ellipsis,
                  style: serif(size: 22),
                ),
              ),
            ],
          ),
          actions: [
            const NoticeBell(),
            // Opened after login (not from the tourist app): offer the way there.
            if (!Navigator.canPop(context))
              IconButton(
                tooltip: "Open the tourist app",
                icon: const Icon(Icons.travel_explore),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MainShell()),
                ),
              ),
            IconButton(
              tooltip: "Log out",
              icon: const Icon(Icons.logout),
              onPressed: auth.signOut,
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: AppColors.ink,
            indicatorColor: AppColors.ink,
            tabs: [
              Tab(icon: Icon(Icons.dashboard_outlined), text: "Overview"),
              Tab(icon: Icon(Icons.handshake_outlined), text: "Partners"),
              Tab(icon: Icon(Icons.event_note_outlined), text: "Bookings"),
              Tab(icon: Icon(Icons.place_outlined), text: "Places"),
              Tab(icon: Icon(Icons.report_outlined), text: "Reports"),
              Tab(icon: Icon(Icons.group_outlined), text: "Users"),
            ],
          ),
        ),
        body: PageWidth(
          max: 1200,
          child: const TabBarView(
            children: [
              _Overview(),
              _Partners(),
              _AllBookings(),
              _Places(),
              _Reports(),
              _Users(),
            ],
          ),
        ),
      ),
    );
  }
}
class _Overview extends StatelessWidget {
  const _Overview();

  Future<(List<int>, Earnings, int)> _load() async {
    final places = await repo.getPlaces();
    final all = await reports.allReports();
    final users = await auth.listUsers();
    final biz = await partners.businesses(includeHidden: true);
    return (
      [
        places.length,
        biz.where((b) => b.isVisible).length,
        all.where((r) => r.status != "closed").length,
        users.length,
      ],
      await partners.rafiqEarnings(),
      biz.where((b) => b.status == BusinessStatus.pending).length,
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: repo.changes,
    builder: (_, _, _) => ValueListenableBuilder<int>(
      valueListenable: partners.changes,
      builder: (_, _, _) => FutureBuilder(
        future: _load(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (c, e, waiting) = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (waiting > 0)
                Card(
                  color: const Color(0xFFFFF1D6),
                  child: ListTile(
                    leading: const Icon(
                      Icons.hourglass_top,
                      color: Color(0xFF8A5A00),
                    ),
                    title: Text(
                      "$waiting partner${waiting == 1 ? "" : "s"} waiting for approval",
                    ),
                    subtitle: const Text("Open the Partners tab to review."),
                  ),
                ),
              Text("Rihla income", style: serif(size: 20)),
              const SizedBox(height: 8),
              statGrid([
                StatBox(
                  Icons.savings_outlined,
                  "Total Rihla income",
                  egp(e.rafiqIncome),
                ),
                StatBox(Icons.percent, "From commissions", egp(e.commission)),
                StatBox(
                  Icons.calendar_month,
                  "Monthly rents",
                  egp(e.monthlyFees),
                ),
                StatBox(
                  Icons.payments_outlined,
                  "Booking sales (${e.bookings})",
                  egp(e.sales),
                ),
              ]),
              const SizedBox(height: 18),
              Text("The app", style: serif(size: 20)),
              const SizedBox(height: 8),
              statGrid([
                StatBox(Icons.place, "Places", "${c[0]}"),
                StatBox(Icons.storefront, "Live partners", "${c[1]}"),
                StatBox(Icons.report_problem, "Open reports", "${c[2]}"),
                StatBox(Icons.group, "Users", "${c[3]}"),
              ]),
              const SizedBox(height: 20),
              const Text(
                "Changes made here show to every tourist right away. "
                "Today the data lives on this device; after the Firebase step "
                "it is saved online for everyone.",
                style: TextStyle(color: AppColors.muted, height: 1.5),
              ),
            ],
          );
        },
      ),
    ),
  );
}
class _Partners extends StatelessWidget {
  const _Partners();

  Future<void> _setStatus(
    BuildContext context,
    Business b,
    BusinessStatus s,
  ) async {
    await partners.setStatus(auth.currentUser.value!, b.id, s);
    if (context.mounted) {
      showSnack(context, switch (s) {
        BusinessStatus.approved => "${b.name} is live",
        BusinessStatus.suspended => "${b.name} is paused",
        BusinessStatus.pending => "${b.name} moved back to waiting",
      });
    }
  }

  Future<void> _editDeal(BuildContext context, Business b) async {
    var deal = b.deal;
    final percent = TextEditingController(
      text: b.commissionPercent.toStringAsFixed(0),
    );
    final fee = TextEditingController(
      text: b.monthlyFee == 0 ? "" : "${b.monthlyFee}",
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text("Deal with ${b.name}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioGroup<DealType>(
                groupValue: deal,
                onChanged: (v) => set(() => deal = v!),
                child: const Column(
                  children: [
                    RadioListTile(
                      value: DealType.commission,
                      title: Text("Commission per booking"),
                    ),
                    RadioListTile(
                      value: DealType.monthlyRent,
                      title: Text("Fixed monthly rent"),
                    ),
                  ],
                ),
              ),
              if (deal == DealType.commission)
                TextField(
                  key: const Key("dealPercent"),
                  controller: percent,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Commission %",
                    helperText: "0 to 50",
                  ),
                )
              else
                TextField(
                  key: const Key("dealFee"),
                  controller: fee,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Monthly fee (EGP)",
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
              child: const Text("Save deal"),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      try {
        await partners.setDeal(
          auth.currentUser.value!,
          b.id,
          deal,
          commissionPercent: double.tryParse(percent.text.trim()) ?? -1,
          monthlyFee: int.tryParse(fee.text.trim()) ?? 0,
        );
        if (context.mounted) showSnack(context, "Deal saved");
      } on BusinessException catch (e) {
        if (context.mounted) showSnack(context, e.message);
      }
    }
    percent.dispose();
    fee.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: partners.changes,
    builder: (_, _, _) => FutureBuilder(
      future: () async {
        final list = await partners.businesses(includeHidden: true);
        list.sort((a, b) => a.status.index.compareTo(b.status.index));
        return [for (final b in list) (b, await partners.earningsOf(b.id))];
      }(),
      builder: (_, snap) {
        final rows = snap.data ?? const [];
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final (b, e) = rows[i];
            final (bg, fg, label) = switch (b.status) {
              BusinessStatus.pending => (
                const Color(0xFFFFF1D6),
                const Color(0xFF8A5A00),
                "Waiting",
              ),
              BusinessStatus.approved => (
                const Color(0xFFDDF3E4),
                const Color(0xFF1E6B3A),
                "Live",
              ),
              BusinessStatus.suspended => (
                AppColors.redSoft,
                AppColors.red,
                "Paused",
              ),
            };
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        BusinessPhoto(b, width: 52, height: 52),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                "${b.isHotel ? "Hotel" : "Restaurant"} · ${b.city.label} · ${b.phone}",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Pill(label, color: bg, textColor: fg),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text("Deal: ${b.dealLabel}"),
                    Text(
                      "Sales ${egp(e.sales)} · Rihla earns ${egp(e.rafiqIncome)}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BusinessDetailsScreen(business: b),
                            ),
                          ),
                          child: const Text("View"),
                        ),
                        OutlinedButton(
                          onPressed: () => _editDeal(context, b),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(88, 44),
                          ),
                          child: const Text("Set deal"),
                        ),
                        if (b.status != BusinessStatus.approved)
                          FilledButton(
                            onPressed: () =>
                                _setStatus(context, b, BusinessStatus.approved),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(88, 44),
                            ),
                            child: Text(
                              b.status == BusinessStatus.pending
                                  ? "Approve"
                                  : "Reopen",
                            ),
                          ),
                        if (b.status == BusinessStatus.approved)
                          OutlinedButton(
                            onPressed: () => _setStatus(
                              context,
                              b,
                              BusinessStatus.suspended,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.red,
                              minimumSize: const Size(88, 44),
                            ),
                            child: const Text("Pause"),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
class _AllBookings extends StatelessWidget {
  const _AllBookings();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: partners.changes,
    builder: (_, _, _) => FutureBuilder<List<Booking>>(
      future: partners.allBookings(),
      builder: (_, snap) {
        final list = snap.data ?? const <Booking>[];
        if (snap.connectionState == ConnectionState.done && list.isEmpty) {
          return const Center(child: Text("No bookings yet."));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => BookingCard(
            list[i],
            showBusiness: true,
            showGuest: true,
            showCommission: true,
          ),
        );
      },
    ),
  );
}
class _Places extends StatelessWidget {
  const _Places();

  Future<void> _delete(BuildContext context, Place p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text("Delete ${p.name}?"),
        content: const Text("Tourists will no longer see this place."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              minimumSize: const Size(88, 44),
            ),
            onPressed: () => Navigator.pop(d, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (ok == true) await repo.deletePlace(p.id);
  }

  void _openForm(BuildContext context, [Place? p]) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => PlaceFormScreen(place: p)),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _openForm(context),
      backgroundColor: AppColors.ink,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text("Add place"),
    ),
    body: PageWidth(
      max: 900,
      child: ValueListenableBuilder<int>(
        valueListenable: repo.changes,
        builder: (_, _, _) => FutureBuilder<List<Place>>(
          future: repo.getPlaces(),
          builder: (_, snap) {
            final places = snap.data ?? const <Place>[];
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: places.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final p = places[i];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: PlacePhoto(p, width: 56, height: 56),
                    title: Text(
                      p.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      "${p.city.label} · ${p.category}"
                      "${p.tickets.foreigners != null ? " · ${p.tickets.foreigners}" : ""}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: "Edit ${p.name}",
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _openForm(context, p),
                        ),
                        IconButton(
                          tooltip: "Delete ${p.name}",
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppColors.red,
                          ),
                          onPressed: () => _delete(context, p),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ),
  );
}
class _Reports extends StatefulWidget {
  const _Reports();
  @override
  State<_Reports> createState() => _ReportsState();
}

class _ReportsState extends State<_Reports> {
  late Future<List<Report>> _list = reports.allReports();

  Future<void> _advance(Report r) async {
    final next = reportStatuses[reportStatuses.indexOf(r.status) + 1];
    await reports.updateStatus(r.id, next);
    setState(() => _list = reports.allReports());
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Report>>(
    future: _list,
    builder: (_, snap) {
      final list = snap.data ?? const <Report>[];
      if (list.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              "No reports yet. Reports tourists send from the SOS screen appear here.",
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final r = list[i];
          final last = r.status == reportStatuses.last;
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        r.id,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Pill(
                        r.status.replaceAll("_", " "),
                        color: last
                            ? AppColors.mintLight
                            : const Color(0xFFFFF1D6),
                        textColor: last
                            ? AppColors.ink
                            : const Color(0xFF8A5A00),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    r.type,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(r.description),
                  const SizedBox(height: 4),
                  Text(
                    "${r.createdAt.day}/${r.createdAt.month}/${r.createdAt.year} · user ${r.userId}",
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  if (!last) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonal(
                        onPressed: () => _advance(r),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(120, 44),
                        ),
                        child: Text(
                          r.status == "received"
                              ? "Mark in review"
                              : "Close report",
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
class _Users extends StatefulWidget {
  const _Users();
  @override
  State<_Users> createState() => _UsersState();
}

class _UsersState extends State<_Users> {
  late Future<List<AppUser>> _list = auth.listUsers();

  Future<void> _setRole(AppUser u, UserRole role) async {
    try {
      await auth.setRole(u.id, role);
      setState(() => _list = auth.listUsers());
      if (mounted) showSnack(context, "${u.name} is now: ${role.label}");
    } on AuthException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<AppUser>>(
    future: _list,
    builder: (_, snap) {
      final list = snap.data ?? const <AppUser>[];
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, i) {
          final u = list[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.gold,
                child: Text(
                  u.initial,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                u.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text("${u.email}\n${u.role.label}"),
              isThreeLine: true,
              trailing: PopupMenuButton<UserRole>(
                tooltip: "Change role of ${u.name}",
                icon: const Icon(Icons.manage_accounts_outlined),
                onSelected: (r) => _setRole(u, r),
                itemBuilder: (_) => [
                  for (final r in UserRole.values)
                    CheckedPopupMenuItem(
                      value: r,
                      checked: r == u.role,
                      child: Text(r.label),
                    ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
