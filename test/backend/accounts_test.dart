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
}
