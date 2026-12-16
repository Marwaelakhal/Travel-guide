// BACKEND 2 – Reports: saving, admin inbox, status and notices
import "package:flutter_test/flutter_test.dart";
import "package:travel_guide/services/data_store.dart";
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
}
