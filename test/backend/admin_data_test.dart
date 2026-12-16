import "package:travel_guide/Utils/opening_hours.dart";// BACKEND – roles, admin actions, report status, places, favorites,
// recently viewed, opening hours and home content.
import "package:flutter_test/flutter_test.dart";

import "../fixtures/sample_data.dart";

import "package:travel_guide/data/home_content.dart";
import "package:travel_guide/data/repository.dart";
import "package:travel_guide/models/models.dart";
import "package:travel_guide/services/auth_service.dart";
import "package:travel_guide/services/live_service.dart";
import "package:travel_guide/services/report_service.dart";


void main() {
  group("roles", () {
    test("demo admin is an admin, new users are tourists", () async {
      final s = demoAuth();
      expect((await s.signIn("admin@rafiq.app", "admin123")).isAdmin, isTrue);
      expect(
        (await s.signUp("Sara", "sara@test.com", "travel22")).isAdmin,
        isFalse,
      );
    });

    test("a tourist can't list users", () async {
      final s = demoAuth();
      await s.signIn("demo@rafiq.app", "rafiq123");
      expect(s.listUsers, throwsA(isA<AuthException>()));
    });

    test("admin can make a user admin but can't demote themself", () async {
      final s = demoAuth();
      await s.signIn("admin@rafiq.app", "admin123");
      final updated = await s.setRole("u-demo", UserRole.admin);
      expect(updated.isAdmin, isTrue);
      expect(
        () => s.setRole("u-admin", UserRole.tourist),
        throwsA(isA<AuthException>()),
      );
    });

    test("role survives toJson / fromJson", () {
      const u = AppUser(
        id: "1",
        name: "A",
        email: "a@b.co",
        role: UserRole.admin,
      );
      expect(AppUser.fromJson(u.toJson()).isAdmin, isTrue);
    });

    test("sign up rejects a weak password in the backend too", () {
      expect(
        () => demoAuth().signUp("A", "a@b.co", "short"),
        throwsA(isA<AuthException>()),
      );
    });

    test("delete account removes it and signs out", () async {
      final s = demoAuth();
      await s.signUp("Sara", "sara@test.com", "travel22");
      await s.deleteAccount();
      expect(s.currentUser.value, isNull);
      expect(
        () => s.signIn("sara@test.com", "travel22"),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group("report status", () {
    test("moves forward only", () async {
      final r = LocalReportService();
      final sent = await r.send(
        userId: "u1",
        type: "Scam",
        description: "Fake ticket",
      );
      expect(sent.status, "received");
      expect((await r.updateStatus(sent.id, "in_review")).status, "in_review");
      expect(() => r.updateStatus(sent.id, "received"), throwsArgumentError);
      expect(() => r.updateStatus(sent.id, "lost"), throwsArgumentError);
      await r.updateStatus(sent.id, "closed");
      expect((await r.allReports()).single.status, "closed");
    });
  });

  group("places, favorites, recently viewed", () {
    test("admin adds, edits and deletes a place", () async {
      final repo = LocalRepository();
      final before = (await repo.getPlaces()).length;
      const p = Place(
        id: "x",
        name: "Test",
        city: City.cairo,
        category: "Museum",
        emoji: "📍",
        about: "A",
      );
      await repo.addPlace(p);
      expect((await repo.getPlaces()).length, before + 1);
      await repo.updatePlace(
        const Place(
          id: "x",
          name: "Renamed",
          city: City.cairo,
          category: "Museum",
          emoji: "📍",
          about: "A",
        ),
      );
      expect((await repo.getPlace("x"))!.name, "Renamed");
      await repo.deletePlace("x");
      expect(await repo.getPlace("x"), isNull);
    });

    test("favorite toggles on and off", () async {
      final repo = LocalRepository();
      expect(await repo.toggleFavorite("u1", "giza-pyramids"), isTrue);
      expect(await repo.getFavorites("u1"), {"giza-pyramids"});
      expect(await repo.toggleFavorite("u1", "giza-pyramids"), isFalse);
      expect(await repo.getFavorites("u1"), isEmpty);
    });

    test("recently viewed is newest first with no repeats", () async {
      final repo = LocalRepository();
      await repo.markViewed("u1", "giza-pyramids");
      await repo.markViewed("u1", "luxor-karnak");
      await repo.markViewed("u1", "giza-pyramids");
      expect((await repo.recentlyViewed("u1")).map((p) => p.id), [
        "giza-pyramids",
        "luxor-karnak",
      ]);
    });
  });

  group("opening hours", () {
    final wed10 = DateTime(2026, 12, 9, 10); // a Wednesday
    final wed20 = DateTime(2026, 12, 9, 20);
    final mon20 = DateTime(2026, 12, 7, 20);
    test("simple range", () {
      expect(isOpenAt("Generally 7:00 AM – 4:00 PM", wed10), isTrue);
      expect(isOpenAt("Generally 7:00 AM – 4:00 PM", wed20), isFalse);
    });
    test("different hours per day", () {
      const gem =
          "Sun, Mon, Tue, Thu, Fri: 9:00 AM – 6:00 PM\nWed & Sat: 9:00 AM – 9:00 PM";
      expect(isOpenAt(gem, wed20), isTrue);
      expect(isOpenAt(gem, mon20), isFalse);
    });
    test("unknown hours", () => expect(isOpenAt(null, wed10), isNull));
    test("Egypt time is UTC+2 in winter", () {
      expect(egyptNow(DateTime.utc(2026, 12, 9, 8)).hour, 10);
    });
  });

  group("home content", () {
    test("every plan stop points to a real place", () async {
      final ids = (await LocalRepository().getPlaces())
          .map((p) => p.id)
          .toSet();
      for (final plan in dayPlans) {
        for (final s in plan.stops) {
          if (s.placeId != null) {
            expect(ids, contains(s.placeId), reason: plan.title);
          }
        }
      }
    });
    test("phrase of the day changes daily", () {
      expect(
        phraseOfTheDay(DateTime(2026, 1, 1)),
        isNot(phraseOfTheDay(DateTime(2026, 1, 2))),
      );
    });
    test("currency conversion", () {
      final r = Rates(50, 0.9, DateTime(2026));
      expect(r.fromEgp(500, "USD"), 10);
      expect(r.fromEgp(500, "EUR"), closeTo(9, 0.0001));
      expect(r.toEgp(10, "USD"), 500);
    });
  });
}
