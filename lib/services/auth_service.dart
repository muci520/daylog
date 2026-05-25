import 'dart:async';
import 'package:fluwx/fluwx.dart';
import '../models/user.dart';
import 'database_service.dart';
import 'api_service.dart';

/// Handles the WeChat OAuth flow and local user persistence.
///
/// ### 前置条件（你需要做的）
/// 1. 在 [微信开放平台](https://open.weixin.qq.com) 注册移动应用，获取 AppID
/// 2. 配置 Android: `android/app/build.gradle` 的 signingConfigs + 微信回调 Activity
/// 3. 配置 iOS: `Info.plist` 的 URL Schemes + Universal Links
/// 4. 部署后端服务，实现 `/api/auth/wechat` 接口（见 api_service.dart）
/// 5. 修改 `ApiService._baseUrl` 为你的后端地址
///
/// 参考 fluwx 文档: https://pub.dev/packages/fluwx
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  bool _initialized = false;
  Completer<String?>? _authCompleter;
  FluwxCancelable? _subscriber;

  /// Initialize fluwx SDK. Call once at app startup.
  /// Gracefully skips if AppID is not configured.
  Future<void> init() async {
    if (_initialized) return;
    try {
      await Fluwx().registerApi(
        appId: 'your_wechat_app_id',
        universalLink: 'https://your-domain.com/universal_link/',
      );
    } catch (_) {
      // WeChat SDK not available — guest mode only
    }
    _initialized = true;
  }

  /// Check if WeChat is installed.
  Future<bool> isWeChatInstalled() async {
    try {
      return await Fluwx().isWeChatInstalled;
    } catch (_) {
      return false;
    }
  }

  /// Initiate WeChat login.
  ///
  /// Returns the User on success, null on failure/cancellation.
  Future<User?> login() async {
    if (!await isWeChatInstalled()) return null;

    // Subscribe to auth response before sending request
    _authCompleter = Completer<String?>();
    _subscriber = Fluwx().addSubscriber((response) {
      if (response is WeChatAuthResponse) {
        if (response.isSuccessful && response.code != null) {
          _authCompleter?.complete(response.code);
        } else {
          _authCompleter?.complete(null);
        }
        _subscriber?.cancel();
      }
    });

    // Send auth request to WeChat
    final sent = await Fluwx().authBy(
      which: NormalAuth(scope: 'snsapi_userinfo', state: 'state'),
    );

    if (!sent) {
      _subscriber?.cancel();
      return null;
    }

    // Wait for WeChat to respond (with timeout)
    final code = await _authCompleter!.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        _subscriber?.cancel();
        return null;
      },
    );

    if (code == null) return null;

    // Send code to your backend to exchange for token + userinfo
    final user = await ApiService().wechatLogin(code);
    if (user == null) return null;

    // Persist locally
    final savedUser = await DatabaseService().userDao.upsert(user);
    return savedUser;
  }

  /// Load the most recently logged-in user (for auto-login check).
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
