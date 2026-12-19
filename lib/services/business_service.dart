// BACKEND 2 – partners (hotels & restaurants), bookings and Rihla's income.
// LocalBusinessService holds the rules and a working copy in memory; every
// change is saved through a [DataStore] (Firebase in the app, none in tests).
import "dart:async";

import "package:flutter/foundation.dart";

import "../models/business.dart";
import "../models/business_json.dart";
import "../models/models.dart";
import "auth_service.dart";
import "data_store.dart";
import "notice_service.dart";
import "payment_service.dart";

/// Thrown with a message that is safe to show on screen.
class BusinessException implements Exception {
  final String message;
  const BusinessException(this.message);
  @override
  String toString() => message;
}

abstract class BusinessService {
  /// Goes up by one on every change, so screens can refresh.
  ValueListenable<int> get changes;

  // ---- listings
  /// Tourists see approved businesses only; the admin can ask for all.
  Future<List<Business>> businesses({
    BusinessKind? kind,
    City? city,
    bool includeHidden = false,
  });
  Future<Business?> business(String id);
  Future<Business?> businessOf(String ownerId);

  /// Partner creates / edits their own business (new ones wait for approval).
  Future<Business> saveBusiness(AppUser by, Business b);

  // ---- rooms and menu
  Future<List<Room>> rooms(String businessId, {bool onlyActive = false});
  Future<void> saveRoom(AppUser by, Room room);
  Future<void> deleteRoom(AppUser by, String roomId);
  Future<List<MenuItem>> menu(String businessId, {bool onlyActive = false});
  Future<void> saveMenuItem(AppUser by, MenuItem item);
  Future<void> deleteMenuItem(AppUser by, String itemId);

  /// Quick switch: sold out today / back on the menu.
  Future<void> setDishAvailable(AppUser by, String itemId, bool available);

  // ---- bookings
  Future<int> roomsLeft(String roomId, DateTime checkIn, DateTime checkOut);
  Future<Booking> bookRoom(
    AppUser by, {
    required String roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guests,
    String note = "",
    String phone = "",
    TestCard? card,
    bool depositOnly = false,
  });
  Future<Booking> reserveTable(
    AppUser by, {
    required String businessId,
    required DateTime time,
    required int people,
    List<OrderLine> items = const [],
    String note = "",
  });

  /// Tourist orders food for pickup or delivery. [dishes]: dish id → quantity.
  Future<Booking> placeOrder(
    AppUser by, {
    required String businessId,
    required OrderType type,
    required Map<String, int> dishes,
    String phone = "",
    String address = "",
    String note = "",
    TestCard? card,
  });

  /// Kitchen accepts an order and promises it in [minutes].
  Future<Booking> acceptOrder(AppUser by, String bookingId, int minutes);

  /// Tables still free around [time] (a meal is counted as 90 minutes).
  Future<int> tablesLeft(String businessId, DateTime time);
  Future<List<Booking>> bookingsOfBusiness(String businessId);
  Future<List<Booking>> bookingsOfUser(String userId);
  Future<List<Booking>> allBookings();
  Future<Booking> setBookingStatus(
    AppUser by,
    String bookingId,
    BookingStatus s,
  );

  // ---- hotel front desk
  /// Rooms of this type with no accepted guest and not closed on those dates.
  Future<List<String>> freeUnits(
    String roomId,
    DateTime start,
    DateTime end, {
    String? exceptBookingId,
  });

  /// Gives an accepted guest a different room of the same type.
  Future<Booking> moveBooking(AppUser by, String bookingId, String roomNumber);
  Future<List<RoomBlock>> blocks(String businessId);

  /// Closes one room for some days so nobody can book it.
  Future<RoomBlock> blockRoom(
    AppUser by, {
    required String roomId,
    required String roomNumber,
    required DateTime start,
    required DateTime end,
    String reason = "",
  });
  Future<void> unblockRoom(AppUser by, String blockId);

  // ---- reviews
  Future<List<Review>> reviews(String businessId);
  Future<bool> canReview(String userId, String businessId);
  Future<void> addReview(AppUser by, String businessId, int stars, String text);

  /// The business answers a review in public (empty text removes the answer).
  Future<void> replyToReview(
    AppUser by,
    String businessId,
    String userId,
    String text,
  );

  // ---- money
  Future<Earnings> earningsOf(String businessId);
  Future<Earnings> rafiqEarnings();

  // ---- app admin
  Future<void> setStatus(AppUser by, String businessId, BusinessStatus s);
  Future<void> setDeal(
    AppUser by,
    String businessId,
    DealType deal, {
    double commissionPercent = 10,
    int monthlyFee = 0,
  });
}

/// Average stars and how many reviews.
(double, int) ratingOf(List<Review> r) => r.isEmpty
    ? (0, 0)
    : (r.map((e) => e.stars).reduce((a, b) => a + b) / r.length, r.length);

class LocalBusinessService implements BusinessService {
  /// Saves every change (Firebase in the app). null = memory only (tests).
  final DataStore? store;

