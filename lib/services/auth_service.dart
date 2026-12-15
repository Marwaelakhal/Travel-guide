// BACKEND 2 – accounts: log in, sign up, guest, roles.
import "package:flutter/foundation.dart";

/// What a user is allowed to do.
/// admin = the Rihla team (you). hotelOwner / restaurantOwner = partners
/// who list their business on Rihla and manage it from their dashboard.
enum UserRole { tourist, admin, hotelOwner, restaurantOwner }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.tourist => "Tourist",
    UserRole.admin => "App admin",
    UserRole.hotelOwner => "Hotel partner",
    UserRole.restaurantOwner => "Restaurant partner",
  };
}

/// The signed-in person. Same shape will be saved in the database later
/// (collection "users", document id = [id]).
class AppUser {
  final String id;
  final String name;
  final String email;
  final bool isGuest;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.isGuest = false,
    this.role = UserRole.tourist,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isPartner =>
      role == UserRole.hotelOwner || role == UserRole.restaurantOwner;
  String get firstName => name.trim().split(" ").first;
  String get initial =>
      name.trim().isEmpty ? "?" : name.trim()[0].toUpperCase();

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: j["id"] as String,
    name: j["name"] as String? ?? "",
    email: j["email"] as String? ?? "",
    isGuest: j["isGuest"] as bool? ?? false,
    role: UserRole.values.firstWhere(
      (r) => r.name == j["role"],
      orElse: () => UserRole.tourist,
    ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "isGuest": isGuest,
    "role": role.name,
  };
}

/// Thrown with a message that is safe to show on screen.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}

/// Any login backend (local, Firebase, your own API) implements this.
abstract class AuthService {
  /// null = nobody signed in -> the app shows the login screen.
  ValueListenable<AppUser?> get currentUser;

  Future<AppUser> signIn(String email, String password);

  /// [role]: tourist, hotelOwner or restaurantOwner (never admin).
  Future<AppUser> signUp(
    String name,
    String email,
    String password, {
    UserRole role = UserRole.tourist,
  });
  Future<AppUser> signInAsGuest();
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}

/// Prototype login: accounts live in memory only (they disappear when the
/// app restarts). Swap for FirebaseAuthService when the database is ready.
class LocalAuthService implements AuthService {
  final _user = ValueNotifier<AppUser?>(null);

  // Demo account for trying the app (prototype only).
  final Map<String, ({AppUser user, String password})> _accounts = {
    "demo@rafiq.app": (
      user: const AppUser(
        id: "u-demo",
        name: "Demo Traveler",
        email: "demo@rafiq.app",
      ),
      password: "rafiq123",
    ),
  };

  @override
  ValueListenable<AppUser?> get currentUser => _user;

  Future<void> _fakeNetwork() =>
      Future.delayed(const Duration(milliseconds: 400));

  @override
  Future<AppUser> signIn(String email, String password) async {
    await _fakeNetwork();
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const AuthException("Wrong email or password.");
    }
    return _user.value = account.user;
  }

  @override
  Future<AppUser> signUp(
    String name,
    String email,
    String password, {
    UserRole role = UserRole.tourist,
  }) async {
    await _fakeNetwork();
    if (role == UserRole.admin) {
      throw const AuthException(
        "Admin accounts are created by the Rihla team.",
      );
    }
    // The backend checks the rules too, not only the form on the screen.
    final problem = validateEmail(email) ?? validatePassword(password);
    if (problem != null) throw AuthException(problem);
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException("An account with this email already exists.");
    }
    final user = AppUser(
      id: "u-${DateTime.now().microsecondsSinceEpoch}",
      name: name.trim(),
      email: key,
      role: role,
    );
    _accounts[key] = (user: user, password: password);
    return _user.value = user;
  }

  @override
  Future<AppUser> signInAsGuest() async {
    return _user.value = const AppUser(
      id: "guest",
      name: "Traveler",
      email: "",
      isGuest: true,
    );
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _fakeNetwork();
    // Prototype: nothing is sent. Firebase will email a reset link.
  }

  @override
  Future<void> signOut() async => _user.value = null;
}

/// The one auth object the whole app uses. Change this line to switch backend.
final AuthService auth = LocalAuthService();

/// Simple checks shared by the login form and tests.
String? validateEmail(String? v) {
  final s = (v ?? "").trim();
  if (s.isEmpty) return "Enter your email";
  if (!RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$").hasMatch(s)) {
    return "That email doesn't look right";
  }
  return null;
}

/// Password rules: at least 8 characters, with a letter and a number.
String? validatePassword(String? v) {
  final s = v ?? "";
  if (s.isEmpty) return "Enter your password";
  if (s.length < 8) return "At least 8 characters";
  if (!RegExp(r"[A-Za-z]").hasMatch(s)) return "Add at least one letter";
  if (!RegExp(r"[0-9]").hasMatch(s)) return "Add at least one number";
  return null;
}
