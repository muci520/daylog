import '../models/user.dart';
import 'database_service.dart';
import 'api_service.dart';

/// Handles local user persistence — phone-number based login, no external SDK.
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  /// No-op: kept for compatibility with main.dart init call.
  Future<void> init() async {}

  /// Load the most recently logged-in user (for auto-login).
  Future<User?> getSavedUser() async {
    return await DatabaseService().userDao.getLatest();
  }

  /// Save a user to local DB and return with assigned ID.
  Future<User> saveUser(User user) async {
    return await DatabaseService().userDao.upsert(user);
  }

  /// Logout: clear local user data.
  Future<void> logout() async {
    await DatabaseService().userDao.deleteAll();
    ApiService().clearToken();
  }
}
