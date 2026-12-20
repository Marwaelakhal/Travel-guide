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
