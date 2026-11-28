/// 账号服务：经 Rust 后端读取 / 写入本地账号文件（~/.omcl/accounts.json）。
library;

import 'dart:convert';

import 'package:omcl/models/account.dart';
import 'package:omcl/src/rust/api/accounts.dart' as rust;

/// 微软 OAuth 的 client id。
/// 来源：Prism Launcher 开源仓库 CMakeLists.txt 公开注册的 MSA 应用 client id
/// （c36a9fb6-4f2a-41ff-90bd-ae7cc92031eb，已于 2026-11-28 经设备码端点实测有效）。
/// 该 id 非机密信息，但使用它即表示接受微软身份平台服务条款；
/// 若微软侧策略变化导致其失效，可在微软 Entra 后台注册自己的应用并替换。
const String kMicrosoftClientId = 'c36a9fb6-4f2a-41ff-90bd-ae7cc92031eb';

/// 本地账号存储的一次读取结果。
class AccountStoreData {
  const AccountStoreData({
    required this.accounts,
    this.currentUuid,
    this.error,
  });

  /// 全部账号。
  final List<Account> accounts;

  /// 当前选中账号的 UUID。
  final String? currentUuid;

  /// 读取 / 解析过程中出现的非致命错误（如文件损坏、Rust 侧路径异常）。
  final String? error;
}

class AccountService {
  AccountService._();

  /// 读取全部账号。Rust 后端不可用（如 widget 测试环境）时返回空列表。
  static Future<AccountStoreData> load() async {
    try {
      final raw = await rust.accountsLoad();
      final obj = jsonDecode(raw) as Map<String, dynamic>;
      final list = (obj['accounts'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(Account.fromJson)
          .where((a) => a.name.isNotEmpty && a.uuid.isNotEmpty)
          .toList();
      final current = obj['currentUuid'] as String?;
      return AccountStoreData(
        accounts: list,
        currentUuid: list.any((a) => a.uuid == current) ? current : null,
        error: obj['error'] as String?,
      );
    } catch (_) {
      // Rust 未初始化或桥接不可用：按空账号处理，不打断界面。
      return const AccountStoreData(accounts: []);
    }
  }

  /// 保存全部账号与当前选中项；失败时返回错误信息（成功返回 null）。
  static Future<String?> save(List<Account> accounts, String? currentUuid) async {
    try {
      final payload = jsonEncode({
        'currentUuid': currentUuid,
        'accounts': accounts.map((a) => a.toJson()).toList(),
      });
      final res = await rust.accountsSave(accountsJson: payload);
      if (res == 'ok') return null;
      final err = jsonDecode(res);
      return err is Map<String, dynamic> ? (err['error']?.toString() ?? res) : res;
    } catch (e) {
      return 'Rust 后端不可用，账号未写入本地：$e';
    }
  }
}
