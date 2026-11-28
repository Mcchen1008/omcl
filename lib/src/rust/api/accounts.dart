// 与 rust/src/api/accounts.rs 对应的桥接封装。
// 说明：本文件为手工编写的绑定，内容与 flutter_rust_bridge 2.13.0
// 的生成样式保持一致（正常模式，String 出入参）；重新运行
// `flutter_rust_bridge_codegen generate` 会生成相同形式。

// ignore_for_file: invalid_use_of_internal_member, unused_import, unnecessary_import

import '../frb_generated.dart';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';

/// 离线模式 UUID（v3）：UUID = md5("OfflinePlayer:" + 玩家名)。
Future<String> generateOfflineUuid({required String playerName}) =>
    RustLib.instance.api.crateApiAccountsGenerateOfflineUuid(
      playerName: playerName,
    );

/// 启动微软设备码登录，返回 JSON：
/// {"device_code","user_code","verification_uri","expires_in","interval"} 或 {"error"}。
Future<String> microsoftStartDeviceLogin({required String clientId}) =>
    RustLib.instance.api.crateApiAccountsMicrosoftStartDeviceLogin(
      clientId: clientId,
    );

/// 轮询微软设备码登录，返回 JSON：
/// {"status":"success","access_token","refresh_token"} /
/// {"status":"pending"|"slow_down"|"expired"|"declined"} / {"status":"error","error"}。
Future<String> microsoftPollDeviceLogin({
  required String clientId,
  required String deviceCode,
}) =>
    RustLib.instance.api.crateApiAccountsMicrosoftPollDeviceLogin(
      clientId: clientId,
      deviceCode: deviceCode,
    );

/// 微软 access token 换取 Minecraft 档案，返回 JSON：
/// {"id","name","mc_access_token","skin_url"} 或 {"error"}。
Future<String> microsoftFetchProfile({required String microsoftAccessToken}) =>
    RustLib.instance.api.crateApiAccountsMicrosoftFetchProfile(
      microsoftAccessToken: microsoftAccessToken,
    );

/// 第三方（authlib-injector）验证服务器登录，返回 JSON：
/// {"id","name","access_token","skin_url"} 或 {"error"}。
Future<String> thirdPartyAuthenticate({
  required String apiRoot,
  required String username,
  required String password,
}) =>
    RustLib.instance.api.crateApiAccountsThirdPartyAuthenticate(
      apiRoot: apiRoot,
      username: username,
      password: password,
    );

/// 读取本地账号，返回 JSON：{"currentUuid","accounts":[...]}。
Future<String> accountsLoad() =>
    RustLib.instance.api.crateApiAccountsAccountsLoad();

/// 保存本地账号（参数为 accountsLoad 返回格式的 JSON 文本），返回 "ok" 或 {"error"}。
Future<String> accountsSave({required String accountsJson}) =>
    RustLib.instance.api.crateApiAccountsAccountsSave(
      accountsJson: accountsJson,
    );
