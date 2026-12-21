// BACKEND 2 – keeps the app's working copy in step with Firestore, live.
// Everyone gets the public collections (listings, rooms, menus, reviews,
// taken dates, places). Each person also gets only their own private data:
//   tourist → their bookings, reports, favourites
//   partner → the bookings of their business
//   admin   → every booking and report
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
  final _inbox = <String, List<Notice>>{};

  final _public = <StreamSubscription<Object?>>[];
  final _private = <StreamSubscription<Object?>>[];
  List<Booking> _visible = const [];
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
    auth.currentUser.addListener(_userChanged);
    _userChanged();
  }

  void _pushBookings() => partners.loadBookings(visible: _visible, busy: _busy);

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

  String? _lastUser;

  void _userChanged() {
    final me = auth.currentUser.value;
    final key = me == null ? null : "${me.id}/${me.role.name}";
    if (key == _lastUser) return;
    _lastUser = key;
    for (final s in _private) {
      s.cancel();
    }
    _private.clear();
    _visible = const [];
    _pushBookings();
    reports.loadReports(const []);
    notices.clear();
    _inbox.clear();
    if (me == null || me.isGuest) return;

    // My notifications, plus the team's shared inbox for admins.
    final inbox = db.collection("notifications");
    for (final to in [me.id, if (me.isAdmin) adminInbox]) {
      _private.add(
        _listen(inbox.where("to", isEqualTo: to), (l) {
          final first = !_inbox.containsKey(to);
          _inbox[to] = [for (final j in l) Notice.fromJson(j)];
          notices.load(_inbox.values.expand((x) => x), quiet: first);
        }),
      );
    }

    final bookings = db.collection("bookings");
    final rep = db.collection("reports");
    final Query<Map<String, dynamic>> myBookings = me.isAdmin
        ? bookings
        : me.isPartner
        ? bookings.where("ownerId", isEqualTo: me.id)
        : bookings.where("userId", isEqualTo: me.id);
    _private
      ..add(
        _listen(myBookings, (l) {
          _visible = [for (final j in l) bookingFromJson(j)];
          _pushBookings();
        }),
      )
      ..add(
        _listen(
          me.isAdmin ? rep : rep.where("userId", isEqualTo: me.id),
          (l) => reports.loadReports(l.map(Report.fromJson)),
        ),
      )
      ..add(
        db
            .collection("userData")
            .doc(me.id)
            .snapshots()
            .listen(
              (d) => repo.loadUserData(me.id, d.data()),
              onError: (Object e) => debugPrint("Rihla: can't read data: $e"),
            ),
      );
  }
}
