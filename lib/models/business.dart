// Partner businesses on Rihla: hotels and restaurants, their rooms and
// menus, tourists' bookings and reviews. Same shapes go to the database later.
import "models.dart";

enum BusinessKind { hotel, restaurant }

/// How Rihla earns from a partner (agreed with each one).
enum DealType {
  /// Rihla takes a percentage of every booking (like Talabat).
  commission,

  /// The partner pays a fixed monthly fee to be listed.
  monthlyRent,
}

enum BusinessStatus { pending, approved, suspended }

/// Money for a booking (TEST payments for now – no real money).
/// unpaid = pay at the hotel / cash; deposit = part paid in the app;
/// paid = all paid in the app; refunded = the app paid it back.
enum PayStatus { unpaid, deposit, paid, refunded }

/// A booking's life: pending → confirmed → (hotel) checked in or
/// (food order) ready → completed. It can also end as declined, cancelled
/// or no-show.
enum BookingStatus {
  pending,
  confirmed,
  ready,
  checkedIn,
  completed,
  noShow,
  declined,
  cancelled,
}

extension BookingStatusLabel on BookingStatus {
  String get label => switch (this) {
    BookingStatus.pending => "Waiting for reply",
    BookingStatus.confirmed => "Confirmed",
    BookingStatus.ready => "Ready",
    BookingStatus.checkedIn => "Checked in",
    BookingStatus.completed => "Completed",
    BookingStatus.noShow => "No-show",
    BookingStatus.declined => "Declined",
    BookingStatus.cancelled => "Cancelled",
  };
}

/// Restaurant: a table reservation or a food order.
enum OrderType { table, pickup, delivery }

extension OrderTypeLabel on OrderType {
  String get label => switch (this) {
    OrderType.table => "Table",
    OrderType.pickup => "Pickup",
    OrderType.delivery => "Delivery",
  };
}

/// Midnight of [d] – hotel dates are whole days.
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// [d] plus [n] calendar days (safe across daylight-saving changes).
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Formats Egyptian pounds: 1250 -> "1,250 EGP".
String egp(num v) {
  final s = v.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(",");
    b.write(s[i]);
  }
  return "$b EGP";
}

class Business {
  final String id;
  final String ownerId;
  final BusinessKind kind;
  final String name;
  final City city;
  final String area;
  final String about;
  final String phone;
  final String? imageUrl;
  final String? imageCredit;
  final String? mapUrl;
  final String? openingHours;

  /// Hotel: amenities (Wi-Fi, pool…). Restaurant: cuisine (Egyptian, seafood…).
  final List<String> tags;

  /// Rules shown to guests (check-in time, cancellation…).
  final String? policies;

  /// Offer for tourists, 0–90 %.
  final int discountPercent;

  final BusinessStatus status;
  final DealType deal;
  final double commissionPercent;
  final int monthlyFee;

  // ---- restaurants: tables and online orders
  /// How many tables the restaurant has (limits reservations at one time).
  final int tableCount;

  /// The owner can pause online orders when the kitchen is too busy.
  final bool acceptingOrders;
  final bool offersPickup;
  final bool offersDelivery;
  final int deliveryFee;

  /// Smallest food total for a delivery.
  final int minOrder;

  const Business({
    required this.id,
    required this.ownerId,
    required this.kind,
    required this.name,
    required this.city,
    required this.area,
    required this.about,
    required this.phone,
    this.imageUrl,
    this.imageCredit,
    this.mapUrl,
    this.openingHours,
    this.tags = const [],
    this.policies,
    this.discountPercent = 0,
    this.status = BusinessStatus.pending,
    this.deal = DealType.commission,
    this.commissionPercent = 10,
    this.monthlyFee = 0,
    this.tableCount = 10,
    this.acceptingOrders = true,
    this.offersPickup = true,
    this.offersDelivery = false,
    this.deliveryFee = 0,
    this.minOrder = 0,
  });

