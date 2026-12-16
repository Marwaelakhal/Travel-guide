// BACKEND 2 – roles, email check, delete account and admin tools
import "package:flutter_test/flutter_test.dart";
import "package:travel_guide/services/auth_service.dart";

void main() {
  group("roles", () {
    test("a new account is a tourist", () async {
      final u = await LocalAuthService().signUp("Sara", "s@x.co", "secret12");
      expect(u.role, UserRole.tourist);
      expect(u.isPartner, isFalse);
    });

    test("a hotel partner can sign up and the role is saved", () async {
      final u = await LocalAuthService().signUp(
        "Karim",
        "k@x.co",
        "secret12",
        role: UserRole.hotelOwner,
      );
      expect(u.isPartner, isTrue);
      expect(AppUser.fromJson(u.toJson()).role, UserRole.hotelOwner);
    });

    test("nobody can sign up as admin", () {
      expect(
        () => LocalAuthService().signUp(
          "X",
          "x@x.co",
          "secret12",
          role: UserRole.admin,
        ),
        throwsA(isA<AuthException>()),
      );
    });
  });

  test("an account must confirm its email, a guest doesn't", () {
    const u = AppUser(
      id: "1",
      name: "A",
      email: "a@x.co",
      emailVerified: false,
    );
    expect(u.mustVerifyEmail, isTrue);
    expect(u.withEmailVerified(true).mustVerifyEmail, isFalse);
    const guest = AppUser(id: "guest", name: "T", email: "", isGuest: true);
    expect(guest.mustVerifyEmail, isFalse);
  });

  test("a deleted account can't log in again", () async {
    final s = LocalAuthService();
    await s.signUp("Sara", "s@x.co", "secret12");
    await s.deleteAccount();
    expect(s.currentUser.value, isNull);
    expect(() => s.signIn("s@x.co", "secret12"), throwsA(isA<AuthException>()));
  });

  group("admin", () {
    const admin = AppUser(
      id: "a1",
      name: "Admin",
      email: "admin@x.co",
      role: UserRole.admin,
    );
    late LocalAuthService s;
    setUp(
      () => s = LocalAuthService(
        accounts: {"admin@x.co": (user: admin, password: "secret12")},
      ),
    );

    test("sees every account and changes a role", () async {
      final sara = await s.signUp("Sara", "s@x.co", "secret12");
      await s.signIn("admin@x.co", "secret12");
      expect((await s.listUsers()).length, 2);
      final updated = await s.setRole(sara.id, UserRole.hotelOwner);
      expect(updated.role, UserRole.hotelOwner);
    });

    test("other users are refused", () async {
      await s.signUp("Sara", "s@x.co", "secret12");
      expect(() => s.listUsers(), throwsA(isA<AuthException>()));
    });

    test("an admin can't remove their own admin role", () async {
      await s.signIn("admin@x.co", "secret12");
      expect(
        () => s.setRole("a1", UserRole.tourist),
        throwsA(isA<AuthException>()),
      );
    });
  });
}
