import "package:material_ui/material_ui.dart";

import "../../Widgets/common.dart";
import "../../models/business.dart";
import "../../services/auth_service.dart";
import "../../services/business_service.dart";
import "../../theme.dart";
import "../../Widgets/business_widgets.dart";
import "business_details_screen.dart";

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  Future<void> _cancel(BuildContext context, Booking x) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text("Cancel this booking?"),
        content: Text("${x.businessName} will be told right away."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text("Keep it"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              minimumSize: const Size(88, 44),
            ),
            child: const Text("Cancel booking"),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await partners.setBookingStatus(
        auth.currentUser.value!,
        x.id,
        BookingStatus.cancelled,
      );
    } on BusinessException catch (e) {
      if (context.mounted) showSnack(context, e.message);
    }
  }

  Future<void> _open(BuildContext context, Booking x) async {
    final b = await partners.business(x.businessId);
    if (b != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BusinessDetailsScreen(business: b)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = auth.currentUser.value;
    return Scaffold(
      appBar: AppBar(title: Text("My bookings", style: serif(size: 22))),
      body: PageWidth(
        max: 820,
        child: me == null || me.isGuest
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    "Create a free account to book hotels and restaurants.",
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ValueListenableBuilder<int>(
                valueListenable: partners.changes,
                builder: (_, _, _) => FutureBuilder<List<Booking>>(
                  future: partners.bookingsOfUser(me.id),
                  builder: (_, snap) {
                    final list = snap.data ?? const <Booking>[];
                    if (snap.connectionState == ConnectionState.done &&
                        list.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            "No bookings yet. Find a hotel or restaurant from Home.",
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
                        final x = list[i];
                        return BookingCard(
                          x,
                          showBusiness: true,
                          actions: [
                            TextButton(
                              onPressed: () => _open(context, x),
                              child: const Text("View place"),
                            ),
                            // Food already being cooked can't be cancelled.
                            if (x.status == BookingStatus.pending ||
                                (x.status == BookingStatus.confirmed &&
                                    !x.isOrder))
                              OutlinedButton(
                                onPressed: () => _cancel(context, x),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.red,
                                  minimumSize: const Size(88, 44),
                                ),
                                child: const Text("Cancel"),
                              ),
                            if (x.status == BookingStatus.completed)
                              FilledButton.tonal(
                                onPressed: () => _open(context, x),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(88, 44),
                                ),
                                child: const Text("Write a review"),
                              ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
      ),
    );
  }
}
