// BACKEND – incident reports sent from the SOS / Report screen.
// The screen only calls `reports.send(...)` and `reports.myReports(...)`;
// how and where reports are stored is decided here.

/// One incident report. Same shape will be saved in the database
/// (collection "reports", document id = [id]).
class Report {
  final String id; // case number shown to the user, e.g. TP-123456
  final String userId;
  final String type; // "Scam / overcharge", "Accident", ...
  final String description;
  final DateTime createdAt;
  final String status; // "received" -> "in_review" -> "closed"

  const Report({
    required this.id,
    required this.userId,
    required this.type,
    required this.description,
    required this.createdAt,
    this.status = "received",
  });

  factory Report.fromJson(Map<String, dynamic> j) => Report(
    id: j["id"] as String,
    userId: j["userId"] as String,
    type: j["type"] as String,
    description: j["description"] as String,
    createdAt: DateTime.parse(j["createdAt"] as String),
    status: j["status"] as String? ?? "received",
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "userId": userId,
    "type": type,
    "description": description,
    "createdAt": createdAt.toIso8601String(),
    "status": status,
  };
}