  bool get isHotel => kind == BusinessKind.hotel;

  /// Restaurant that takes pickup or delivery orders right now.
  bool get takesOrders =>
      !isHotel && acceptingOrders && (offersPickup || offersDelivery);
  bool get isVisible => status == BusinessStatus.approved;

  String get dealLabel => deal == DealType.commission
      ? "${commissionPercent.toStringAsFixed(commissionPercent % 1 == 0 ? 0 : 1)}% per booking"
      : "${egp(monthlyFee)} / month";

  Business copyWith({
    String? name,
    City? city,
    String? area,
    String? about,
    String? phone,
    String? imageUrl,
    String? imageCredit,
    String? mapUrl,
    String? openingHours,
    List<String>? tags,
    String? policies,
    int? discountPercent,
    BusinessStatus? status,
    DealType? deal,
    double? commissionPercent,
    int? monthlyFee,
    int? tableCount,
    bool? acceptingOrders,
    bool? offersPickup,
    bool? offersDelivery,
    int? deliveryFee,
    int? minOrder,
  }) => Business(
    id: id,
    ownerId: ownerId,
    kind: kind,
    name: name ?? this.name,
    city: city ?? this.city,
    area: area ?? this.area,
    about: about ?? this.about,
    phone: phone ?? this.phone,
    imageUrl: imageUrl ?? this.imageUrl,
    imageCredit: imageCredit ?? this.imageCredit,
    mapUrl: mapUrl ?? this.mapUrl,
    openingHours: openingHours ?? this.openingHours,
    tags: tags ?? this.tags,
    policies: policies ?? this.policies,
    discountPercent: discountPercent ?? this.discountPercent,
    status: status ?? this.status,
    deal: deal ?? this.deal,
    commissionPercent: commissionPercent ?? this.commissionPercent,
    monthlyFee: monthlyFee ?? this.monthlyFee,
    tableCount: tableCount ?? this.tableCount,
    acceptingOrders: acceptingOrders ?? this.acceptingOrders,
    offersPickup: offersPickup ?? this.offersPickup,
    offersDelivery: offersDelivery ?? this.offersDelivery,
    deliveryFee: deliveryFee ?? this.deliveryFee,
    minOrder: minOrder ?? this.minOrder,
  );
}

class Room {
  final String id;
  final String businessId;
  final String name;
  final String about;
  final int pricePerNight;
  final int maxGuests;

  /// How many rooms of this type the hotel has.
  final int count;
  final List<String> amenities;
  final bool active;

  /// Door numbers, e.g. ["101", "102"]. Empty means "1, 2, 3…".
  final List<String> numbers;

  /// Price for Thursday and Friday nights (Egypt's weekend), if different.
  final int? weekendPrice;

  const Room({
    required this.id,
    required this.businessId,
    required this.name,
    required this.about,
    required this.pricePerNight,
    required this.maxGuests,
    required this.count,
    this.amenities = const [],
    this.active = true,
    this.numbers = const [],
    this.weekendPrice,
  });

  /// The name of every single room of this type.
  List<String> get units =>
      numbers.isNotEmpty ? numbers : [for (var i = 1; i <= count; i++) "$i"];

  static bool isWeekendNight(DateTime night) =>
      night.weekday == DateTime.thursday || night.weekday == DateTime.friday;

  int priceFor(DateTime night) => weekendPrice != null && isWeekendNight(night)
      ? weekendPrice!
      : pricePerNight;

  /// Price of [nights] nights starting on [checkIn], before any discount.
  int stayPrice(DateTime checkIn, int nights) {
    var sum = 0;
    for (var i = 0; i < nights; i++) {
      sum += priceFor(addDays(checkIn, i));
    }
    return sum;
  }
}

/// A single room closed for some days (repairs, cleaning, owner's use…).
class RoomBlock {
  final String id;
  final String roomId;
  final String roomNumber;
  final DateTime start;

