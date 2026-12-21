// Notifications: the bell with the unread count, and the list behind it.
import "package:material_ui/material_ui.dart";

import "../services/notice_service.dart";
import "../theme.dart";
import "../Widgets/common.dart";

IconData _icon(String kind) => switch (kind) {
  NoticeKind.booking => Icons.event_available_outlined,
  NoticeKind.partner => Icons.storefront_outlined,
  NoticeKind.approval => Icons.verified_outlined,
  NoticeKind.review => Icons.star_outline,
  NoticeKind.report => Icons.shield_outlined,
  _ => Icons.notifications_none,
};

String _ago(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return "just now";
  if (d.inMinutes < 60) return "${d.inMinutes} min ago";
  if (d.inHours < 24) return "${d.inHours} h ago";
  if (d.inDays < 7) return "${d.inDays} d ago";
  return "${t.day}/${t.month}/${t.year}";
}

/// Bell with the number of unread notifications; opens the list.
class NoticeBell extends StatelessWidget {
  final Color? color;
  const NoticeBell({super.key, this.color});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: notices.changes,
    builder: (context, _, _) {
      final n = notices.unread;
      return IconButton(
        key: const Key("notice-bell"),
        tooltip: n == 0 ? "Notifications" : "$n new notifications",
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NoticesScreen()),
        ),
        icon: Badge(
          isLabelVisible: n > 0,
          label: Text(n > 9 ? "9+" : "$n"),
          child: Icon(Icons.notifications_outlined, color: color),
        ),
      );
    },
  );
}

class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: notices.changes,
    builder: (context, _, _) {
      final list = notices.mine;
      return Scaffold(
        appBar: AppBar(
          title: Text("Notifications", style: serif(size: 22)),
          actions: [
            if (notices.unread > 0)
              TextButton(
                onPressed: notices.markAllRead,
                child: const Text("Mark all read"),
              ),
          ],
        ),
        body: list.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 56,
                        color: AppColors.muted,
                      ),
                      SizedBox(height: 12),
                      Text(
                        "No notifications yet.\nBookings, approvals and replies will show up here.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.muted, height: 1.5),
                      ),
                    ],
                  ),
                ),
              )
            : PageWidth(
                max: 760,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final n = list[i];
                    return ListTile(
                      key: Key("notice-${n.id}"),
                      tileColor: n.read ? null : AppColors.mintLight,
                      leading: CircleAvatar(
                        backgroundColor: n.read
                            ? AppColors.border
                            : AppColors.ink,
                        foregroundColor: n.read ? AppColors.ink : Colors.white,
                        child: Icon(_icon(n.kind), size: 20),
                      ),
                      title: Text(
                        n.title,
                        style: TextStyle(
                          fontWeight: n.read
                              ? FontWeight.w500
                              : FontWeight.w700,
                        ),
                      ),
                      subtitle: Text("${n.body}\n${_ago(n.createdAt)}"),
                      isThreeLine: true,
                      onTap: () => notices.markRead(n.id),
                    );
                  },
                ),
              ),
      );
    },
  );
}
