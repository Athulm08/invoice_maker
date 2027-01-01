import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/user_account.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final StorageService _storage;
  final Uuid _uuid = const Uuid();

  bool _isInitialized = false;
  List<UserAccount> _users = [];
  UserAccount? _currentUser;

  AuthProvider(this._storage);

  bool get isInitialized => _isInitialized;
  bool get isLoggedIn => _currentUser != null;
  bool get hasAnyAccount => _users.isNotEmpty;
  UserAccount? get currentUser => _currentUser;

  Future<void> initialize() async {
    _users = await _storage.loadUsers();
    final activeId = await _storage.loadActiveUserId();
    if (activeId != null) {
      for (final u in _users) {
        if (u.id == activeId) {
          _currentUser = u;
          break;
        }
      }
    }
    _isInitialized = true;
    notifyListeners();
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String role = 'Owner',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (fullName.trim().isEmpty) return 'Please enter your full name.';
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (_users.any((u) => u.email.toLowerCase() == normalizedEmail)) {
      return 'An account with this email already exists.';
    }

    final salt = _uuid.v4();
    final user = UserAccount(
      id: _uuid.v4(),
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      role: role.trim().isEmpty ? 'Owner' : role.trim(),
      passwordHash: _hashPassword(password, salt),
      salt: salt,
      createdAt: DateTime.now(),
    );

    _users = [..._users, user];
    _currentUser = user;
    await _storage.saveUsers(_users);
    await _storage.saveActiveUserId(user.id);
    notifyListeners();
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    UserAccount? match;
    for (final u in _users) {
      if (u.email.toLowerCase() == normalizedEmail) {
        match = u;
        break;
      }
    }
    if (match == null) {
      return 'No account found for that email.';
    }
    final expected = _hashPassword(password, match.salt);
    if (expected != match.passwordHash) {
      return 'Incorrect password. Please try again.';
    }
    _currentUser = match;
    await _storage.saveActiveUserId(match.id);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    await _storage.saveActiveUserId(null);
    notifyListeners();
  }

  Future<String?> updateProfile({
    required String fullName,
    required String phone,
    required String role,
  }) async {
    final user = _currentUser;
    if (user == null) return 'Not signed in.';
    if (fullName.trim().isEmpty) return 'Name cannot be empty.';

    final updated = user.copyWith(
      fullName: fullName.trim(),
      phone: phone.trim(),
      role: role.trim().isEmpty ? 'Owner' : role.trim(),
    );
    _users = _users.map((u) => u.id == user.id ? updated : u).toList();
    _currentUser = updated;
    await _storage.saveUsers(_users);
    notifyListeners();
    return null;
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _currentUser;
    if (user == null) return 'Not signed in.';
    if (_hashPassword(currentPassword, user.salt) != user.passwordHash) {
      return 'Current password is incorrect.';
    }
    if (newPassword.length < 6) {
      return 'New password must be at least 6 characters.';
    }

    final newSalt = _uuid.v4();
    final updated = user.copyWith(
      salt: newSalt,
      passwordHash: _hashPassword(newPassword, newSalt),
    );
    _users = _users.map((u) => u.id == user.id ? updated : u).toList();
    _currentUser = updated;
    await _storage.saveUsers(_users);
    notifyListeners();
    return null;
  }
}
