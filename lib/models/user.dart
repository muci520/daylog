/// Local user model — stores the currently logged-in WeChat user.
class User {
  final int? id;
  final String wechatOpenId;
  final String? wechatUnionId;
  final String nickname;
  final String avatarUrl;
  final String? accessToken;
  final String? tokenExpiresAt;
  final String lastLoginAt;
  final String createdAt;

  User({
    this.id,
    this.wechatOpenId = '',
    this.wechatUnionId,
    this.nickname = '',
    this.avatarUrl = '',
    this.accessToken,
    this.tokenExpiresAt,
    this.lastLoginAt = '',
    this.createdAt = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'wechat_open_id': wechatOpenId,
        'wechat_union_id': wechatUnionId,
        'nickname': nickname,
        'avatar_url': avatarUrl,
        'access_token': accessToken,
        'token_expires_at': tokenExpiresAt,
        'last_login_at': lastLoginAt,
        'created_at': createdAt,
      };

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as int?,
        wechatOpenId: map['wechat_open_id'] as String? ?? '',
        wechatUnionId: map['wechat_union_id'] as String?,
        nickname: map['nickname'] as String? ?? '',
        avatarUrl: map['avatar_url'] as String? ?? '',
        accessToken: map['access_token'] as String?,
        tokenExpiresAt: map['token_expires_at'] as String?,
        lastLoginAt: map['last_login_at'] as String? ?? '',
        createdAt: map['created_at'] as String? ?? '',
      );

  User copyWith({
    int? id,
    String? wechatOpenId,
    String? wechatUnionId,
    String? nickname,
    String? avatarUrl,
    String? accessToken,
    String? tokenExpiresAt,
    String? lastLoginAt,
    String? createdAt,
  }) =>
      User(
        id: id ?? this.id,
        wechatOpenId: wechatOpenId ?? this.wechatOpenId,
        wechatUnionId: wechatUnionId ?? this.wechatUnionId,
        nickname: nickname ?? this.nickname,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        accessToken: accessToken ?? this.accessToken,
        tokenExpiresAt: tokenExpiresAt ?? this.tokenExpiresAt,
        lastLoginAt: lastLoginAt ?? this.lastLoginAt,
        createdAt: createdAt ?? this.createdAt,
      );
}