  /// First day the room is open again.
  final DateTime end;
  final String reason;
  const RoomBlock({
    required this.id,
    required this.roomId,
    required this.roomNumber,
    required this.start,
    required this.end,
    required this.reason,
  });

  bool covers(DateTime day) => !day.isBefore(start) && day.isBefore(end);
  bool overlaps(DateTime a, DateTime b) => start.isBefore(b) && end.isAfter(a);
}

class MenuItem {
  final String id;
  final String businessId;
  final String name;
  final String about;
  final int price;
  final String section;

  /// false = sold out / not served today.
  final bool active;

  /// e.g. Vegetarian, Spicy, Chef's pick.
  final List<String> tags;

  const MenuItem({
    required this.id,
    required this.businessId,
    required this.name,
    required this.about,
    required this.price,
    required this.section,
    this.active = true,
    this.tags = const [],
  });

  MenuItem withActive(bool a) => MenuItem(
    id: id,
    businessId: businessId,
    name: name,
    about: about,
    price: price,
    section: section,
    active: a,
    tags: tags,
  );
}

class OrderLine {
  final String name;
  final int price;
  final int qty;
  const OrderLine(this.name, this.price, this.qty);
  int get total => price * qty;
}

class Booking {
  final String id;
  final String businessId;
  final String businessName;
  final BusinessKind kind;
  final String userId;
  final String userName;

  /// Hotel: the room type booked.
  final String? roomId;
  final String? roomName;

  /// Hotel: check-in day. Restaurant: date and time of the table.
  final DateTime start;

  /// Hotel: check-out day.
  final DateTime? end;
  final int guests;

  /// Restaurant: dishes ordered ahead (optional).
  final List<OrderLine> items;
  final int subtotal;
  final int discount;
  final int total;

  /// Rihla's share of this booking.
  final int commission;
  final String note;
  final BookingStatus status;
  final DateTime createdAt;

  /// Hotel: the exact room given to the guest (set when the hotel accepts).
  final String? roomNumber;

  /// How the business can reach the guest.
  final String guestPhone;
  final String guestEmail;

  /// Restaurant: table, pickup or delivery.
  final OrderType type;
  final String address;

  /// Included in [total]; Rihla takes no commission on it.
  final int deliveryFee;

  /// Food order: when the kitchen promised it.
  final DateTime? readyBy;

  /// Payment in the app (test mode). Not paid = pay at the place.
  final PayStatus payStatus;
  final int amountPaid;
  final String? payRef;
  final String? cardLast4;
  final String? cardBrand;

  const Booking({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.kind,
    required this.userId,
    required this.userName,
    this.roomId,
    this.roomName,
    required this.start,
    this.end,
    required this.guests,
    this.items = const [],
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.commission,
    this.note = "",
    this.status = BookingStatus.pending,
    required this.createdAt,
    this.roomNumber,
    this.guestPhone = "",
    this.guestEmail = "",
    this.type = OrderType.table,
    this.address = "",
    this.deliveryFee = 0,
    this.readyBy,
    this.payStatus = PayStatus.unpaid,
    this.amountPaid = 0,
    this.payRef,
    this.cardLast4,
    this.cardBrand,
  });

  /// Still to pay at the hotel / to the driver / at pickup.
  int get amountDue => payStatus == PayStatus.refunded
      ? 0
      : (total - amountPaid).clamp(0, total);

  /// Money in plain words, e.g. "Deposit paid 240 EGP · 960 EGP at the hotel".
  String paymentText(String Function(int) egp) {
    final atPlace = kind == BusinessKind.hotel
        ? "at the hotel"
        : type == OrderType.delivery
        ? "to the driver (cash)"
        : type == OrderType.pickup
        ? "at pickup (cash)"
        : "at the restaurant";
    return switch (payStatus) {
      PayStatus.unpaid => "Pay ${egp(total)} $atPlace",
      PayStatus.deposit =>
        "Deposit paid ${egp(amountPaid)} · ${egp(amountDue)} $atPlace",
      PayStatus.paid => "Paid in the app ${egp(amountPaid)}",
      PayStatus.refunded => "Refunded ${egp(amountPaid)}",
    };
  }

