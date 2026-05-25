import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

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
    if (saved != null && saved.accessToken != null) {
      _user = saved;
      ApiService().setToken(saved.accessToken!);
    }

    _loading = false;
    notifyListeners();
  }

  /// Initiate WeChat login.
  Future<bool> login() async {
    _loggingIn = true;
    _error = null;
    notifyListeners();

    final user = await AuthService().login();
    if (user != null) {
      _user = user;
      _loggingIn = false;
      notifyListeners();
      return true;
    } else {
      _error = '微信登录失败，请重试';
      _loggingIn = false;
      notifyListeners();
      return false;
    }
  }

  /// Login as guest (offline mode) — no WeChat required.
  void loginAsGuest() {
    _user = User(
      wechatOpenId: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      nickname: '离线用户',
      avatarUrl: '',
      lastLoginAt: DateTime.now().toIso8601String(),
      createdAt: DateTime.now().toIso8601String(),
    );
    _loading = false;
    _loggingIn = false;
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
