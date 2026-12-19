// BACKEND – partners, bookings, commission, reviews and the phrase checker.
import "package:flutter_test/flutter_test.dart";

import "../fixtures/sample_data.dart";
import "../fixtures/partner_sample_data.dart";

import "package:travel_guide/data/home_content.dart";
import "package:travel_guide/data/repository.dart";
import "package:travel_guide/models/business.dart";
import "package:travel_guide/models/models.dart";
import "package:travel_guide/services/auth_service.dart";
import "package:travel_guide/services/business_service.dart";
import "package:travel_guide/Utils/arabic_match.dart";

const tourist = AppUser(id: "t1", name: "Tom", email: "t@x.co");
const guest = AppUser(id: "guest", name: "Traveler", email: "", isGuest: true);
const admin = AppUser(
  id: "u-admin",
  name: "Admin",
  email: "a@x.co",
  role: UserRole.admin,
);
const hotelOwner = AppUser(
  id: "u-hotel",
  name: "Karim",
  email: "h@x.co",
  role: UserRole.hotelOwner,
);
const newOwner = AppUser(
  id: "u-new",
  name: "Nadia",
  email: "n@x.co",
  role: UserRole.restaurantOwner,
);

DateTime inDays(int d) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day).add(Duration(days: d));
}

void main() {
  group("partners", () {
    test("tourists only see approved businesses", () async {
      final s = sampleService();
      final visible = await s.businesses();
      expect(visible.every((b) => b.isVisible), isTrue);
      expect(
        (await s.businesses(includeHidden: true)).length,
        greaterThan(visible.length),
      );
    });

    test(
      "a new partner's business waits for approval, then goes live",
      () async {
        final s = sampleService();
        final b = await s.saveBusiness(
          newOwner,
          const Business(
            id: "",
            ownerId: "",
            kind: BusinessKind.restaurant,
            name: "Fish Market",
            city: City.alexandria,
            area: "Corniche",
            about: "Seafood",
            phone: "123",
          ),
        );
        expect(b.status, BusinessStatus.pending);
        expect(b.ownerId, "u-new");
        expect(
          () => s.setStatus(newOwner, b.id, BusinessStatus.approved),
          throwsA(isA<BusinessException>()),
        );
        await s.setStatus(admin, b.id, BusinessStatus.approved);
        expect((await s.business(b.id))!.isVisible, isTrue);
      },
    );

    test(
      "a partner can't change their own deal or someone else's business",
      () async {
        final s = sampleService();
        final mine = (await s.businessOf("u-hotel"))!;
        await s.saveBusiness(
          hotelOwner,
          mine.copyWith(commissionPercent: 0, about: "New text"),
        );
        final after = (await s.business(mine.id))!;
        expect(after.about, "New text");
        expect(after.commissionPercent, mine.commissionPercent);
        final other = (await s.business("hotel-luxor-palms"))!;
        expect(
          () => s.saveBusiness(hotelOwner, other.copyWith(name: "X")),
          throwsA(isA<BusinessException>()),
        );
      },
    );

    test("admin sets a monthly rent deal", () async {
      final s = sampleService();
      await s.setDeal(
        admin,
        "hotel-cairo-courtyard",
        DealType.monthlyRent,
        monthlyFee: 2500,
      );
      expect(
        (await s.business("hotel-cairo-courtyard"))!.dealLabel,
        "2,500 EGP / month",
      );
      expect(
        () => s.setDeal(
          admin,
          "hotel-cairo-courtyard",
          DealType.commission,
          commissionPercent: 80,
        ),
        throwsA(isA<BusinessException>()),
      );
    });
  });

  group("bookings", () {
    test("room booking: price, discount and commission", () async {
      final s = sampleService();
      // Khan Courtyard: 10% off, 12% commission. Standard double 1,800 / night.
      final b = await s.bookRoom(
        tourist,
        roomId: "room-cc-1",
        checkIn: inDays(30),
        checkOut: inDays(32),
        guests: 2,
      );
      expect(b.nights, 2);
      expect(b.subtotal, 3600);
      expect(b.discount, 360);
      expect(b.total, 3240);
      expect(b.commission, 389);
      expect(b.partnerGets, 3240 - 389);
      expect(b.status, BookingStatus.pending);
    });

    test("can't overbook, book in the past, or exceed max guests", () async {
      final s = sampleService();
      // Family room: only 1 room of this type.
      await s.bookRoom(
        tourist,
        roomId: "room-cc-3",
        checkIn: inDays(40),
        checkOut: inDays(42),
        guests: 4,
      );
      expect(
        () => s.bookRoom(
          tourist,
          roomId: "room-cc-3",
          checkIn: inDays(41),
          checkOut: inDays(43),
          guests: 2,
        ),
        throwsA(isA<BusinessException>()),
      );
      expect(
        () => s.bookRoom(
          tourist,
          roomId: "room-cc-1",
          checkIn: inDays(-2),
          checkOut: inDays(1),
          guests: 1,
        ),
        throwsA(isA<BusinessException>()),
      );
      expect(
        () => s.bookRoom(
          tourist,
          roomId: "room-cc-1",
          checkIn: inDays(5),
          checkOut: inDays(6),
          guests: 3,
        ),
        throwsA(isA<BusinessException>()),
      );
      expect(
        () => s.bookRoom(
          guest,
          roomId: "room-cc-1",
          checkIn: inDays(5),
          checkOut: inDays(6),
          guests: 1,
        ),
        throwsA(isA<BusinessException>()),
      );
    });

    test("a pending hotel (not live) can't be booked", () {
      final s = sampleService();
      expect(
        () => s.bookRoom(
          tourist,
          roomId: "room-pv-1",
          checkIn: inDays(5),
          checkOut: inDays(6),
          guests: 1,
        ),
        throwsA(isA<BusinessException>()),
      );
    });

    test("table reservation with a pre-order", () async {
      final s = sampleService();
      final b = await s.reserveTable(
        tourist,
        businessId: "rest-cairo-koshary",
        time: inDays(3).add(const Duration(hours: 20)),
        people: 2,
        items: const [OrderLine("Koshary – large", 75, 2)],
      );
      expect(b.total, 150);
      expect(b.commission, 12); // 8%
    });

    test(
      "status flow: partner accepts and completes, tourist can cancel",
      () async {
        final s = sampleService();
        final b = await s.bookRoom(
          tourist,
          roomId: "room-cc-1",
          checkIn: inDays(50),
          checkOut: inDays(51),
          guests: 1,
        );
        expect(
          () => s.setBookingStatus(tourist, b.id, BookingStatus.confirmed),
          throwsA(isA<BusinessException>()),
        );
        await s.setBookingStatus(hotelOwner, b.id, BookingStatus.confirmed);
        await s.setBookingStatus(hotelOwner, b.id, BookingStatus.completed);
        expect(
          () => s.setBookingStatus(tourist, b.id, BookingStatus.cancelled),
          throwsA(isA<BusinessException>()),
        );
        final c = await s.bookRoom(
          tourist,
          roomId: "room-cc-1",
          checkIn: inDays(60),
          checkOut: inDays(61),
          guests: 1,
        );
        expect(
          (await s.setBookingStatus(
            tourist,
            c.id,
            BookingStatus.cancelled,
          )).status,
          BookingStatus.cancelled,
        );
      },
    );

    test(
      "money: only accepted bookings count; Rihla gets commission + rents",
      () async {
        final s = sampleService();
        final before = await s.earningsOf("hotel-cairo-courtyard");
        final b = await s.bookRoom(
          tourist,
          roomId: "room-cc-1",
          checkIn: inDays(70),
          checkOut: inDays(71),
          guests: 1,
        );
        expect(
          (await s.earningsOf("hotel-cairo-courtyard")).sales,
          before.sales,
        );
        await s.setBookingStatus(hotelOwner, b.id, BookingStatus.confirmed);
        final after = await s.earningsOf("hotel-cairo-courtyard");
        expect(after.sales, before.sales + b.total);
        expect(after.commission, before.commission + b.commission);
        final rafiq = await s.rafiqEarnings();
        expect(rafiq.monthlyFees, 3000 + 1500); // Luxor lodge + Nubian Kitchen
        expect(rafiq.rafiqIncome, rafiq.commission + rafiq.monthlyFees);
      },
    );
  });

  group("hotel front desk", () {
    test("accepting gives each guest a real room", () async {
      final s = sampleService();
      final a = await s.bookRoom(
        tourist,
        roomId: "room-cc-1",
        checkIn: inDays(100),
        checkOut: inDays(102),
        guests: 1,
      );
      final b = await s.bookRoom(
        tourist,
        roomId: "room-cc-1",
        checkIn: inDays(101),
        checkOut: inDays(103),
        guests: 1,
      );
      expect(a.roomNumber, isNull, reason: "no room until the hotel accepts");
      final a2 = await s.setBookingStatus(
        hotelOwner,
        a.id,
        BookingStatus.confirmed,
      );
      final b2 = await s.setBookingStatus(
        hotelOwner,
        b.id,
        BookingStatus.confirmed,
      );
      expect(a2.roomNumber, "101");
      expect(b2.roomNumber, "102");
      expect(await s.freeUnits("room-cc-1", inDays(101), inDays(102)), [
        "103",
        "104",
      ]);
    });

    test("check in and no-show only from the arrival day", () async {
      final s = sampleService();
      final later = await s.bookRoom(
        tourist,
        roomId: "room-cc-1",
        checkIn: inDays(20),
        checkOut: inDays(21),
        guests: 1,
      );
      await s.setBookingStatus(hotelOwner, later.id, BookingStatus.confirmed);
      for (final st in [BookingStatus.checkedIn, BookingStatus.noShow]) {
        expect(
          () => s.setBookingStatus(hotelOwner, later.id, st),
          throwsA(isA<BusinessException>()),
        );
      }
      // Omar arrives today (sample data) in room 102.
      final inside = await s.setBookingStatus(
        hotelOwner,
        "BK-sample-3",
        BookingStatus.checkedIn,
      );
      expect(inside.status, BookingStatus.checkedIn);
      expect(inside.roomNumber, "102");
      expect(inside.counts, isTrue);
      final out = await s.setBookingStatus(
        hotelOwner,
        "BK-sample-3",
        BookingStatus.completed,
      );
      expect(out.status, BookingStatus.completed);
    });

    test("a guest can't cancel once checked in", () {
      final s = sampleService();
      const emma = AppUser(
        id: "u-sample-guest5",
        name: "Emma",
        email: "e@x.co",
      );
      expect(
        () => s.setBookingStatus(emma, "BK-sample-4", BookingStatus.cancelled),
        throwsA(isA<BusinessException>()),
      );
    });

    test("closing a room takes it off sale, opening gives it back", () async {
      final s = sampleService();
      // Tonight: 4 standard doubles, Omar in 102, 104 closed for painting.
      expect(await s.roomsLeft("room-cc-1", inDays(0), inDays(1)), 2);
      final k = await s.blockRoom(
        hotelOwner,
        roomId: "room-cc-1",
        roomNumber: "101",
        start: inDays(0),
        end: inDays(1),
        reason: "Leak",
      );
      expect(await s.roomsLeft("room-cc-1", inDays(0), inDays(1)), 1);
      expect(
        () => s.blockRoom(
          hotelOwner,
          roomId: "room-cc-1",
          roomNumber: "102",
          start: inDays(0),
          end: inDays(1),
        ),
        throwsA(isA<BusinessException>()),
        reason: "room 102 has a guest",
      );
      expect(
        () => s.blockRoom(
          tourist,
          roomId: "room-cc-1",
          roomNumber: "103",
          start: inDays(0),
          end: inDays(1),
        ),
        throwsA(isA<BusinessException>()),
      );
      await s.unblockRoom(hotelOwner, k.id);
      expect(await s.roomsLeft("room-cc-1", inDays(0), inDays(1)), 2);

      // A closed room is skipped when a new guest is accepted.
      await s.blockRoom(
        hotelOwner,
        roomId: "room-cc-1",
        roomNumber: "101",
        start: inDays(110),
        end: inDays(112),
      );
      final b = await s.bookRoom(
        tourist,
        roomId: "room-cc-1",
        checkIn: inDays(110),
        checkOut: inDays(111),
        guests: 1,
      );
      final ok = await s.setBookingStatus(
        hotelOwner,
        b.id,
        BookingStatus.confirmed,
      );
      expect(ok.roomNumber, "102");
    });

    test("moving a guest only to a free room", () async {
      final s = sampleService();
      final moved = await s.moveBooking(hotelOwner, "BK-sample-3", "103");
      expect(moved.roomNumber, "103");
      expect(
        () => s.moveBooking(hotelOwner, "BK-sample-3", "104"),
        throwsA(isA<BusinessException>()),
        reason: "104 is closed for painting",
      );
    });

    test("weekend nights use the weekend price", () async {
      final s = sampleService();
      var wed = inDays(14);
      while (wed.weekday != DateTime.wednesday) {
        wed = wed.add(const Duration(days: 1));
      }
      // Mashrabiya suite: 3,200 a night, 3,600 on Thursday and Friday.
      final b = await s.bookRoom(
        tourist,
        roomId: "room-cc-2",
        checkIn: wed,
        checkOut: addDays(wed, 3),
        guests: 2,
      );
      expect(b.subtotal, 3200 + 3600 + 3600);
    });

    test("room numbers set the count and must be unique", () async {
      final s = sampleService();
      await s.saveRoom(
        hotelOwner,
        const Room(
          id: "",
          businessId: "hotel-cairo-courtyard",
          name: "Roof room",
          about: "",
          pricePerNight: 1500,
          maxGuests: 2,
          count: 1,
          numbers: ["401", "402", "403"],
        ),
      );
      final r = (await s.rooms("hotel-cairo-courtyard"))
          .firstWhere((r) => r.name == "Roof room");
      expect(r.count, 3);
      expect(
        () => s.saveRoom(
          hotelOwner,
          const Room(
            id: "",
            businessId: "hotel-cairo-courtyard",
            name: "Twin",
            about: "",
            pricePerNight: 1500,
            maxGuests: 2,
            count: 2,
            numbers: ["501", "501"],
          ),
        ),
        throwsA(isA<BusinessException>()),
      );
    });

    test("the owner can answer a review, others can't", () async {
      final s = sampleService();
      await s.replyToReview(
        hotelOwner,
        "hotel-cairo-courtyard",
        "u-sample-guest",
        "Thank you, Sophie!",
      );
      final r = (await s.reviews("hotel-cairo-courtyard")).first;
      expect(r.reply, "Thank you, Sophie!");
      expect(
        () => s.replyToReview(
          tourist,
          "hotel-cairo-courtyard",
          "u-sample-guest",
          "Hi",
        ),
        throwsA(isA<BusinessException>()),
      );
    });
  });

  group("restaurant kitchen", () {
    const chef = AppUser(
      id: "u-restaurant",
      name: "Hany",
      email: "r@x.co",
      role: UserRole.restaurantOwner,
    );
    const shop = "rest-cairo-koshary";

    test("pickup order: accept, ready, picked up", () async {
      final s = sampleService();
      final b = (await s.business(shop))!;
      final x = await s.placeOrder(
        tourist,
        businessId: shop,
        type: OrderType.pickup,
        dishes: {"dish-k-1": 2, "dish-k-5": 1},
      );
      expect(x.id, startsWith("OR"));
      expect(x.status, BookingStatus.pending);
      expect(x.subtotal, 180);
      expect(x.total, 180 - (180 * b.discountPercent / 100).round());
      expect(x.deliveryFee, 0);

      expect(
        () => s.acceptOrder(chef, x.id, 2),
        throwsA(isA<BusinessException>()),
      );
      expect(
        () => s.acceptOrder(tourist, x.id, 20),
        throwsA(isA<BusinessException>()),
      );
      final a = await s.acceptOrder(chef, x.id, 20);
      expect(a.status, BookingStatus.confirmed);
      expect(a.statusText, "Preparing");
      expect(
        a.readyBy!.difference(DateTime.now()).inMinutes,
        inInclusiveRange(18, 20),
      );

      // Cooking started: the tourist can't cancel any more.
      expect(
        () => s.setBookingStatus(tourist, x.id, BookingStatus.cancelled),
        throwsA(isA<BusinessException>()),
      );
      final r = await s.setBookingStatus(chef, x.id, BookingStatus.ready);
      expect(r.statusText, "Ready for pickup");
      final d = await s.setBookingStatus(chef, x.id, BookingStatus.completed);
      expect(d.statusText, "Picked up");
    });

    test(
      "delivery needs address, phone and the minimum; fee not commissioned",
      () async {
        final s = sampleService();
        final b = (await s.business(shop))!;
        Future<Booking> order(
          Map<String, int> d, {
          String phone = "+20 100 1234",
          String address = "Zamalek, 5 Main St",
        }) => s.placeOrder(
          tourist,
          businessId: shop,
          type: OrderType.delivery,
          dishes: d,
          phone: phone,
          address: address,
        );
        await expectLater(
          order({"dish-k-1": 2}, address: ""),
          throwsA(isA<BusinessException>()),
        );
        await expectLater(
          order({"dish-k-1": 2}, phone: ""),
          throwsA(isA<BusinessException>()),
        );
        await expectLater(
          order({"dish-k-5": 1}),
          throwsA(isA<BusinessException>()),
        ); // below the minimum
        final x = await order({"dish-k-1": 2});
        final food = 150 - (150 * b.discountPercent / 100).round();
        expect(x.deliveryFee, 25);
        expect(x.total, food + 25);
        expect(x.commission, (food * b.commissionPercent / 100).round());
        final a = await s.acceptOrder(chef, x.id, 30);
        final r = await s.setBookingStatus(chef, a.id, BookingStatus.ready);
        expect(r.statusText, "On the way");
        // A delivery can't be marked as "didn't come".
        expect(
          () => s.setBookingStatus(chef, x.id, BookingStatus.noShow),
          throwsA(isA<BusinessException>()),
        );
      },
    );

    test("sold-out dishes and paused kitchens can't be ordered", () async {
      final s = sampleService();
      expect(
        () => s.setDishAvailable(tourist, "dish-k-3", false),
        throwsA(isA<BusinessException>()),
      );
      await s.setDishAvailable(chef, "dish-k-3", false);
      expect(
        (await s.menu(shop, onlyActive: true)).any((m) => m.id == "dish-k-3"),
        isFalse,
      );
      await expectLater(
        s.placeOrder(
          tourist,
          businessId: shop,
          type: OrderType.pickup,
          dishes: {"dish-k-3": 1},
        ),
        throwsA(isA<BusinessException>()),
      );
      final b = (await s.business(shop))!;
      await s.saveBusiness(chef, b.copyWith(acceptingOrders: false));
      await expectLater(
        s.placeOrder(
          tourist,
          businessId: shop,
          type: OrderType.pickup,
          dishes: {"dish-k-1": 1},
        ),
        throwsA(isA<BusinessException>()),
      );
    });

    test("tables fill up", () async {
      final s = sampleService();
      final b = (await s.business(shop))!;
      await s.saveBusiness(chef, b.copyWith(tableCount: 1));
      final t = inDays(3).add(const Duration(hours: 13));
      expect(await s.tablesLeft(shop, t), 1);
      await s.reserveTable(tourist, businessId: shop, time: t, people: 2);
      expect(await s.tablesLeft(shop, t), 0);
      await expectLater(
        s.reserveTable(
          tourist,
          businessId: shop,
          time: t.add(const Duration(minutes: 30)),
          people: 2,
        ),
        throwsA(isA<BusinessException>()),
      );
      // Two hours later the table is free again.
      expect(await s.tablesLeft(shop, t.add(const Duration(hours: 2))), 1);
    });
  });

  group("reviews", () {
    test("only after a completed visit, once", () async {
      final s = sampleService();
      expect(await s.canReview("t1", "hotel-cairo-courtyard"), isFalse);
      final b = await s.bookRoom(
        tourist,
        roomId: "room-cc-1",
        checkIn: inDays(80),
        checkOut: inDays(81),
        guests: 1,
      );
      await s.setBookingStatus(hotelOwner, b.id, BookingStatus.confirmed);
      await s.setBookingStatus(hotelOwner, b.id, BookingStatus.completed);
      await s.addReview(tourist, "hotel-cairo-courtyard", 4, "Nice");
      expect(await s.canReview("t1", "hotel-cairo-courtyard"), isFalse);
      final (avg, count) = ratingOf(await s.reviews("hotel-cairo-courtyard"));
      expect(count, 2);
      expect(avg, 4.5);
    });
  });

  group("accounts", () {
    test("partners can sign up, nobody can sign up as admin", () async {
      final a = demoAuth();
      expect(
        (await a.signUp(
          "Sam",
          "sam@x.co",
          "hotel2024",
          role: UserRole.hotelOwner,
        )).isPartner,
        isTrue,
      );
      expect(
        () => a.signUp("Eve", "eve@x.co", "hacker123", role: UserRole.admin),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group("phrase coach", () {
    test("accepts close pronunciations, rejects wrong words", () {
      expect(saidCorrectly("شكرا", "شكراً"), isTrue);
      expect(saidCorrectly("بكام", "بكام؟"), isTrue);
      expect(saidCorrectly("السلام عليكم ورحمة الله", "السلام عليكم"), isTrue);
      expect(saidCorrectly("مع السلامه", "مع السلامة"), isTrue);
      expect(saidCorrectly("صباح الخير", "شكراً"), isFalse);
      expect(saidCorrectly("", "شكراً"), isFalse);
    });

    test("next phrase skips the ones already learned", () {
      learnedPhrases
        ..clear()
        ..addAll([1, 2]);
      expect(nextPhraseIndex(0), 3);
      learnedPhrases.clear();
    });
  });

  test("culture places are in the app, each with a photo and map", () async {
    final places = await LocalRepository().getPlaces();
    final ids = places.map((p) => p.id).toSet();
    expect(ids.length, places.length, reason: "ids must be unique");
    expect(places.length, greaterThanOrEqualTo(54));
    for (final p in places.where(
      (p) => [
        "aswan-abu-simbel",
        "cairo-wikala-ghuri",
        "luxor-medinet-habu",
      ].contains(p.id),
    )) {
      expect(p.imageUrl, startsWith("https://upload.wikimedia.org/"));
      expect(p.imageCredit, isNotNull);
      expect(p.mapUrl, isNotNull);
    }
  });
}
