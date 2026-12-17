// BACKEND – incident reports sent from the SOS / Report screen.
// The screen only calls `reports.send(...)` and `reports.myReports(...)`;
// how and where reports are stored is decided here.
import "data_store.dart";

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

/// Any backend (local, Firebase, your own API) implements this.
abstract class ReportService {
  /// Saves the report and returns it with its case number.
  Future<Report> send({
    required String userId,
    required String type,
    required String description,
  });

  /// Reports sent by this user, newest first.
  Future<List<Report>> myReports(String userId);

  /// Admin inbox: every report, newest first.
  Future<List<Report>> allReports();
}

/// Rules and a working copy in memory; every report is saved through
/// [store] (Firebase in the app, nothing in tests).
class LocalReportService implements ReportService {
  LocalReportService({this.store});
  final DataStore? store;
  List<Report> _reports = [];

  /// Replace the working copy with what the database sent (FirebaseSync).
  void loadReports(Iterable<Report> list) {
    _reports = [...list]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Future<Report> send({
    required String userId,
    required String type,
    required String description,
  }) async {
    if (description.trim().isEmpty) {
      throw ArgumentError("description is empty");
    }
    final now = DateTime.now();
    final report = Report(
      id: "TP-${now.microsecondsSinceEpoch.toString().substring(9)}",
      userId: userId,
      type: type,
      description: description.trim(),
      createdAt: now,
    );
    await store?.put("reports", report.id, report.toJson());
    _reports.add(report);
    return report;
  }

  @override
  Future<List<Report>> myReports(String userId) async =>
      _reports.where((r) => r.userId == userId).toList().reversed.toList();

  @override
  Future<List<Report>> allReports() async => _reports.reversed.toList();
}

/// The one report service the app uses. main() connects it to Firebase.
ReportService reports = LocalReportService();
