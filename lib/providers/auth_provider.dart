import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

/// Manages authentication state — login, logout, auto-restore.
class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _loading = true;
  bool _loggingIn = false;
  String? _error;

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _loading;
  bool get isLoggingIn => _loggingIn;
  String? get error => _error;

  /// Try to restore previous session on app start.
  Future<void> tryAutoLogin() async {
    _loading = true;
    notifyListeners();

    final saved = await AuthService().getSavedUser();
    if (saved != null) {
      _user = saved;
    }

    _loading = false;
    notifyListeners();
  }

  /// Login with phone number — fully local, no backend.
  Future<void> loginWithPhone(String phone) async {
    _loading = true;
    notifyListeners();

    final user = User(
      wechatOpenId: phone,
      nickname: phone,
      avatarUrl: '',
      lastLoginAt: DateTime.now().toIso8601String(),
      createdAt: DateTime.now().toIso8601String(),
    );
    _user = await AuthService().saveUser(user);

    _loading = false;
    notifyListeners();
  }

  /// Login as guest (offline mode).
  void loginAsGuest() {
    _user = User(
      wechatOpenId: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      nickname: '离线用户',
      avatarUrl: '',
      lastLoginAt: DateTime.now().toIso8601String(),
      createdAt: DateTime.now().toIso8601String(),
    );
    _loading = false;
    notifyListeners();
  }

  /// Update user avatar (local file path).
  Future<void> updateAvatar(String path) async {
    if (_user == null) return;
    final updated = _user!.copyWith(avatarUrl: path);
    _user = await AuthService().saveUser(updated);
    notifyListeners();
  }

  /// Update user nickname.
  Future<void> updateNickname(String name) async {
    if (_user == null) return;
    final updated = _user!.copyWith(nickname: name);
    _user = await AuthService().saveUser(updated);
    notifyListeners();
  }

  /// Logout.
  Future<void> logout() async {
    await AuthService().logout();
    _user = null;
    notifyListeners();
  }

  /// Clear error state.
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
