// How partner data is saved in the database (Firestore) and read back.
// Dates are saved as ISO text ("2026-12-11T19:00:00.000").
import "business.dart";
import "models.dart";

T _enum<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.where((v) => v.name == name).firstOrNull ?? fallback;

DateTime _date(Object? v) => DateTime.parse(v as String);
DateTime? _dateOrNull(Object? v) => v == null ? null : _date(v);
List<String> _strings(Object? v) =>
    v == null ? const [] : [for (final s in v as List) s as String];
int _int(Object? v, [int fallback = 0]) => (v as num?)?.toInt() ?? fallback;

extension BusinessJson on Business {
  Map<String, dynamic> toJson() => {
    "id": id,
    "ownerId": ownerId,
    "kind": kind.name,
    "name": name,
    "city": city.name,
    "area": area,
    "about": about,
    "phone": phone,
    "imageUrl": imageUrl,
    "imageCredit": imageCredit,
    "mapUrl": mapUrl,
    "openingHours": openingHours,
    "tags": tags,
    "policies": policies,
    "discountPercent": discountPercent,
    "status": status.name,
    "deal": deal.name,
    "commissionPercent": commissionPercent,
    "monthlyFee": monthlyFee,
    "tableCount": tableCount,
    "acceptingOrders": acceptingOrders,
    "offersPickup": offersPickup,
    "offersDelivery": offersDelivery,
    "deliveryFee": deliveryFee,
    "minOrder": minOrder,
  };
}

Business businessFromJson(Map<String, dynamic> j) => Business(
  id: j["id"] as String,
  ownerId: j["ownerId"] as String,
  kind: _enum(BusinessKind.values, j["kind"], BusinessKind.hotel),
  name: j["name"] as String? ?? "",
  city: _enum(City.values, j["city"], City.cairo),
  area: j["area"] as String? ?? "",
  about: j["about"] as String? ?? "",
  phone: j["phone"] as String? ?? "",
  imageUrl: j["imageUrl"] as String?,
  imageCredit: j["imageCredit"] as String?,
  mapUrl: j["mapUrl"] as String?,
  openingHours: j["openingHours"] as String?,
  tags: _strings(j["tags"]),
  policies: j["policies"] as String?,
  discountPercent: _int(j["discountPercent"]),
  status: _enum(BusinessStatus.values, j["status"], BusinessStatus.pending),
  deal: _enum(DealType.values, j["deal"], DealType.commission),
  commissionPercent: (j["commissionPercent"] as num?)?.toDouble() ?? 10,
  monthlyFee: _int(j["monthlyFee"]),
  tableCount: _int(j["tableCount"], 10),
  acceptingOrders: j["acceptingOrders"] as bool? ?? true,
  offersPickup: j["offersPickup"] as bool? ?? true,
  offersDelivery: j["offersDelivery"] as bool? ?? false,
  deliveryFee: _int(j["deliveryFee"]),
  minOrder: _int(j["minOrder"]),
);

extension RoomJson on Room {
  Map<String, dynamic> toJson() => {
    "id": id,
    "businessId": businessId,
    "name": name,
    "about": about,
    "pricePerNight": pricePerNight,
    "maxGuests": maxGuests,
    "count": count,
    "amenities": amenities,
    "active": active,
    "numbers": numbers,
    "weekendPrice": weekendPrice,
  };
}

Room roomFromJson(Map<String, dynamic> j) => Room(
  id: j["id"] as String,
  businessId: j["businessId"] as String,
  name: j["name"] as String? ?? "",
  about: j["about"] as String? ?? "",
  pricePerNight: _int(j["pricePerNight"]),
  maxGuests: _int(j["maxGuests"], 2),
  count: _int(j["count"], 1),
  amenities: _strings(j["amenities"]),
  active: j["active"] as bool? ?? true,
  numbers: _strings(j["numbers"]),
  weekendPrice: (j["weekendPrice"] as num?)?.toInt(),
);

extension RoomBlockJson on RoomBlock {
  Map<String, dynamic> toJson() => {
    "id": id,
    "roomId": roomId,
    "roomNumber": roomNumber,
    "start": start.toIso8601String(),
    "end": end.toIso8601String(),
    "reason": reason,
  };
}

RoomBlock roomBlockFromJson(Map<String, dynamic> j) => RoomBlock(
  id: j["id"] as String,
  roomId: j["roomId"] as String,
  roomNumber: j["roomNumber"] as String,
  start: _date(j["start"]),
  end: _date(j["end"]),
  reason: j["reason"] as String? ?? "",
);

