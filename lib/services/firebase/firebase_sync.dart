// BACKEND 2 – keeps the app's working copy in step with Firestore, live.
// Everyone gets the public collections (listings, rooms, menus, reviews,
// taken dates, places).
import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";

import "../../data/repository.dart";
import "../../models/business.dart";
import "../../models/business_json.dart";
import "../auth_service.dart";
import "../business_service.dart";
import "../notice_service.dart";
import "../report_service.dart";

class FirebaseSync {
  FirebaseSync({
    required this.db,
    required this.auth,
    required this.partners,
    required this.repo,
    required this.reports,
    required this.notices,
  });

  final FirebaseFirestore db;
  final AuthService auth;
  final LocalBusinessService partners;
  final LocalRepository repo;
  final LocalReportService reports;
  final NoticeService notices;

  final _public = <StreamSubscription<Object?>>[];
  List<Booking> _busy = const [];

  /// Turns the live updates on. Call once, after Firebase starts.
  void start() {
    _watch(
      "businesses",
      (l) => partners.loadBusinesses(l.map(businessFromJson)),
    );
    _watch("rooms", (l) => partners.loadRooms(l.map(roomFromJson)));
    _watch("menu", (l) => partners.loadMenu(l.map(menuItemFromJson)));
    _watch("reviews", (l) => partners.loadReviews(l.map(reviewFromJson)));
    _watch("blocks", (l) => partners.loadBlocks(l.map(roomBlockFromJson)));
    _watch("places", repo.loadPlaces);
    _watch("busy", (l) {
      _busy = [for (final j in l) bookingFromJson(j)];
      _pushBookings();
    });
  }

  void _pushBookings() => partners.loadBookings(visible: const [], busy: _busy);

  void _watch(String collection, void Function(List<Map<String, dynamic>>) on) {
    _public.add(_listen(db.collection(collection), on));
  }

  StreamSubscription<Object?> _listen(
    Query<Map<String, dynamic>> q,
    void Function(List<Map<String, dynamic>>) on,
  ) => q.snapshots().listen((s) {
    final rows = <Map<String, dynamic>>[];
    for (final d in s.docs) {
      rows.add({...d.data(), "id": d.data()["id"] ?? d.id});
    }
    try {
      on(rows);
    } catch (e) {
      debugPrint("Rihla: bad data in ${q.toString()}: $e");
    }
  }, onError: (Object e) => debugPrint("Rihla: can't read data: $e"));
}
