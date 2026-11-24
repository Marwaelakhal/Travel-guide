// BACKEND 2 – Auth & report services (pure logic, no screens)
import "package:flutter_test/flutter_test.dart";

import "package:travel_guide/services/auth_service.dart";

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
  });
}
