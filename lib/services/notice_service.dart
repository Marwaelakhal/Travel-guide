// BACKEND 2 – in-app notifications: "New booking request", "Your booking was
// accepted", "New partner wants to join"… Saved in Firestore
// (notifications/{id}) and shown live with a bell and a pop-up message.
// The security rules check that the sender is really part of the booking,
// business, review or report a notification is about.
import "package:flutter/foundation.dart";

import "data_store.dart";

/// What a notification is about (the rules check each kind differently).
abstract final class NoticeKind {
  static const booking = "booking"; // refId = booking id
  static const partner = "partner"; // refId = business id (to the admin)
  static const approval = "approval"; // refId = business id (from the admin)
  static const review = "review"; // refId = review id
  static const report = "report"; // refId = report id
}

/// The team's shared inbox: every admin sees notices sent "to" this.
const adminInbox = "admin";

class Notice {
  final String id;
  final String to;
  final String from;
  final String kind;
  final String title;
  final String body;
  final String refId;
  final DateTime createdAt;
  final bool read;

  const Notice({
    required this.id,
    required this.to,
    required this.from,
    required this.kind,
    required this.title,
    required this.body,
    required this.refId,
    required this.createdAt,
    this.read = false,
  });

  factory Notice.fromJson(Map<String, dynamic> j) => Notice(
    id: j["id"] as String,
    to: j["to"] as String? ?? "",
    from: j["from"] as String? ?? "",
    kind: j["kind"] as String? ?? "",
    title: j["title"] as String? ?? "",
    body: j["body"] as String? ?? "",
    refId: j["refId"] as String? ?? "",
    createdAt:
        DateTime.tryParse(j["createdAt"] as String? ?? "") ?? DateTime(2026),
    read: j["read"] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "to": to,
    "from": from,
    "kind": kind,
    "title": title,
    "body": body,
    "refId": refId,
    "createdAt": createdAt.toIso8601String(),
    "read": read,
  };

  Notice markedRead() => Notice(
    id: id,
    to: to,
    from: from,
    kind: kind,
    title: title,
    body: body,
    refId: refId,
    createdAt: createdAt,
    read: true,
  );
}

class NoticeService {
  /// Saves (Firebase in the app). null = memory only (tests).
  NoticeService({this.store});

  final DataStore? store;
  final _all = <String, Notice>{};
  int _seq = 0;

  /// Goes up whenever the list changes (the bell listens to it).
  final changes = ValueNotifier<int>(0);

  /// The newest notice that arrived live (for the pop-up message).
  final arrived = ValueNotifier<Notice?>(null);

  /// My notices, newest first.
  List<Notice> get mine =>
      _all.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int get unread => _all.values.where((n) => !n.read).length;

  /// Replace the list with what the database sent (FirebaseSync).
  /// [quiet] = the first load after login: no pop-up for old notices.
  void load(Iterable<Notice> list, {bool quiet = false}) {
    final fresh = {for (final n in list) n.id: n};
    if (!quiet) {
      final added =
          fresh.values.where((n) => !n.read && !_all.containsKey(n.id)).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (added.isNotEmpty) arrived.value = added.first;
    }
    _all
      ..clear()
      ..addAll(fresh);
    changes.value++;
  }

  /// Signed out: forget everything (the next login starts fresh).
  void clear() {
    _all.clear();
    arrived.value = null;
    changes.value++;
  }

  /// Sends a notice. A failed notice never breaks the booking or form that
  /// sent it, so errors are only logged.
  Future<void> send({
    required String from,
    required String to,
    required String kind,
    required String title,
    required String body,
    required String refId,
  }) async {
    if (to.isEmpty || to == from || to == "guest" || from == "guest") return;
    final n = Notice(
      id: "N-${DateTime.now().microsecondsSinceEpoch}-${_seq++}",
      to: to,
      from: from,
      kind: kind,
      title: title,
      body: body.length > 300 ? "${body.substring(0, 297)}…" : body,
      refId: refId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        DateTime.now().millisecondsSinceEpoch,
      ),
    );
    try {
      await store?.put("notifications", n.id, n.toJson());
    } catch (e) {
      debugPrint("Rihla: notice not sent: $e");
    }
  }

  Future<void> markRead(String id) async {
    final n = _all[id];
    if (n == null || n.read) return;
    _all[id] = n.markedRead();
    changes.value++;
    try {
      await store?.put("notifications", id, _all[id]!.toJson());
    } catch (e) {
      debugPrint("Rihla: can't mark notice read: $e");
    }
  }

  Future<void> markAllRead() async {
    for (final n in mine.where((n) => !n.read)) {
      await markRead(n.id);
    }
  }
}

/// The app's notices (Firebase is plugged in by main()).
NoticeService notices = NoticeService();