extension MenuItemJson on MenuItem {
  Map<String, dynamic> toJson() => {
    "id": id,
    "businessId": businessId,
    "name": name,
    "about": about,
    "price": price,
    "section": section,
    "active": active,
    "tags": tags,
  };
}

MenuItem menuItemFromJson(Map<String, dynamic> j) => MenuItem(
  id: j["id"] as String,
  businessId: j["businessId"] as String,
  name: j["name"] as String? ?? "",
  about: j["about"] as String? ?? "",
  price: _int(j["price"]),
  section: j["section"] as String? ?? "Main dishes",
  active: j["active"] as bool? ?? true,
  tags: _strings(j["tags"]),
);

extension BookingJson on Booking {
  Map<String, dynamic> toJson() => {
    "id": id,
    "businessId": businessId,
    "businessName": businessName,
    "kind": kind.name,
    "userId": userId,
    "userName": userName,
    "roomId": roomId,
    "roomName": roomName,
    "start": start.toIso8601String(),
    "end": end?.toIso8601String(),
    "guests": guests,
    "items": [
      for (final l in items) {"name": l.name, "price": l.price, "qty": l.qty},
    ],
    "subtotal": subtotal,
    "discount": discount,
    "total": total,
    "commission": commission,
    "note": note,
    "status": status.name,
    "createdAt": createdAt.toIso8601String(),
    "roomNumber": roomNumber,
    "guestPhone": guestPhone,
    "guestEmail": guestEmail,
    "type": type.name,
    "address": address,
    "deliveryFee": deliveryFee,
    "readyBy": readyBy?.toIso8601String(),
    "payStatus": payStatus.name,
    "amountPaid": amountPaid,
    "payRef": payRef,
    "cardLast4": cardLast4,
    "cardBrand": cardBrand,
  };

  /// What everyone may see, so tourists can tell which rooms and tables are
  /// taken: no name, phone, email, address, dishes or prices.
  Map<String, dynamic> toBusyJson() => {
    "id": id,
    "businessId": businessId,
    "kind": kind.name,
    "roomId": roomId,
    "roomNumber": roomNumber,
    "start": start.toIso8601String(),
    "end": end?.toIso8601String(),
    "status": status.name,
    "type": type.name,
  };
}

Booking bookingFromJson(Map<String, dynamic> j) => Booking(
  id: j["id"] as String,
  businessId: j["businessId"] as String,
  businessName: j["businessName"] as String? ?? "",
  kind: _enum(BusinessKind.values, j["kind"], BusinessKind.hotel),
  userId: j["userId"] as String? ?? "",
  userName: j["userName"] as String? ?? "",
  roomId: j["roomId"] as String?,
  roomName: j["roomName"] as String?,
  start: _date(j["start"]),
  end: _dateOrNull(j["end"]),
  guests: _int(j["guests"], 1),
  items: [
    for (final l in (j["items"] as List?) ?? const [])
      OrderLine(
        (l as Map)["name"] as String,
        _int(l["price"]),
        _int(l["qty"], 1),
      ),
  ],
  subtotal: _int(j["subtotal"]),
  discount: _int(j["discount"]),
  total: _int(j["total"]),
  commission: _int(j["commission"]),
  note: j["note"] as String? ?? "",
  status: _enum(BookingStatus.values, j["status"], BookingStatus.pending),
  createdAt: j["createdAt"] == null ? _date(j["start"]) : _date(j["createdAt"]),
  roomNumber: j["roomNumber"] as String?,
  guestPhone: j["guestPhone"] as String? ?? "",
  guestEmail: j["guestEmail"] as String? ?? "",
  type: _enum(OrderType.values, j["type"], OrderType.table),
  address: j["address"] as String? ?? "",
  deliveryFee: _int(j["deliveryFee"]),
  readyBy: _dateOrNull(j["readyBy"]),
  payStatus: _enum(PayStatus.values, j["payStatus"], PayStatus.unpaid),
  amountPaid: _int(j["amountPaid"]),
  payRef: j["payRef"] as String?,
  cardLast4: j["cardLast4"] as String?,
  cardBrand: j["cardBrand"] as String?,
);

extension ReviewJson on Review {
  /// One review per tourist per place.
  String get docId => "${businessId}_$userId";

  Map<String, dynamic> toJson() => {
    "businessId": businessId,
    "userId": userId,
    "userName": userName,
    "stars": stars,
    "text": text,
    "date": date.toIso8601String(),
    "reply": reply,
  };
}

Review reviewFromJson(Map<String, dynamic> j) => Review(
  j["businessId"] as String,
  j["userId"] as String,
  j["userName"] as String? ?? "",
  _int(j["stars"], 5),
  j["text"] as String? ?? "",
  _date(j["date"]),
  reply: j["reply"] as String?,
);
