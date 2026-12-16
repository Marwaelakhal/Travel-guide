// BACKEND 2 – Notifications
import "package:flutter_test/flutter_test.dart";
import "package:travel_guide/services/notice_service.dart";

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
}
