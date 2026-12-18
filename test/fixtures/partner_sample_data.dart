import "package:travel_guide/models/business.dart";
import "package:travel_guide/models/models.dart";
import "package:travel_guide/services/business_service.dart";

/// Creates independent sample business data for each test.
LocalBusinessService sampleService() {
  final today = dayOf(DateTime.now());

  const businesses = [
    Business(
      id: "hotel-cairo-courtyard",
      ownerId: "u-hotel",
      kind: BusinessKind.hotel,
      name: "Khan Courtyard",
      city: City.cairo,
      area: "Old Cairo",
      about: "Sample hotel",
      phone: "123",
      status: BusinessStatus.approved,
      discountPercent: 10,
      commissionPercent: 12,
    ),
    Business(
      id: "hotel-luxor-palms",
      ownerId: "u-luxor",
      kind: BusinessKind.hotel,
      name: "Luxor Palms",
      city: City.luxor,
      area: "Luxor",
      about: "Sample lodge",
      phone: "123",
      status: BusinessStatus.approved,
      deal: DealType.monthlyRent,
      monthlyFee: 3000,
    ),
    Business(
      id: "hotel-pending-view",
      ownerId: "u-pending",
      kind: BusinessKind.hotel,
      name: "Pending Hotel",
      city: City.cairo,
      area: "Cairo",
      about: "Awaiting approval",
      phone: "123",
      status: BusinessStatus.pending,
    ),
    Business(
      id: "rest-cairo-koshary",
      ownerId: "u-restaurant",
      kind: BusinessKind.restaurant,
      name: "Cairo Koshary",
      city: City.cairo,
      area: "Downtown",
      about: "Egyptian food",
      phone: "123",
      status: BusinessStatus.approved,
      commissionPercent: 8,
      tableCount: 10,
      offersPickup: true,
      offersDelivery: true,
      deliveryFee: 25,
      minOrder: 100,
    ),
    Business(
      id: "rest-nubian-kitchen",
      ownerId: "u-nubian",
      kind: BusinessKind.restaurant,
      name: "Nubian Kitchen",
      city: City.aswan,
      area: "Aswan",
      about: "Nubian food",
      phone: "123",
      status: BusinessStatus.approved,
      deal: DealType.monthlyRent,
      monthlyFee: 1500,
    ),
  ];

  const rooms = [
    Room(
      id: "room-cc-1",
      businessId: "hotel-cairo-courtyard",
      name: "Standard double",
      about: "Double room",
      pricePerNight: 1800,
      maxGuests: 2,
      count: 4,
      numbers: ["101", "102", "103", "104"],
    ),
    Room(
      id: "room-cc-2",
      businessId: "hotel-cairo-courtyard",
      name: "Mashrabiya suite",
      about: "Hotel suite",
      pricePerNight: 3200,
      weekendPrice: 3600,
      maxGuests: 2,
      count: 2,
      numbers: ["201", "202"],
    ),
    Room(
      id: "room-cc-3",
      businessId: "hotel-cairo-courtyard",
      name: "Family room",
      about: "Family accommodation",
      pricePerNight: 2500,
      maxGuests: 4,
      count: 1,
      numbers: ["301"],
    ),
    Room(
      id: "room-pv-1",
      businessId: "hotel-pending-view",
      name: "Standard room",
      about: "Pending hotel room",
      pricePerNight: 1000,
      maxGuests: 2,
      count: 1,
    ),
  ];

  const menu = [
    MenuItem(
      id: "dish-k-1",
      businessId: "rest-cairo-koshary",
      name: "Koshary - large",
      about: "Large serving",
      price: 75,
      section: "Main dishes",
    ),
    MenuItem(
      id: "dish-k-3",
      businessId: "rest-cairo-koshary",
      name: "Koshary - regular",
      about: "Regular serving",
      price: 60,
      section: "Main dishes",
    ),
    MenuItem(
      id: "dish-k-5",
      businessId: "rest-cairo-koshary",
      name: "Dessert",
      about: "Sample dessert",
      price: 30,
      section: "Desserts",
    ),
  ];

  final bookings = [
    Booking(
      id: "BK-sample-3",
      businessId: "hotel-cairo-courtyard",
      businessName: "Khan Courtyard",
      kind: BusinessKind.hotel,
      userId: "u-sample-guest4",
      userName: "Omar",
      roomId: "room-cc-1",
      roomName: "Standard double",
      roomNumber: "102",
      start: today,
      end: addDays(today, 1),
      guests: 1,
      subtotal: 1800,
      discount: 180,
      total: 1620,
      commission: 194,
      status: BookingStatus.confirmed,
      createdAt: addDays(today, -3),
    ),
    Booking(
      id: "BK-sample-4",
      businessId: "hotel-cairo-courtyard",
      businessName: "Khan Courtyard",
      kind: BusinessKind.hotel,
      userId: "u-sample-guest5",
      userName: "Emma",
      roomId: "room-cc-2",
      roomName: "Mashrabiya suite",
      roomNumber: "201",
      start: addDays(today, -1),
      end: addDays(today, 1),
      guests: 1,
      subtotal: 6400,
      discount: 640,
      total: 5760,
      commission: 691,
      status: BookingStatus.checkedIn,
      createdAt: addDays(today, -5),
    ),
  ];

  final reviews = [
    Review(
      "hotel-cairo-courtyard",
      "u-sample-guest",
      "Sophie",
      5,
      "Excellent stay!",
      addDays(today, -5),
    ),
  ];

  final blocks = [
    RoomBlock(
      id: "block-sample-1",
      roomId: "room-cc-1",
      roomNumber: "104",
      start: today,
      end: addDays(today, 1),
      reason: "Painting",
    ),
  ];

  return LocalBusinessService(
    businesses: businesses,
    rooms: rooms,
    menu: menu,
    bookings: bookings,
    reviews: reviews,
    blocks: blocks,
  );
}
