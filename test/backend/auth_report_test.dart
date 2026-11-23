// BACKEND 2 – Auth & report services (pure logic, no screens)
import "package:flutter_test/flutter_test.dart";

import "package:travel_guide/services/auth_service.dart";
import "package:travel_guide/services/report_service.dart";

void main() {
  group("LocalAuthService", () {
    late LocalAuthService service;
    setUp(() => service = LocalAuthService());

    test("starts signed out", () {
      expect(service.currentUser.value, isNull);
    });

    test("sign up then sign in with the same account", () async {
      await service.signUp("Omar Ali", "omar@test.com", "secret12");
      await service.signOut();
      final user = await service.signIn("OMAR@test.com ", "secret12");
      expect(user.firstName, "Omar");
      expect(service.currentUser.value?.email, "omar@test.com");
    });

    test("wrong password throws AuthException", () async {
      await service.signUp("Omar Ali", "omar@test.com", "secret12");
      expect(
        () => service.signIn("omar@test.com", "nope123"),
        throwsA(isA<AuthException>()),
      );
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

    test("AppUser JSON round trip (database format)", () {
      const u = AppUser(id: "u1", name: "Mona", email: "m@test.com");
      expect(AppUser.fromJson(u.toJson()).toJson(), u.toJson());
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
      expect(validatePassword("12345"), isNotNull);
      expect(validatePassword("123456"), isNull);
    });
  });

  group("LocalReportService", () {
    test("send returns a case number and myReports lists it", () async {
      final service = LocalReportService();
      final r = await service.send(
        userId: "u1",
        type: "Accident",
        description: "  Car hit my bike  ",
      );
      expect(r.id, startsWith("TP-"));
      expect(r.description, "Car hit my bike");
      expect((await service.myReports("u1")).single.id, r.id);
      expect(await service.myReports("someone-else"), isEmpty);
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

    test("Report JSON round trip (database format)", () async {
      final r = await LocalReportService().send(
        userId: "u1",
        type: "Theft / lost item",
        description: "Lost my bag",
      );
      expect(Report.fromJson(r.toJson()).toJson(), r.toJson());
    });
  });
}
