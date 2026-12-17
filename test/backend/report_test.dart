// BACKEND 2 – Reports: saving, admin inbox, status and notices
import "package:flutter_test/flutter_test.dart";
import "package:travel_guide/services/auth_service.dart";
import "package:travel_guide/services/data_store.dart";
import "package:travel_guide/services/notice_service.dart";
import "package:travel_guide/services/report_service.dart";

/// Keeps what would be saved in Firestore.
class MemoryStore implements DataStore {
  final docs = <String, Map<String, dynamic>>{};
  @override
  Future<void> put(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async => docs["$collection/$id"] = data;
  @override
  Future<void> remove(String collection, String id) async =>
      docs.remove("$collection/$id");
}

Future<Report> _send(LocalReportService s) =>
    s.send(userId: "u1", type: "Accident", description: "Car hit my bike");

void main() {
  tearDown(() => notices = NoticeService());

  test("a report is saved in the database", () async {
    final store = MemoryStore();
    final r = await _send(LocalReportService(store: store));
    expect(store.docs["reports/${r.id}"]?["type"], "Accident");
  });

  test("reports from the database are loaded", () async {
    final r = await _send(LocalReportService());
    final s = LocalReportService()..loadReports([r]);
    expect((await s.myReports("u1")).single.id, r.id);
  });

  test("the admin sees the reports of every user", () async {
    final s = LocalReportService();
    await _send(s);
    await s.send(userId: "u2", type: "Scam", description: "Wrong price");
    final all = await s.allReports();
    expect(all.map((r) => r.userId), ["u2", "u1"]); // newest first
  });

  test("a report moves forward, never back", () async {
    final s = LocalReportService();
    final r = await _send(s);
    expect((await s.updateStatus(r.id, "in_review")).status, "in_review");
    expect((await s.updateStatus(r.id, "closed")).status, "closed");
    expect(() => s.updateStatus(r.id, "received"), throwsArgumentError);
    expect(() => s.updateStatus(r.id, "lost"), throwsArgumentError);
  });

  test("the team gets a notice about a new report", () async {
    final store = MemoryStore();
    notices = NoticeService(store: store);
    final r = await _send(LocalReportService());
    await Future<void>.delayed(Duration.zero);
    final sent = store.docs.values.single;
    expect(sent["to"], adminInbox);
    expect(sent["refId"], r.id);
  });

  test("the user gets a notice when the status changes", () async {
    const admin = AppUser(
      id: "a1",
      name: "Admin",
      email: "admin@x.co",
      role: UserRole.admin,
    );
    auth = LocalAuthService(
      accounts: {"admin@x.co": (user: admin, password: "secret12")},
    );
    await auth.signIn("admin@x.co", "secret12");
    final s = LocalReportService();
    final r = await _send(s);
    final store = MemoryStore();
    notices = NoticeService(store: store);
    await s.updateStatus(r.id, "closed");
    await Future<void>.delayed(Duration.zero);
    final sent = store.docs.values.single;
    expect(sent["to"], "u1");
    expect(sent["title"], contains("closed"));
  });
}