  /// A pickup or delivery food order (not a table, not a hotel room).
  bool get isOrder =>
      kind == BusinessKind.restaurant && type != OrderType.table;

  /// Status in the words a tourist or a cook would use.
  String get statusText => switch (status) {
    BookingStatus.confirmed when isOrder => "Preparing",
    BookingStatus.ready when type == OrderType.delivery => "On the way",
    BookingStatus.ready => "Ready for pickup",
    BookingStatus.completed when type == OrderType.delivery => "Delivered",
    BookingStatus.completed when type == OrderType.pickup => "Picked up",
    _ => status.label,
  };

  int get nights => end == null ? 0 : end!.difference(start).inDays;

  /// What the partner keeps after Rihla's commission.
  int get partnerGets => total - commission;

  /// Money counts once the partner has accepted the booking.
  bool get counts =>
      status == BookingStatus.confirmed ||
      status == BookingStatus.ready ||
      status == BookingStatus.checkedIn ||
      status == BookingStatus.completed;

  /// Still holding a room (or table): waiting, accepted or guest inside.
  bool get isActive =>
      status == BookingStatus.pending ||
      status == BookingStatus.confirmed ||
      status == BookingStatus.ready ||
      status == BookingStatus.checkedIn;

  /// Hotel: is the guest staying on the night of [day]?
  bool staysOn(DateTime day) =>
      end != null && !day.isBefore(start) && day.isBefore(end!);

  bool overlaps(DateTime a, DateTime b) =>
      end != null && start.isBefore(b) && end!.isAfter(a);

  Booking withStatus(BookingStatus s) => copyWith(status: s);

  Booking copyWith({
    BookingStatus? status,
    String? roomNumber,
    DateTime? readyBy,
    PayStatus? payStatus,
    int? amountPaid,
    String? payRef,
    String? cardLast4,
    String? cardBrand,
  }) => Booking(
    id: id,
    businessId: businessId,
    businessName: businessName,
    kind: kind,
    userId: userId,
    userName: userName,
    roomId: roomId,
    roomName: roomName,
    start: start,
    end: end,
    guests: guests,
    items: items,
    subtotal: subtotal,
    discount: discount,
    total: total,
    commission: commission,
    note: note,
    status: status ?? this.status,
    createdAt: createdAt,
    roomNumber: roomNumber ?? this.roomNumber,
    guestPhone: guestPhone,
    guestEmail: guestEmail,
    type: type,
    address: address,
    deliveryFee: deliveryFee,
    readyBy: readyBy ?? this.readyBy,
    payStatus: payStatus ?? this.payStatus,
    amountPaid: amountPaid ?? this.amountPaid,
    payRef: payRef ?? this.payRef,
    cardLast4: cardLast4 ?? this.cardLast4,
    cardBrand: cardBrand ?? this.cardBrand,
  );
}

class Review {
  final String businessId;
  final String userId;
  final String userName;
  final int stars;
  final String text;
  final DateTime date;

  /// The business's public answer, if any.
  final String? reply;
  const Review(
    this.businessId,
    this.userId,
    this.userName,
    this.stars,
    this.text,
    this.date, {
    this.reply,
  });

  Review withReply(String? r) =>
      Review(businessId, userId, userName, stars, text, date, reply: r);
}

/// Money summary for a partner or for the whole app.
class Earnings {
  final int bookings;
  final int sales;
  final int commission;
  final int monthlyFees;
  const Earnings(this.bookings, this.sales, this.commission, this.monthlyFees);

  int get partnerNet => sales - commission;

  /// What Rihla earns: commissions + monthly rents.
  int get rafiqIncome => commission + monthlyFees;
}
