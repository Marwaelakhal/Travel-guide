import "package:material_ui/material_ui.dart";

import "../../data/repository.dart";
import "../../main.dart" show MainShell;
import "../../models/business.dart";
import "../../models/models.dart";
import "../../services/auth_service.dart";
import "../../services/business_service.dart";
import "../../services/report_service.dart";
import "../../theme.dart";
import "../../widgets/business_widgets.dart";
import "../../widgets/common.dart";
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