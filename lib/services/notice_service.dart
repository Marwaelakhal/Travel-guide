// BACKEND 2 – in-app notifications: "New booking request", "Your booking was
// accepted", "New partner wants to join"… Saved in Firestore
// (notifications/{id}) and shown live with a bell and a pop-up message.
// The security rules check that the sender is really part of the booking,
// business, review or report a notification is about.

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
}