  /// Starts empty; tests can pass sample data.
  LocalBusinessService({
    this.store,
    List<Business> businesses = const [],
    List<Room> rooms = const [],
    List<MenuItem> menu = const [],
    List<Booking> bookings = const [],
    List<Review> reviews = const [],
    List<RoomBlock> blocks = const [],
  }) : _biz = {for (final b in businesses) b.id: b},
       _rooms = {for (final r in rooms) r.id: r},
       _menu = {for (final m in menu) m.id: m},
       _bookings = [...bookings],
       _reviews = [...reviews],
       _blocks = [...blocks];

  final Map<String, Business> _biz;
  final Map<String, Room> _rooms;
  final Map<String, MenuItem> _menu;
  List<Booking> _bookings;
  List<Review> _reviews;
  List<RoomBlock> _blocks;
  final _changes = ValueNotifier<int>(0);
  int _seq = 0;

  String _id(String prefix) =>
      "$prefix-${DateTime.now().microsecondsSinceEpoch}-${_seq++}";
  void _changed() => _changes.value++;

  /// Now, to the millisecond. Phones keep microseconds but web does not, so
  /// saved times must round-trip the same on both (the security rules
  /// compare them when a booking is updated).
  DateTime _nowMs() => DateTime.fromMillisecondsSinceEpoch(
    DateTime.now().millisecondsSinceEpoch,
  );

  Future<void> _save(Future<void> Function(DataStore s) write) async {
    final s = store;
    if (s == null) return;
    try {
      await write(s);
    } on SaveException catch (e) {
      throw BusinessException(e.message);
    }
  }

  Future<void> _put(String col, String id, Map<String, dynamic> data) =>
      _save((s) => s.put(col, id, data));
  Future<void> _remove(String col, String id) =>
      _save((s) => s.remove(col, id));

  /// The full booking for the guest and the business, and a copy without
  /// personal details so other tourists can see what is taken.
  Future<void> _putBooking(Booking x) => _save((s) async {
    // ownerId lets the business (and the security rules) find it.
    await s.put("bookings", x.id, {
      ...x.toJson(),
      "ownerId": _biz[x.businessId]?.ownerId ?? "",
    });
    await s.put("busy", x.id, x.toBusyJson());
  });

  // ------------------------------------------------------------ loading
  /// Replace the working copy with what the database sent (FirebaseSync).
  void loadBusinesses(Iterable<Business> list) {
    _biz
      ..clear()
      ..addAll({for (final b in list) b.id: b});
    _changed();
  }

  void loadRooms(Iterable<Room> list) {
    _rooms
      ..clear()
      ..addAll({for (final r in list) r.id: r});
    _changed();
  }

  void loadMenu(Iterable<MenuItem> list) {
    _menu
      ..clear()
      ..addAll({for (final m in list) m.id: m});
    _changed();
  }

  void loadReviews(Iterable<Review> list) {
    _reviews = [...list];
    _changed();
  }

  void loadBlocks(Iterable<RoomBlock> list) {
    _blocks = [...list];
    _changed();
  }

  /// [visible]: full bookings this user may read. [busy]: everyone's
  /// bookings without personal details (only used to count free rooms).
  void loadBookings({
    required Iterable<Booking> visible,
    required Iterable<Booking> busy,
  }) {
    final byId = {
      for (final b in busy) b.id: b,
      for (final b in visible) b.id: b,
    };
    _bookings = byId.values.toList();
    _changed();
  }

  @override
  ValueListenable<int> get changes => _changes;

  // ------------------------------------------------------------ checks
  void _requireAdmin(AppUser by) {
    if (!by.isAdmin) {
      throw const BusinessException("Only the Rihla team can do this.");
    }
  }

  Business _owned(AppUser by, String businessId) {
    final b = _biz[businessId];
    if (b == null) throw const BusinessException("Business not found.");
    if (!by.isAdmin && b.ownerId != by.id) {
      throw const BusinessException("You can only manage your own business.");
    }
    return b;
  }

  void _requireTourist(AppUser by) {
    if (by.isGuest) {
      throw const BusinessException("Create a free account to book.");
    }
  }

  // ------------------------------------------------------------ listings
  @override
  Future<List<Business>> businesses({
    BusinessKind? kind,
    City? city,
    bool includeHidden = false,
  }) async => _biz.values
      .where((b) => includeHidden || b.isVisible)
      .where((b) => kind == null || b.kind == kind)
      .where((b) => city == null || b.city == city)
      .toList();

  @override
  Future<Business?> business(String id) async => _biz[id];

  @override
  Future<Business?> businessOf(String ownerId) async {
    for (final b in _biz.values) {
      if (b.ownerId == ownerId) return b;
    }
    return null;
  }

