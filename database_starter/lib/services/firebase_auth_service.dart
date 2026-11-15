// Firebase version of the login. Copy into lib/services/ when you connect
// Firebase, then in lib/services/auth_service.dart change:
//   final AuthService auth = LocalAuthService();
// to:
//   final AuthService auth = FirebaseAuthService();
//
// Needs in pubspec.yaml:  firebase_core, firebase_auth, cloud_firestore
// and `await Firebase.initializeApp(...)` in main() before runApp.
// In the Firebase console enable: Authentication > Email/Password + Anonymous.

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart" as fb;
import "package:flutter/foundation.dart";

import "auth_service.dart";

class FirebaseAuthService implements AuthService {
  final _auth = fb.FirebaseAuth.instance;
  final _users = FirebaseFirestore.instance.collection("users");
  final _user = ValueNotifier<AppUser?>(null);

  FirebaseAuthService() {
    // Keeps the user signed in after the app restarts.
    _auth.authStateChanges().listen((u) async {
      _user.value = u == null ? null : await _load(u);
    });
  }

  @override
  ValueListenable<AppUser?> get currentUser => _user;

  Future<AppUser> _load(fb.User u) async {
    if (u.isAnonymous) {
      return AppUser(id: u.uid, name: "Traveler", email: "", isGuest: true);
    }
    final doc = await _users.doc(u.uid).get();
    if (doc.exists) return AppUser.fromJson({...doc.data()!, "id": u.uid});
    return AppUser(id: u.uid, name: u.displayName ?? "", email: u.email ?? "");
  }

  Future<AppUser> _guard(Future<AppUser> Function() run) async {
    try {
      return _user.value = await run();
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(switch (e.code) {
        "invalid-credential" || "wrong-password" || "user-not-found" =>
          "Wrong email or password.",
        "email-already-in-use" => "An account with this email already exists.",
        "weak-password" => "Choose a stronger password.",
        "network-request-failed" => "No internet connection.",
        _ => e.message ?? "Something went wrong, try again.",
      });
    }
  }

  @override
  Future<AppUser> signIn(String email, String password) => _guard(() async {
        final c = await _auth.signInWithEmailAndPassword(
            email: email.trim(), password: password);
        return _load(c.user!);
      });

  @override
  Future<AppUser> signUp(String name, String email, String password) =>
      _guard(() async {
        final c = await _auth.createUserWithEmailAndPassword(
            email: email.trim(), password: password);
        await c.user!.updateDisplayName(name.trim());
        final user =
            AppUser(id: c.user!.uid, name: name.trim(), email: email.trim());
        await _users.doc(user.id).set(
            {...user.toJson(), "createdAt": FieldValue.serverTimestamp()});
        return user;
      });

  @override
  Future<AppUser> signInAsGuest() => _guard(() async {
        final c = await _auth.signInAnonymously();
        return _load(c.user!);
      });

  @override
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  @override
  Future<void> signOut() => _auth.signOut();
}
