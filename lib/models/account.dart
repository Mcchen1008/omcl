/// 账号数据模型：离线 / 微软正版 / 第三方（authlib-injector）三类账号的统一描述。
library;

import 'dart:convert';

enum AccountType { offline, microsoft, thirdParty }

/// 单个 Minecraft 账号。
class Account {
  const Account({
    required this.type,
    required this.name,
    required this.uuid,
    this.accessToken = '',
    this.serverRoot = '',
    this.skinUrl,
    required this.createdAt,
  });

  /// 账号类型。
  final AccountType type;

  /// 玩家名。
  final String name;

  /// 玩家 UUID（离线为 v3 离线 UUID；微软 / 第三方为档案 UUID）。
  final String uuid;

  /// 访问令牌：微软为 Minecraft 服务令牌，第三方为 yggdrasil accessToken，
  /// 离线为空。仅用于展示与后续启动逻辑使用。
  final String accessToken;

  /// 第三方验证服务器的 API 根地址（仅 thirdParty 类型）。
  final String serverRoot;

  /// 皮肤贴图地址（用于裁剪头部作为头像）；无皮肤时为 null，走默认皮肤头像。
  final String? skinUrl;

  /// 添加时间。
  final DateTime createdAt;

  Account copyWith({String? accessToken, String? skinUrl}) => Account(
        type: type,
        name: name,
        uuid: uuid,
        accessToken: accessToken ?? this.accessToken,
        serverRoot: serverRoot,
        skinUrl: skinUrl ?? this.skinUrl,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'type': switch (type) {
          AccountType.offline => 'offline',
          AccountType.microsoft => 'microsoft',
          AccountType.thirdParty => 'third_party',
        },
        'name': name,
        'uuid': uuid,
        'accessToken': accessToken,
        'serverRoot': serverRoot,
        'skinUrl': skinUrl,
        'createdAt': createdAt.toIso8601String(),
      };

  static Account fromJson(Map<String, dynamic> json) {
    final typeStr = json['type'] as String? ?? 'offline';
    return Account(
      type: switch (typeStr) {
        'microsoft' => AccountType.microsoft,
        'third_party' => AccountType.thirdParty,
        _ => AccountType.offline,
      },
      name: json['name'] as String? ?? '',
      uuid: json['uuid'] as String? ?? '',
      accessToken: json['accessToken'] as String? ?? '',
      serverRoot: json['serverRoot'] as String? ?? '',
      skinUrl: json['skinUrl'] as String?,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  String encode() => jsonEncode(toJson());

  static Account? tryDecode(String raw) {
    try {
      return fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

/// 账号类型的展示名。
String accountTypeLabel(AccountType type) => switch (type) {
      AccountType.offline => '离线',
      AccountType.microsoft => '微软正版',
      AccountType.thirdParty => '第三方',
    };