  @override
  Future<Business> saveBusiness(AppUser by, Business b) async {
    if (b.name.trim().isEmpty) {
      throw const BusinessException("Enter the business name.");
    }
    if (b.phone.trim().isEmpty) {
      throw const BusinessException("Enter a phone number.");
    }
    if (b.discountPercent < 0 || b.discountPercent > 90) {
      throw const BusinessException("Discount must be between 0 and 90%.");
    }
    if (b.tableCount < 0 || b.deliveryFee < 0 || b.minOrder < 0) {
      throw const BusinessException(
        "Tables, fee and minimum can't be negative.",
      );
    }
    final old = _biz[b.id];
    Business saved;
    if (old == null) {
      if (!by.isPartner && !by.isAdmin) {
        throw const BusinessException("Only partners can add a business.");
      }
      if (!by.isAdmin && await businessOf(by.id) != null) {
        throw const BusinessException("You already have a business on Rihla.");
      }
      // New partners wait for the Rihla team; the deal is set by the admin.
      saved = Business(
        id: _id(b.isHotel ? "hotel" : "rest"),
        ownerId: by.isAdmin ? b.ownerId : by.id,
        kind: b.kind,
        name: b.name.trim(),
        city: b.city,
        area: b.area,
        about: b.about,
        phone: b.phone,
        imageUrl: b.imageUrl,
        imageCredit: b.imageCredit,
        mapUrl: b.mapUrl,
        openingHours: b.openingHours,
        tags: b.tags,
        policies: b.policies,
        discountPercent: b.discountPercent,
        status: by.isAdmin ? b.status : BusinessStatus.pending,
        tableCount: b.tableCount,
        acceptingOrders: b.acceptingOrders,
        offersPickup: b.offersPickup,
        offersDelivery: b.offersDelivery,
        deliveryFee: b.deliveryFee,
        minOrder: b.minOrder,
      );
    } else {
      _owned(by, b.id);
      // Partners can't change their own approval or deal.
      saved = by.isAdmin
          ? b
          : b.copyWith(
              status: old.status,
              deal: old.deal,
              commissionPercent: old.commissionPercent,
              monthlyFee: old.monthlyFee,
            );
    }
    _biz[saved.id] = saved;
    await _put("businesses", saved.id, saved.toJson());
    if (old == null && !by.isAdmin) {
      _tell(
        by,
        adminInbox,
        NoticeKind.partner,
        saved.id,
        "New partner request",
        "${saved.name} (${saved.isHotel ? "hotel" : "restaurant"}, ${saved.area}) wants to join Rihla.",
      );
    }
    _changed();
    return saved;
  }

  // ------------------------------------------------------------ rooms & menu
  @override
  Future<List<Room>> rooms(
    String businessId, {
    bool onlyActive = false,
  }) async =>
      _rooms.values
          .where((r) => r.businessId == businessId && (!onlyActive || r.active))
          .toList()
        ..sort((a, b) => a.pricePerNight.compareTo(b.pricePerNight));

  @override
  Future<void> saveRoom(AppUser by, Room room) async {
    _owned(by, room.businessId);
    if (room.name.trim().isEmpty) {
      throw const BusinessException("Enter the room name.");
    }
    if (room.pricePerNight <= 0) {
      throw const BusinessException("Price must be more than 0.");
    }
    final numbers = [
      for (final n in room.numbers)
        if (n.trim().isNotEmpty) n.trim(),
    ];
    if (numbers.toSet().length != numbers.length) {
      throw const BusinessException("Each room number can be used only once.");
    }
    final count = numbers.isEmpty ? room.count : numbers.length;
    if (room.maxGuests < 1 || count < 1) {
      throw const BusinessException(
        "Guests and number of rooms must be at least 1.",
      );
    }
    if (room.weekendPrice != null && room.weekendPrice! <= 0) {
      throw const BusinessException("Weekend price must be more than 0.");
    }
    final id = room.id.isEmpty ? _id("room") : room.id;
    _rooms[id] = Room(
      id: id,
      businessId: room.businessId,
      name: room.name.trim(),
      about: room.about,
      pricePerNight: room.pricePerNight,
      maxGuests: room.maxGuests,
      count: count,
      amenities: room.amenities,
      active: room.active,
      numbers: numbers,
      weekendPrice: room.weekendPrice,
    );
    await _put("rooms", id, _rooms[id]!.toJson());
    _changed();
  }

  @override
  Future<void> deleteRoom(AppUser by, String roomId) async {
    final r = _rooms[roomId];
    if (r == null) return;
    _owned(by, r.businessId);
    _rooms.remove(roomId);
    await _remove("rooms", roomId);
    _changed();
  }

  @override
  Future<List<MenuItem>> menu(
    String businessId, {
    bool onlyActive = false,
  }) async => _menu.values
      .where((m) => m.businessId == businessId && (!onlyActive || m.active))
      .toList();

  @override
  Future<void> saveMenuItem(AppUser by, MenuItem item) async {
    _owned(by, item.businessId);
    if (item.name.trim().isEmpty) {
      throw const BusinessException("Enter the dish name.");
    }
    if (item.price <= 0) {
      throw const BusinessException("Price must be more than 0.");
    }
    final id = item.id.isEmpty ? _id("dish") : item.id;
    _menu[id] = MenuItem(
      id: id,
      businessId: item.businessId,
      name: item.name.trim(),
      about: item.about,
      price: item.price,
      section: item.section.trim().isEmpty
          ? "Main dishes"
          : item.section.trim(),
      active: item.active,
      tags: item.tags,
    );
    await _put("menu", id, _menu[id]!.toJson());
    _changed();
  }

