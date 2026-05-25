import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

/// Backend API client for WeChat login and (future) cloud sync.
///
/// ### 后端接口要求
/// 你需要在后端实现以下接口（占位已写好，替换 baseUrl 即可）：
///
/// ```
/// POST /api/auth/wechat
///   Body: { "code": "微信临时code" }
///   Response: {
///     "token": "jwt_token",
///     "expires_in": 7200,
///     "user": {
///       "open_id": "...",
///       "union_id": "...",
///       "nickname": "...",
///       "avatar_url": "..."
///     }
///   }
/// ```
class ApiService {
  // 🔧 替换为你的实际后端地址
  static const String _baseUrl = 'https://your-api.example.com';

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;

  /// Set the auth token after login.
  void setToken(String token) {
    _token = token;
  }

  /// Clear the auth token on logout.
  void clearToken() {
    _token = null;
  }

  /// Exchange WeChat code for access token + user info from your backend.
  Future<User?> wechatLogin(String code) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/wechat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'code': code}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _token = data['token'] as String?;

        final userData = data['user'] as Map<String, dynamic>;
        return User(
          wechatOpenId: userData['open_id'] as String? ?? '',
          wechatUnionId: userData['union_id'] as String?,
          nickname: userData['nickname'] as String? ?? '',
          avatarUrl: userData['avatar_url'] as String? ?? '',
          accessToken: _token,
          tokenExpiresAt: data['expires_in'] != null
              ? DateTime.now()
                      .add(Duration(seconds: data['expires_in'] as int))
                      .toIso8601String()
              : null,
          lastLoginAt: DateTime.now().toIso8601String(),
          createdAt: DateTime.now().toIso8601String(),
        );
      }
      return null;
    } catch (e) {
      // Network error — return null; AuthService handles retry/error UI
      return null;
    }
  }
}
