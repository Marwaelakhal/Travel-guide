// BACKEND 2 – Auth & report services (pure logic, no screens)
import "package:flutter_test/flutter_test.dart";

import "package:travel_guide/services/auth_service.dart";
import "package:travel_guide/services/report_service.dart";

void main() {
  group("AppUser", () {
    test("JSON round trip (database format)", () {
      const u = AppUser(id: "u1", name: "Mona Ali", email: "m@test.com");
      expect(AppUser.fromJson(u.toJson()).toJson(), u.toJson());
    });

    test("first name and initial", () {
      const u = AppUser(id: "u1", name: "Mona Ali", email: "m@test.com");
      expect(u.firstName, "Mona");
      expect(u.initial, "M");
    });
  });
  group("LocalAuthService", () {
    late LocalAuthService service;
    setUp(() => service = LocalAuthService());

    test("starts signed out", () {
      expect(service.currentUser.value, isNull);
    });

    test("demo account can log in", () async {
      final user = await service.signIn("demo@rafiq.app", "rafiq123");
      expect(user.firstName, "Demo");
      expect(service.currentUser.value?.email, "demo@rafiq.app");
    });

    test("wrong password throws AuthException", () {
      expect(
        () => service.signIn("demo@rafiq.app", "wrong-pass"),
        throwsA(isA<AuthException>()),
      );
    });
    test("sign up then sign in with the same account", () async {
      await service.signUp("Omar Ali", "omar@test.com", "secret12");
      final user = await service.signIn("OMAR@test.com ", "secret12");
      expect(user.firstName, "Omar");
    });

    test("same email cannot sign up twice", () async {
      await service.signUp("A", "dup@test.com", "secret12");
      expect(
        () => service.signUp("B", "dup@test.com", "secret12"),
        throwsA(isA<AuthException>()),
      );
    });
    test("guest is marked as guest and sign out clears the user", () async {
      final guest = await service.signInAsGuest();
      expect(guest.isGuest, isTrue);
      await service.signOut();
      expect(service.currentUser.value, isNull);
    });
  });

  group("validators", () {
    test("email", () {
      expect(validateEmail(""), isNotNull);
      expect(validateEmail("abc"), isNotNull);
      expect(validateEmail("a@b.co"), isNull);
    });

    test("password", () {
      expect(validatePassword(""), isNotNull);
      expect(validatePassword("abc1234"), isNotNull); // too short
      expect(validatePassword("12345678"), isNotNull); // no letter
      expect(validatePassword("abcdefgh"), isNotNull); // no number
      expect(validatePassword("secret12"), isNull);
    });
  });

  group("Report", () {
    test("JSON round trip (database format)", () {
      final r = Report(
        id: "TP-1",
        userId: "u1",
        type: "Accident",
        description: "Car hit my bike",
        createdAt: DateTime(2026, 11, 24, 10, 30),
      );
      expect(Report.fromJson(r.toJson()).toJson(), r.toJson());
      expect(r.status, "received");
    });
  });
  group("LocalReportService", () {
    test("send returns a case number", () async {
      final r = await LocalReportService().send(
        userId: "u1",
        type: "Accident",
        description: "  Car hit my bike  ",
      );
      expect(r.id, startsWith("TP-"));
      expect(r.description, "Car hit my bike");
    });

    test("empty description is rejected", () {
      expect(
        () => LocalReportService().send(
          userId: "u1",
          type: "Accident",
          description: "   ",
        ),
        throwsArgumentError,
      );
    });
    test("myReports lists only this user's reports", () async {
      final service = LocalReportService();
      final r = await service.send(
        userId: "u1",
        type: "Accident",
        description: "Car hit my bike",
      );
      expect((await service.myReports("u1")).single.id, r.id);
      expect(await service.myReports("someone-else"), isEmpty);
    });
  });
}