  @override
  Future<void> setDishAvailable(
    AppUser by,
    String itemId,
    bool available,
  ) async {
    final m = _menu[itemId];
    if (m == null) throw const BusinessException("Dish not found.");
    _owned(by, m.businessId);
    _menu[itemId] = m.withActive(available);
    await _put("menu", itemId, _menu[itemId]!.toJson());
    _changed();
  }

  @override
  Future<void> deleteMenuItem(AppUser by, String itemId) async {
    final m = _menu[itemId];
    if (m == null) return;
    _owned(by, m.businessId);
    _menu.remove(itemId);
    await _remove("menu", itemId);
    _changed();
  }

  // ------------------------------------------------------------ bookings
  static DateTime _day(DateTime d) => dayOf(d);

  @override
  Future<int> roomsLeft(
    String roomId,
    DateTime checkIn,
    DateTime checkOut,
  ) async {
    final room = _rooms[roomId];
    if (room == null) return 0;
    final a = _day(checkIn), b = _day(checkOut);
    final taken = _bookings
        .where((x) => x.roomId == roomId && x.isActive && x.overlaps(a, b))
        .length;
    final closed = {
      for (final k in _blocks)
        if (k.roomId == roomId && k.overlaps(a, b)) k.roomNumber,
    }.length;
    return room.count - taken - closed;
  }

  ({int subtotal, int discount, int total, int commission}) _price(
    Business b,
    int subtotal,
  ) {
    final discount = (subtotal * b.discountPercent / 100).round();
    final total = subtotal - discount;
    final commission = b.deal == DealType.commission
        ? (total * b.commissionPercent / 100).round()
        : 0;
    return (
      subtotal: subtotal,
      discount: discount,
      total: total,
      commission: commission,
    );
  }

  @override
  Future<Booking> bookRoom(
    AppUser by, {
    required String roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guests,
    String note = "",
    String phone = "",
    TestCard? card,
    bool depositOnly = false,
  }) async {
    _requireTourist(by);
    final room = _rooms[roomId];
    final b = room == null ? null : _biz[room.businessId];
    if (room == null || b == null || !b.isVisible || !room.active) {
      throw const BusinessException("This room can't be booked right now.");
    }
    final inDay = _day(checkIn), outDay = _day(checkOut);
    if (inDay.isBefore(_day(DateTime.now()))) {
      throw const BusinessException("Check-in can't be in the past.");
    }
    final nights = outDay.difference(inDay).inDays;
    if (nights < 1) throw const BusinessException("Stay at least one night.");
    if (nights > 30) {
      throw const BusinessException("Book at most 30 nights at a time.");
    }
    if (guests < 1 || guests > room.maxGuests) {
      throw BusinessException("This room fits up to ${room.maxGuests} guests.");
    }
    if (await roomsLeft(roomId, inDay, outDay) < 1) {
      throw const BusinessException("Sorry, this room is full on those dates.");
    }
    final p = _price(b, room.stayPrice(inDay, nights));
    final booking = Booking(
      id: _id("BK"),
      businessId: b.id,
      businessName: b.name,
      kind: BusinessKind.hotel,
      userId: by.id,
      userName: by.name,
      roomId: room.id,
      roomName: room.name,
      start: inDay,
      end: outDay,
      guests: guests,
      subtotal: p.subtotal,
      discount: p.discount,
      total: p.total,
      commission: p.commission,
      note: note.trim(),
      createdAt: _nowMs(),
      guestPhone: phone.trim(),
      guestEmail: by.email,
    );
    // Paid in the app (test mode): the deposit or everything, before saving.
    final saved = card == null
        ? booking
        : await _charge(
            booking,
            card,
            depositOnly ? depositFor(booking.total) : booking.total,
          );
    _bookings.add(saved);
    await _putBooking(saved);
    _tellNew(by, saved);
    _changed();
    return saved;
  }

  @override
  Future<Booking> reserveTable(
    AppUser by, {
    required String businessId,
    required DateTime time,
    required int people,
    List<OrderLine> items = const [],
    String note = "",
  }) async {
    _requireTourist(by);
    final b = _biz[businessId];
    if (b == null || !b.isVisible || b.isHotel) {
      throw const BusinessException(
        "This restaurant can't take bookings right now.",
      );
    }
    if (time.isBefore(DateTime.now())) {
      throw const BusinessException("Pick a time in the future.");
    }
    if (people < 1 || people > 20) {
      throw const BusinessException("Tables are for 1 to 20 people.");
    }
    if (await tablesLeft(businessId, time) < 1) {
      throw BusinessException(
        "${b.name} is fully booked around ${time.hour}:${time.minute.toString().padLeft(2, "0")}. Try another time.",
      );
    }
    final p = _price(b, items.fold(0, (s, l) => s + l.total));
    final booking = Booking(
      id: _id("TB"),
      businessId: b.id,
      businessName: b.name,
      kind: BusinessKind.restaurant,
      userId: by.id,
      userName: by.name,
      start: time,
      guests: people,
      items: items,
      subtotal: p.subtotal,
      discount: p.discount,
      total: p.total,
      commission: p.commission,
      note: note.trim(),
      createdAt: _nowMs(),
      guestEmail: by.email,
    );
    _bookings.add(booking);
    await _putBooking(booking);
    _tellNew(by, booking);
    _changed();
    return booking;
  }

