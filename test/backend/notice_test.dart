// BACKEND 2 – Notifications
import "package:flutter_test/flutter_test.dart";
import "package:travel_guide/services/data_store.dart";
import "package:travel_guide/services/notice_service.dart";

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

Notice _n(String id, {int minute = 0}) => Notice(
  id: id,
  to: "u1",
  from: "u2",
  kind: NoticeKind.booking,
  title: "New booking request",
  body: "x",
  refId: "BK-1",
  createdAt: DateTime(2026, 12, 12, 10, minute),
);

void main() {
  test("a notice keeps its data in the database format", () {
    final n = _n("1");
    expect(Notice.fromJson(n.toJson()).toJson(), n.toJson());
    expect(n.read, isFalse);
  });

  test("send saves who, what and about which booking", () async {
    final store = MemoryStore();
    await NoticeService(store: store).send(
      from: "tourist",
      to: "hotel",
      kind: NoticeKind.booking,
      title: "New booking request",
      body: "Sara: Double room",
      refId: "BK-1",
    );
    final saved = store.docs.values.single;
    expect(saved["to"], "hotel");
    expect(saved["from"], "tourist");
    expect(saved["refId"], "BK-1");
    expect(saved["read"], false);
  });

  test("never sent to yourself or a guest", () async {
    final store = MemoryStore();
    final s = NoticeService(store: store);
    for (final to in ["a", "guest"]) {
      await s.send(
        from: "a",
        to: to,
        kind: NoticeKind.booking,
        title: "t",
        body: "",
        refId: "x",
      );
    }
    expect(store.docs, isEmpty);
  });

  test("newest first, with the number of unread", () {
    final s = NoticeService()..load([_n("1"), _n("2", minute: 5)], quiet: true);
    expect(s.mine.first.id, "2");
    expect(s.unread, 2);
  });

  test("first load is quiet; a new one later pops up", () {
    final s = NoticeService()..load([_n("1")], quiet: true);
    expect(s.arrived.value, isNull);
    s.load([_n("1"), _n("2", minute: 5)]);
    expect(s.arrived.value?.id, "2");
  });

  test("mark read lowers the count and is saved", () async {
    final store = MemoryStore();
    final s = NoticeService(store: store)
      ..load([_n("1"), _n("2")], quiet: true);
    await s.markRead("1");
    expect(s.unread, 1);
    expect(store.docs["notifications/1"]?["read"], true);
  });

  test("mark all as read", () async {
    final s = NoticeService()..load([_n("1"), _n("2")], quiet: true);
    await s.markAllRead();
    expect(s.unread, 0);
  });

  test("log out forgets the notices", () {
    final s = NoticeService()..load([_n("1")]);
    s.clear();
    expect(s.mine, isEmpty);
    expect(s.arrived.value, isNull);
  });
}
