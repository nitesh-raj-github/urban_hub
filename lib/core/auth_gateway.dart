import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_hub/core/models.dart';

abstract class AuthGateway {
  Stream<AppUser?> get userChanges;
  Future<String?> signIn({required String email, required String password});
  Future<String?> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  });
  Future<void> signOut();
}

class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final Map<String, AppUser> _pending = {};

  @override
  Stream<AppUser?> get userChanges {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      final staged = _pending[user.uid];
      if (staged != null) return staged;
      final snap = await _db.collection('users').doc(user.uid).get();
      final data = snap.data();
      if (data != null) return AppUser.fromJson(user.uid, data);
      return AppUser(
        uid: user.uid,
        name: user.displayName ?? user.email?.split('@').first ?? 'Rider',
        email: user.email ?? '',
        phone: '',
      );
    });
  }

  @override
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (error) {
      return _authMessage(error.code);
    } catch (_) {
      return 'Could not sign in. Check the connection and try again.';
    }
  }

  @override
  Future<String?> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) return 'Could not create the account.';
      final profile = AppUser(
        uid: user.uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
      );
      _pending[user.uid] = profile;
      await user.updateDisplayName(profile.name);
      await _db.collection('users').doc(user.uid).set(profile.toJson());
      return null;
    } on FirebaseAuthException catch (error) {
      return _authMessage(error.code);
    } catch (_) {
      return 'Could not create the account. Check the connection and try again.';
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

class DemoAuthGateway implements AuthGateway {
  DemoAuthGateway(this.prefs, {AppUser? current}) : _current = current;

  final SharedPreferences prefs;
  final _events = StreamController<AppUser?>.broadcast();
  AppUser? _current;

  static const _usersKey = 'uh_users';
  static const _sessionKey = 'uh_session';

  static Future<DemoAuthGateway> open(SharedPreferences prefs) async {
    AppUser? current;
    final uid = prefs.getString(_sessionKey);
    if (uid != null) {
      final match = _readUsers(prefs).where((row) => row['uid'] == uid);
      if (match.isNotEmpty) {
        final row = match.first;
        current = AppUser.fromJson(uid, row);
      }
    }
    return DemoAuthGateway(prefs, current: current);
  }

  @override
  Stream<AppUser?> get userChanges async* {
    yield _current;
    yield* _events.stream;
  }

  @override
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final hash = _hash(password);
    final users = _readUsers(prefs);
    final index = users.indexWhere(
      (row) => (row['email'] as String).toLowerCase() == normalized,
    );
    if (index < 0 || users[index]['passHash'] != hash) {
      return 'Email or password is incorrect.';
    }
    final row = users[index];
    final user = AppUser.fromJson(row['uid'] as String, row);
    _current = user;
    await prefs.setString(_sessionKey, user.uid);
    _events.add(user);
    return null;
  }

  @override
  Future<String?> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = _readUsers(prefs);
    final exists = users.any(
      (row) => (row['email'] as String).toLowerCase() == normalized,
    );
    if (exists) return 'An account with this email already exists.';
    final user = AppUser(
      uid: 'local_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
    );
    users.add({
      ...user.toJson(),
      'uid': user.uid,
      'passHash': _hash(password),
    });
    await prefs.setString(_usersKey, jsonEncode(users));
    _current = user;
    await prefs.setString(_sessionKey, user.uid);
    _events.add(user);
    return null;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    await prefs.remove(_sessionKey);
    _events.add(null);
  }

  static List<Map<String, dynamic>> _readUsers(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }
}

String _hash(String input) {
  var hash = 0x811c9dc5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16);
}

String _authMessage(String code) {
  switch (code) {
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'email-already-in-use':
      return 'An account with this email already exists.';
    case 'weak-password':
      return 'Password must be at least 6 characters.';
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Email or password is incorrect.';
    case 'network-request-failed':
      return 'No connection. Check the network and try again.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a moment and try again.';
    default:
      return 'Something went wrong. Try again.';
  }
}