  static const _mealLength = Duration(minutes: 90);

  @override
  Future<int> tablesLeft(String businessId, DateTime time) async {
    final b = _biz[businessId];
    if (b == null) return 0;
    final taken = _bookings
        .where(
          (x) =>
              x.businessId == businessId &&
              x.kind == BusinessKind.restaurant &&
              x.type == OrderType.table &&
              x.isActive &&
              x.start.difference(time).abs() < _mealLength,
        )
        .length;
    return b.tableCount - taken;
  }

  @override
  Future<Booking> placeOrder(
    AppUser by, {
    required String businessId,
    required OrderType type,
    required Map<String, int> dishes,
    String phone = "",
    String address = "",
    String note = "",
    TestCard? card,
  }) async {
    _requireTourist(by);
    final b = _biz[businessId];
    if (b == null || !b.isVisible || b.isHotel) {
      throw const BusinessException("This restaurant can't take orders now.");
    }
    if (!b.acceptingOrders) {
      throw BusinessException(
        "${b.name} is not taking online orders right now.",
      );
    }
    if (type == OrderType.table) {
      throw const BusinessException("Use Reserve a table for a table.");
    }
    if (type == OrderType.pickup && !b.offersPickup) {
      throw const BusinessException("This restaurant doesn't do pickup.");
    }
    if (type == OrderType.delivery && !b.offersDelivery) {
      throw const BusinessException("This restaurant doesn't deliver.");
    }
    final lines = <OrderLine>[];
    for (final e in dishes.entries) {
      if (e.value <= 0) continue;
      final m = _menu[e.key];
      if (m == null || m.businessId != businessId) {
        throw const BusinessException(
          "A dish in your order is not on the menu.",
        );
      }
      if (!m.active) {
        throw BusinessException("${m.name} is sold out today.");
      }
      lines.add(OrderLine(m.name, m.price, e.value));
    }
    if (lines.isEmpty) throw const BusinessException("Add at least one dish.");
    final food = lines.fold(0, (s, l) => s + l.total);
    if (type == OrderType.delivery) {
      if (address.trim().length < 6) {
        throw const BusinessException("Enter the full delivery address.");
      }
      if (phone.trim().length < 6) {
        throw const BusinessException(
          "Enter your phone so the driver can call you.",
        );
      }
      if (food < b.minOrder) {
        throw BusinessException(
          "Delivery needs an order of at least ${egp(b.minOrder)}.",
        );
      }
    }
    final p = _price(b, food);
    final fee = type == OrderType.delivery ? b.deliveryFee : 0;
    final now = _nowMs();
    final order = Booking(
      id: _id("OR"),
      businessId: b.id,
      businessName: b.name,
      kind: BusinessKind.restaurant,
      userId: by.id,
      userName: by.name,
      start: now,
      guests: 1,
      items: lines,
      subtotal: p.subtotal,
      discount: p.discount,
      total: p.total + fee,
      commission: p.commission,
      note: note.trim(),
      createdAt: now,
      guestPhone: phone.trim(),
      guestEmail: by.email,
      type: type,
      address: address.trim(),
      deliveryFee: fee,
    );
    final saved = card == null
        ? order
        : await _charge(order, card, order.total);
    _bookings.add(saved);
    await _putBooking(saved);
    _tellNew(by, saved);
    _changed();
    return saved;
  }

  @override
  Future<Booking> acceptOrder(AppUser by, String bookingId, int minutes) async {
    if (minutes < 5 || minutes > 180) {
      throw const BusinessException("Ready time must be 5 to 180 minutes.");
    }
    final x = await setBookingStatus(by, bookingId, BookingStatus.confirmed);
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    final updated = x.copyWith(
      readyBy: _nowMs().add(Duration(minutes: minutes)),
    );
    _bookings[i] = updated;
    await _putBooking(updated);
    _changed();
    return updated;
  }

  List<Booking> _newestFirst(Iterable<Booking> x) =>
      x.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<List<Booking>> bookingsOfBusiness(String businessId) async =>
      _newestFirst(_bookings.where((b) => b.businessId == businessId));

  @override
  Future<List<Booking>> bookingsOfUser(String userId) async =>
      _newestFirst(_bookings.where((b) => b.userId == userId));

  @override
  Future<List<Booking>> allBookings() async => _newestFirst(_bookings);

