// BACKEND 2 – real accounts with Firebase Authentication. Each account also
// has a profile in Firestore: users/{uid} = {name, email, role}.
// Admins are made by the Rihla team: in the Firebase console set the user's
// "role" field to "admin" (the app never lets anyone pick admin itself).
import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";

import "../auth_service.dart";

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth, this._db) {
    // Keeps people logged in after a refresh or restart.
    _auth.authStateChanges().listen((u) async {
      if (_busy) return; // signIn / signUp set the user themselves
      if (u == null) {
        if (_user.value?.isGuest != true) _user.value = null;
      } else if (_user.value?.id != u.uid) {
        try {
          _user.value = await _profile(u);
        } on FirebaseException {
          _user.value = null;
        }
      }
    });
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final _user = ValueNotifier<AppUser?>(null);
  bool _busy = false;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection("users");

  @override
  ValueListenable<AppUser?> get currentUser => _user;

  AppUser _fromDoc(String id, Map<String, dynamic> j) =>
      AppUser.fromJson({...j, "id": id, "isGuest": false});

  /// The profile plus whether the email is confirmed (Firebase Auth knows).
  AppUser _withAuth(AppUser me, User u) =>
      me.withEmailVerified(u.emailVerified);

  /// Reads the profile; makes a tourist profile if there is none yet.
  Future<AppUser> _profile(User u) async {
    final doc = await _users.doc(u.uid).get();
    if (doc.exists) return _withAuth(_fromDoc(u.uid, doc.data()!), u);
    final me = AppUser(
      id: u.uid,
      name: u.displayName ?? u.email?.split("@").first ?? "Traveler",
      email: u.email ?? "",
    );
    await _users.doc(u.uid).set(_profileJson(me));
    return _withAuth(me, u);
  }

  Map<String, dynamic> _profileJson(AppUser u) => {
    "name": u.name,
    "email": u.email,
    "role": u.role.name,
    "createdAt": DateTime.now().toIso8601String(),
  };

  AuthException _nice(FirebaseException e) => AuthException(switch (e.code) {
    "invalid-credential" ||
    "wrong-password" ||
    "user-not-found" ||
    "invalid-email" => "Wrong email or password.",
    "email-already-in-use" => "An account with this email already exists.",
    "weak-password" => "Choose a stronger password.",
    "too-many-requests" => "Too many tries. Wait a minute and try again.",
    "network-request-failed" ||
    "unavailable" => "No connection. Check your internet and try again.",
    "requires-recent-login" => "Please log out and in again, then try again.",
    "operation-not-allowed" =>
      "Email login is not switched on in Firebase yet.",
    "permission-denied" => "You are not allowed to do this.",
    _ => "Something went wrong (${e.code}). Please try again.",
  });

  void _requireAdmin() {
    if (_user.value?.isAdmin != true) {
      throw const AuthException("Only an admin can do this.");
    }
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    _busy = true;
    try {
      final c = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _user.value = await _profile(c.user!);
    } on FirebaseException catch (e) {
      throw _nice(e);
    } finally {
      _busy = false;
    }
  }

  @override
  Future<AppUser> signUp(
    String name,
    String email,
    String password, {
    UserRole role = UserRole.tourist,
  }) async {
    if (role == UserRole.admin) {
      throw const AuthException(
        "Admin accounts are created by the Rihla team.",
      );
    }
    final problem = validateEmail(email) ?? validatePassword(password);
    if (problem != null) throw AuthException(problem);
    _busy = true;
    try {
      final c = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await c.user!.updateDisplayName(name.trim());
      final me = AppUser(
        id: c.user!.uid,
        name: name.trim(),
        email: email.trim().toLowerCase(),
        role: role,
        emailVerified: false,
      );
      await _users.doc(me.id).set(_profileJson(me));
      // The link that proves the email is real (needed to book or list).
      try {
        await c.user!.sendEmailVerification();
      } on FirebaseException catch (e) {
        debugPrint("Rihla: verification email not sent: ${e.code}");
      }
      return _user.value = me;
    } on FirebaseException catch (e) {
      throw _nice(e);
    } finally {
      _busy = false;
    }
  }

  /// Guests look around without an account; nothing of theirs is saved.
  @override
  Future<AppUser> signInAsGuest() async => _user.value = const AppUser(
    id: "guest",
    name: "Traveler",
    email: "",
    isGuest: true,
  );

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseException catch (e) {
      // Don't tell strangers whether an email has an account.
      if (e.code == "user-not-found" || e.code == "invalid-email") return;
      throw _nice(e);
    }
  }

  @override
  Future<void> sendVerificationEmail() async {
    final u = _auth.currentUser;
    if (u == null || u.emailVerified) return;
    try {
      await u.sendEmailVerification();
    } on FirebaseException catch (e) {
      throw _nice(e);
    }
  }

  @override
  Future<bool> checkEmailVerified() async {
    final u = _auth.currentUser;
    final me = _user.value;
    if (u == null || me == null) return false;
    try {
      await u.reload();
      final fresh = _auth.currentUser!;
      if (!fresh.emailVerified) return false;
      // New login token, so the security rules see the confirmed email too.
      await fresh.getIdToken(true);
      _user.value = me.withEmailVerified(true);
      return true;
    } on FirebaseException catch (e) {
      throw _nice(e);
    }
  }

  @override
  Future<void> signOut() async {
    _user.value = null;
    if (_auth.currentUser != null) await _auth.signOut();
  }

  @override
  Future<void> deleteAccount() async {
    final u = _auth.currentUser;
    if (u == null) {
      _user.value = null;
      return;
    }
    try {
      await _db.collection("userData").doc(u.uid).delete();
      await _users.doc(u.uid).delete();
      await u.delete();
      _user.value = null;
    } on FirebaseException catch (e) {
      throw _nice(e);
    }
  }

  @override
  Future<List<AppUser>> listUsers() async {
    _requireAdmin();
    try {
      final q = await _users.get();
      return [for (final d in q.docs) _fromDoc(d.id, d.data())]
        ..sort((a, b) => a.name.compareTo(b.name));
    } on FirebaseException catch (e) {
      throw _nice(e);
    }
  }

  @override
  Future<AppUser> setRole(String userId, UserRole role) async {
    _requireAdmin();
    if (userId == _user.value!.id && role != UserRole.admin) {
      throw const AuthException("You can't remove your own admin role.");
    }
    try {
      await _users.doc(userId).update({"role": role.name});
      final d = await _users.doc(userId).get();
      return _fromDoc(userId, d.data()!);
    } on FirebaseException catch (e) {
      throw _nice(e);
    }
  }
}
