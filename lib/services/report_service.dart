// BACKEND – incident reports sent from the SOS / Report screen.
// The screen only calls `reports.send(...)` and `reports.myReports(...)`;
// how and where reports are stored is decided here.
import "dart:async";

import "auth_service.dart";
import "data_store.dart";
import "notice_service.dart";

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

/// The steps a report goes through, in order. A report only moves forward.
const reportStatuses = ["received", "in_review", "closed"];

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

  /// Moves a report to its next step (received -> in_review -> closed).
  Future<Report> updateStatus(String reportId, String status);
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
    // Tell the Rihla team (guests have no account to send from).
    unawaited(
      notices.send(
        from: userId,
        to: adminInbox,
        kind: NoticeKind.report,
        refId: report.id,
        title: "New safety report: $type",
        body: report.description,
      ),
    );
    return report;
  }

  @override
  Future<List<Report>> myReports(String userId) async =>
      _reports.where((r) => r.userId == userId).toList().reversed.toList();

  @override
  Future<List<Report>> allReports() async => _reports.reversed.toList();

  @override
  Future<Report> updateStatus(String reportId, String status) async {
    if (!reportStatuses.contains(status)) {
      throw ArgumentError("unknown status: $status");
    }
    final i = _reports.indexWhere((r) => r.id == reportId);
    if (i == -1) throw ArgumentError("no report with id $reportId");
    final old = _reports[i];
    if (reportStatuses.indexOf(status) < reportStatuses.indexOf(old.status)) {
      throw ArgumentError("a report cannot go back to \"$status\"");
    }
    final updated = Report(
      id: old.id,
      userId: old.userId,
      type: old.type,
      description: old.description,
      createdAt: old.createdAt,
      status: status,
    );
    await store?.put("reports", updated.id, updated.toJson());
    _reports[i] = updated;
    final admin = auth.currentUser.value?.id;
    if (admin != null && status != old.status) {
      unawaited(
        notices.send(
          from: admin,
          to: old.userId,
          kind: NoticeKind.report,
          refId: old.id,
          title: status == "closed"
              ? "Your report ${old.id} is closed"
              : "Your report ${old.id} is being reviewed",
          body: "${old.type}: ${old.description}",
        ),
      );
    }
    return updated;
  }
}

/// The one report service the app uses. main() connects it to Firebase.
ReportService reports = LocalReportService();