  @override
  Future<Booking> setBookingStatus(
    AppUser by,
    String bookingId,
    BookingStatus s,
  ) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) throw const BusinessException("Booking not found.");
    final old = _bookings[i];
    final isGuestOwner = old.userId == by.id;
    final staff = _biz[old.businessId]?.ownerId == by.id || by.isAdmin;
    final isHotel = old.kind == BusinessKind.hotel;
    final allowed = switch ((old.status, s)) {
      (BookingStatus.pending, BookingStatus.confirmed) => staff,
      (BookingStatus.pending, BookingStatus.declined) => staff,
      (BookingStatus.confirmed, BookingStatus.checkedIn) => staff && isHotel,
      (BookingStatus.confirmed, BookingStatus.ready) => staff && old.isOrder,
      (BookingStatus.confirmed, BookingStatus.completed) => staff,
      (BookingStatus.confirmed, BookingStatus.noShow) => staff && !old.isOrder,
      (BookingStatus.ready, BookingStatus.completed) => staff,
      (BookingStatus.ready, BookingStatus.noShow) =>
        staff && old.type == OrderType.pickup,
      (BookingStatus.checkedIn, BookingStatus.completed) => staff,
      (BookingStatus.pending, BookingStatus.cancelled) => isGuestOwner || staff,
      // Once the kitchen is cooking, only the restaurant can cancel.
      (BookingStatus.confirmed, BookingStatus.cancelled) =>
        staff || (isGuestOwner && !old.isOrder),
      _ => false,
    };
    if (!allowed) {
      throw BusinessException(
        "A booking that is \"${old.status.label}\" can't be changed to \"${s.label}\".",
      );
    }
    final today = _day(DateTime.now());
    if ((s == BookingStatus.checkedIn || s == BookingStatus.noShow) &&
        today.isBefore(_day(old.start))) {
      throw BusinessException(
        "The guest arrives on ${old.start.day}/${old.start.month}. You can do this from that day.",
      );
    }
    var updated = old.withStatus(s);
    // Accepted food orders get a ready time (the kitchen can set its own).
    if (old.isOrder && s == BookingStatus.confirmed) {
      updated = updated.copyWith(
        readyBy: _nowMs().add(const Duration(minutes: 20)),
      );
    }
    // Accepting (or checking in) a hotel guest gives them a real room.
    if (isHotel &&
        old.roomNumber == null &&
        (s == BookingStatus.confirmed || s == BookingStatus.checkedIn)) {
      final free = await freeUnits(
        old.roomId!,
        old.start,
        old.end!,
        exceptBookingId: old.id,
      );
      if (free.isEmpty) {
        throw const BusinessException(
          "No free room of this type on those dates. Open a closed room or decline.",
        );
      }
      updated = updated.copyWith(roomNumber: free.first);
    }
    // Declined or cancelled: give back what was paid in the app (test mode).
    if ((s == BookingStatus.declined || s == BookingStatus.cancelled) &&
        old.amountPaid > 0 &&
        old.payStatus != PayStatus.refunded) {
      await payments.refund(old.payRef ?? "", old.amountPaid);
      updated = updated.copyWith(payStatus: PayStatus.refunded);
    }
    _bookings[i] = updated;
    await _putBooking(updated);
    _tellStatus(by, updated);
    _changed();
    return updated;
  }

  // ------------------------------------------------------------ front desk
  @override
  Future<List<String>> freeUnits(
    String roomId,
    DateTime start,
    DateTime end, {
    String? exceptBookingId,
  }) async {
    final room = _rooms[roomId];
    if (room == null) return const [];
    final a = _day(start), b = _day(end);
    final used = {
      for (final x in _bookings)
        if (x.roomId == roomId &&
            x.id != exceptBookingId &&
            x.roomNumber != null &&
            (x.status == BookingStatus.confirmed ||
                x.status == BookingStatus.checkedIn) &&
            x.overlaps(a, b))
          x.roomNumber,
      for (final k in _blocks)
        if (k.roomId == roomId && k.overlaps(a, b)) k.roomNumber,
    };
    return [
      for (final u in room.units)
        if (!used.contains(u)) u,
    ];
  }

  @override
  Future<Booking> moveBooking(
    AppUser by,
    String bookingId,
    String roomNumber,
  ) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) throw const BusinessException("Booking not found.");
    final x = _bookings[i];
    _owned(by, x.businessId);
    if (x.status != BookingStatus.confirmed &&
        x.status != BookingStatus.checkedIn) {
      throw const BusinessException("Only accepted bookings get a room.");
    }
    final free = await freeUnits(
      x.roomId!,
      x.start,
      x.end!,
      exceptBookingId: x.id,
    );
    if (!free.contains(roomNumber)) {
      throw BusinessException("Room $roomNumber is not free on those dates.");
    }
    final updated = x.copyWith(roomNumber: roomNumber);
    _bookings[i] = updated;
    await _putBooking(updated);
    _tell(
      by,
      x.userId,
      NoticeKind.booking,
      x.id,
      "Your room changed",
      "${x.businessName}: you are now in room $roomNumber · ${_dates(x)}",
    );
    _changed();
    return updated;
  }

  @override
  Future<List<RoomBlock>> blocks(String businessId) async => [
    for (final k in _blocks)
      if (_rooms[k.roomId]?.businessId == businessId) k,
  ]..sort((a, b) => a.start.compareTo(b.start));

  @override
  Future<RoomBlock> blockRoom(
    AppUser by, {
    required String roomId,
    required String roomNumber,
    required DateTime start,
    required DateTime end,
    String reason = "",
  }) async {
    final room = _rooms[roomId];
    if (room == null) throw const BusinessException("Room not found.");
    _owned(by, room.businessId);
    final a = _day(start), b = _day(end);
    if (!b.isAfter(a)) {
      throw const BusinessException("Close the room for at least one night.");
    }
    if (!room.units.contains(roomNumber)) {
      throw BusinessException("${room.name} has no room $roomNumber.");
    }
    if (!(await freeUnits(roomId, a, b)).contains(roomNumber)) {
      throw BusinessException(
        "Room $roomNumber has a guest or is already closed on those dates.",
      );
    }
    if (await roomsLeft(roomId, a, b) < 1) {
      throw const BusinessException(
        "Every room of this type is promised to guests on those dates.",
      );
    }
    final k = RoomBlock(
      id: _id("block"),
      roomId: roomId,
      roomNumber: roomNumber,
      start: a,
      end: b,
      reason: reason.trim().isEmpty ? "Closed" : reason.trim(),
    );
    _blocks.add(k);
    await _put("blocks", k.id, k.toJson());
    _changed();
    return k;
  }

  @override
  Future<void> unblockRoom(AppUser by, String blockId) async {
    final k = _blocks.where((x) => x.id == blockId).firstOrNull;
    if (k == null) return;
    _owned(by, _rooms[k.roomId]!.businessId);
    _blocks.remove(k);
    await _remove("blocks", k.id);
    _changed();
  }

  // ------------------------------------------------------------ reviews
  @override
  Future<List<Review>> reviews(String businessId) async =>
      _reviews.where((r) => r.businessId == businessId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  @override
  Future<bool> canReview(String userId, String businessId) async =>
      _bookings.any(
        (b) =>
            b.userId == userId &&
            b.businessId == businessId &&
            b.status == BookingStatus.completed,
      ) &&
      !_reviews.any((r) => r.userId == userId && r.businessId == businessId);

  @override
  Future<void> addReview(
    AppUser by,
    String businessId,
    int stars,
    String text,
  ) async {
    if (!await canReview(by.id, businessId)) {
      throw const BusinessException(
        "You can review a place once, after a completed visit.",
      );
    }
    if (stars < 1 || stars > 5) {
      throw const BusinessException("Pick 1 to 5 stars.");
    }
    _reviews.add(
      Review(businessId, by.id, by.name, stars, text.trim(), DateTime.now()),
    );
    await _put("reviews", _reviews.last.docId, _reviews.last.toJson());
    final r = _reviews.last;
    _tell(
      by,
      _biz[businessId]?.ownerId ?? "",
      NoticeKind.review,
      r.docId,
      "New review: ${"★" * stars}",
      r.text.isEmpty ? "${by.name} rated you." : "${by.name}: ${r.text}",
    );
    _changed();
  }

  @override
  Future<void> replyToReview(
    AppUser by,
    String businessId,
    String userId,
    String text,
  ) async {
    _owned(by, businessId);
    final i = _reviews.indexWhere(
      (r) => r.businessId == businessId && r.userId == userId,
    );
    if (i == -1) throw const BusinessException("Review not found.");
    final t = text.trim();
    _reviews[i] = _reviews[i].withReply(t.isEmpty ? null : t);
    await _put("reviews", _reviews[i].docId, _reviews[i].toJson());
    if (t.isNotEmpty) {
      _tell(
        by,
        userId,
        NoticeKind.review,
        _reviews[i].docId,
        "${_biz[businessId]?.name ?? "The business"} replied to your review",
        t,
      );
    }
    _changed();
  }

  // ------------------------------------------------------------ money
  Earnings _sum(Iterable<Booking> list, int fees) {
    final counted = list.where((b) => b.counts).toList();
    return Earnings(
      counted.length,
      counted.fold(0, (s, b) => s + b.total),
      counted.fold(0, (s, b) => s + b.commission),
      fees,
    );
  }

  @override
  Future<Earnings> earningsOf(String businessId) async {
    final b = _biz[businessId];
    final fee = b != null && b.isVisible && b.deal == DealType.monthlyRent
        ? b.monthlyFee
        : 0;
    return _sum(_bookings.where((x) => x.businessId == businessId), fee);
  }

  @override
  Future<Earnings> rafiqEarnings() async => _sum(
    _bookings,
    _biz.values
        .where((b) => b.isVisible && b.deal == DealType.monthlyRent)
        .fold(0, (s, b) => s + b.monthlyFee),
  );

  // ------------------------------------------------------------ payments
  /// Charges the test card; a declined card stops the booking.
  Future<Booking> _charge(Booking x, TestCard card, int amount) async {
    try {
      final r = await payments.charge(card, amount);
      return x.copyWith(
        payStatus: r.amount >= x.total ? PayStatus.paid : PayStatus.deposit,
        amountPaid: r.amount,
        payRef: r.ref,
        cardLast4: r.last4,
        cardBrand: r.brand,
      );
    } on PaymentException catch (e) {
      throw BusinessException(e.message);
    }
  }

  // ------------------------------------------------------------ notices
  /// Sends a notification without waiting (a failed one never blocks the action).
  void _tell(
    AppUser by,
    String to,
    String kind,
    String refId,
    String title,
    String body,
  ) => unawaited(
    notices.send(
      from: by.id,
      to: to,
      kind: kind,
      title: title,
      body: body,
      refId: refId,
    ),
  );

  String _dates(Booking x) {
    String d(DateTime t) => "${t.day}/${t.month}";
    String h(DateTime t) =>
        "${t.hour.toString().padLeft(2, "0")}:${t.minute.toString().padLeft(2, "0")}";
    final end = x.end;
    return end == null
        ? "${d(x.start)} ${h(x.start)}"
        : "${d(x.start)} – ${d(end)}";
  }

  /// A tourist sent a request: tell the business.
  void _tellNew(AppUser by, Booking x) {
    final (title, what) = x.kind == BusinessKind.hotel
        ? ("New booking request", "${x.roomName ?? "Room"} · ${_dates(x)}")
        : x.isOrder
        ? (
            "New food order",
            "${x.items.fold(0, (s, l) => s + l.qty)} items · ${x.total} EGP",
          )
        : ("New table request", "${x.guests} guests · ${_dates(x)}");
    _tell(
      by,
      _biz[x.businessId]?.ownerId ?? "",
      NoticeKind.booking,
      x.id,
      title,
      "${x.userName}: $what",
    );
  }

  /// A booking moved on: tell the other side.
  void _tellStatus(AppUser by, Booking x) {
    if (by.id == x.userId) {
      if (x.status == BookingStatus.cancelled) {
        _tell(
          by,
          _biz[x.businessId]?.ownerId ?? "",
          NoticeKind.booking,
          x.id,
          x.isOrder ? "Order cancelled" : "Booking cancelled",
          "${x.userName} cancelled · ${_dates(x)}",
        );
      }
      return;
    }
    final what = x.isOrder ? "order" : "booking";
    final title = switch (x.status) {
      BookingStatus.confirmed => "Your $what was accepted",
      BookingStatus.declined => "Your $what was declined",
      BookingStatus.cancelled => "Your $what was cancelled",
      BookingStatus.ready => "Your order is ready",
      BookingStatus.checkedIn => "Welcome! You're checked in",
      BookingStatus.completed => "Thanks for visiting – leave a review",
      BookingStatus.noShow => "Marked as no-show",
      BookingStatus.pending => null,
    };
    if (title == null) return;
    final room = x.roomNumber == null ? "" : " · room ${x.roomNumber}";
    final refund = x.payStatus == PayStatus.refunded
        ? " · ${x.amountPaid} EGP refunded (test)"
        : "";
    _tell(
      by,
      x.userId,
      NoticeKind.booking,
      x.id,
      title,
      "${x.businessName}$room · ${_dates(x)}$refund",
    );
  }

  // ------------------------------------------------------------ app admin
  @override
  Future<void> setStatus(
    AppUser by,
    String businessId,
    BusinessStatus s,
  ) async {
    _requireAdmin(by);
    final b = _biz[businessId];
    if (b == null) throw const BusinessException("Business not found.");
    _biz[businessId] = b.copyWith(status: s);
    await _put("businesses", businessId, _biz[businessId]!.toJson());
    _tell(
      by,
      b.ownerId,
      NoticeKind.approval,
      businessId,
      switch (s) {
        BusinessStatus.approved => "You're live on Rihla!",
        BusinessStatus.suspended => "Your listing was paused",
        BusinessStatus.pending => "Your listing is back in review",
      },
      switch (s) {
        BusinessStatus.approved =>
          "${b.name} is approved. Tourists can now find and book it.",
        _ =>
          "${b.name} is hidden from tourists for now. Contact the Rihla team for details.",
      },
    );
    _changed();
  }

  @override
  Future<void> setDeal(
    AppUser by,
    String businessId,
    DealType deal, {
    double commissionPercent = 10,
    int monthlyFee = 0,
  }) async {
    _requireAdmin(by);
    final b = _biz[businessId];
    if (b == null) throw const BusinessException("Business not found.");
    if (deal == DealType.commission &&
        (commissionPercent < 0 || commissionPercent > 50)) {
      throw const BusinessException("Commission must be between 0 and 50%.");
    }
    if (deal == DealType.monthlyRent && monthlyFee <= 0) {
      throw const BusinessException("Enter the monthly fee.");
    }
    _biz[businessId] = b.copyWith(
      deal: deal,
      commissionPercent: commissionPercent,
      monthlyFee: monthlyFee,
    );
    await _put("businesses", businessId, _biz[businessId]!.toJson());
    _tell(
      by,
      b.ownerId,
      NoticeKind.approval,
      businessId,
      "Your deal was updated",
      deal == DealType.monthlyRent
          ? "${b.name}: monthly fee of $monthlyFee EGP."
          : "${b.name}: ${commissionPercent.toStringAsFixed(0)}% commission per booking.",
    );
    _changed();
  }
}

/// The one business service the app uses.
/// The one partner service the app uses. main() connects it to Firebase.
BusinessService partners = LocalBusinessService();
