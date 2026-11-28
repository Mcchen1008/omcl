//! 账号后端：离线 UUID 生成、微软设备码登录、第三方（authlib-injector）验证、
//! 账号本地持久化。全部函数以 String（JSON 文本）为出入参，便于跨 FFI 桥接。

use base64::{engine::general_purpose::STANDARD as BASE64, Engine as _};
use serde_json::{json, Value};
use std::time::{Duration, SystemTime, UNIX_EPOCH};

const DEFAULT_UA: &str = "OMCL/1.0 (prototype demo launcher)";

/// 读取网络响应体，统一把非 2xx 也当作「带状态码的响应」返回。
fn http_post(url: &str, content_type: &str, body: &str, extra_headers: &[(&str, &str)]) -> Result<(u16, String), String> {
    let mut req = ureq::post(url)
        .set("User-Agent", DEFAULT_UA)
        .set("Accept", "application/json")
        .set("Content-Type", content_type)
        .timeout(Duration::from_secs(30));
    for (k, v) in extra_headers {
        req = req.set(k, v);
    }
    match req.send_string(body) {
        Ok(resp) => Ok((resp.status(), resp.into_string().map_err(|e| e.to_string())?)),
        Err(ureq::Error::Status(code, resp)) => {
            let text = resp.into_string().unwrap_or_default();
            Ok((code, text))
        }
        Err(e) => Err(format!("网络请求失败: {e}")),
    }
}

fn http_get_bearer(url: &str, token: &str) -> Result<(u16, String), String> {
    match ureq::get(url)
        .set("User-Agent", DEFAULT_UA)
        .set("Accept", "application/json")
        .set("Authorization", &format!("Bearer {token}"))
        .timeout(Duration::from_secs(30))
        .call()
    {
        Ok(resp) => Ok((resp.status(), resp.into_string().map_err(|e| e.to_string())?)),
        Err(ureq::Error::Status(code, resp)) => {
            let text = resp.into_string().unwrap_or_default();
            Ok((code, text))
        }
        Err(e) => Err(format!("网络请求失败: {e}")),
    }
}

fn json_parse(text: &str) -> Result<Value, String> {
    serde_json::from_str::<Value>(text).map_err(|e| format!("响应不是合法 JSON: {e}"))
}

/// 账号持久化文件路径：~/.omcl/accounts.json（Windows 下为 %USERPROFILE%）。
fn accounts_path() -> Result<std::path::PathBuf, String> {
    let home = std::env::var("USERPROFILE")
        .or_else(|_| std::env::var("HOME"))
        .map_err(|_| "无法定位用户主目录（USERPROFILE / HOME）".to_string())?;
    Ok(std::path::Path::new(&home).join(".omcl").join("accounts.json"))
}

/// 生成一个 clientToken（时间戳十六进制，够原型用）。
fn new_client_token() -> String {
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_nanos())
        .unwrap_or(0);
    format!("omcl-{nanos:x}")
}

/// 离线模式 UUID（v3）：与原版离线协议一致，UUID = md5("OfflinePlayer:" + 玩家名)
/// 并打上 version=3 / variant 位。返回标准 8-4-4-4-12 格式。
pub fn generate_offline_uuid(player_name: String) -> String {
    let digest = md5::compute(format!("OfflinePlayer:{player_name}").into_bytes());
    let mut b = digest.0;
    b[6] = (b[6] & 0x0f) | 0x30;
    b[8] = (b[8] & 0x3f) | 0x80;
    let h: String = b.iter().map(|x| format!("{x:02x}")).collect();
    format!(
        "{}-{}-{}-{}-{}",
        &h[0..8],
        &h[8..12],
        &h[12..16],
        &h[16..20],
        &h[20..32]
    )
}

/// 启动微软设备码登录：请求 device code。
/// 成功返回 {"device_code","user_code","verification_uri","expires_in","interval"}，失败返回 {"error"}。
pub fn microsoft_start_device_login(client_id: String) -> String {
    let body = format!("client_id={client_id}&scope=XboxLive.signin%20offline_access");
    match http_post(
        "https://login.microsoftonline.com/consumers/oauth2/v2.0/devicecode",
        "application/x-www-form-urlencoded",
        &body,
        &[],
    ) {
        Ok((200, text)) => match json_parse(&text) {
            Ok(v) => json!({
                "device_code": v["device_code"].as_str().unwrap_or_default(),
                "user_code": v["user_code"].as_str().unwrap_or_default(),
                "verification_uri": v["verification_uri"].as_str().unwrap_or("https://www.microsoft.com/link"),
                "expires_in": v["expires_in"].as_i64().unwrap_or(900),
                "interval": v["interval"].as_i64().unwrap_or(5),
            })
            .to_string(),
            Err(e) => json!({"error": e}).to_string(),
        },
        Ok((code, text)) => json!({"error": format!("微软设备码请求失败（HTTP {code}）: {text}")}).to_string(),
        Err(e) => json!({"error": e}).to_string(),
    }
}

/// 轮询微软设备码登录结果。
/// 返回 {"status":"success","access_token","refresh_token"} 或
/// {"status":"pending"|"slow_down"|"expired"|"declined"} 或 {"status":"error","error"}。
pub fn microsoft_poll_device_login(client_id: String, device_code: String) -> String {
    let body = format!(
        "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code&client_id={client_id}&device_code={device_code}"
    );
    match http_post(
        "https://login.microsoftonline.com/consumers/oauth2/v2.0/token",
        "application/x-www-form-urlencoded",
        &body,
        &[],
    ) {
        Ok((200, text)) => match json_parse(&text) {
            Ok(v) => json!({
                "status": "success",
                "access_token": v["access_token"].as_str().unwrap_or_default(),
                "refresh_token": v["refresh_token"].as_str().unwrap_or_default(),
            })
            .to_string(),
            Err(e) => json!({"status": "error", "error": e}).to_string(),
        },
        Ok((code, text)) => {
            let error_kind = json_parse(&text)
                .ok()
                .and_then(|v| v["error"].as_str().map(|s| s.to_string()))
                .unwrap_or_default();
            let status = match error_kind.as_str() {
                "authorization_pending" => "pending",
                "slow_down" => "slow_down",
                "expired_token" => "expired",
                "authorization_declined" => "declined",
                _ => "",
            };
            if !status.is_empty() {
                json!({"status": status}).to_string()
            } else {
                json!({"status": "error", "error": format!("令牌轮询失败（HTTP {code}）: {text}")}).to_string()
            }
        }
        Err(e) => json!({"status": "error", "error": e}).to_string(),
    }
}

/// 用微软 access token 走完整链路换取 Minecraft 档案：
/// XBL → XSTS → minecraftservices 登录 → 拉取 profile（含皮肤地址）。
/// 成功返回 {"id","name","mc_access_token","skin_url"}，失败返回 {"error"}。
pub fn microsoft_fetch_profile(microsoft_access_token: String) -> String {
    // 1) Xbox Live 用户令牌。
    let xbl_body = json!({
        "Properties": {
            "AuthMethod": "RPS",
            "SiteName": "user.auth.xboxlive.com",
            "RpsTicket": format!("d={microsoft_access_token}"),
        }
    })
    .to_string();
    let (code, text) = match http_post(
        "https://user.auth.xboxlive.com/user/authenticate",
        "application/json",
        &xbl_body,
        &[("x-xbl-contract-version", "1")],
    ) {
        Ok(ok) => ok,
        Err(e) => return json!({"error": e}).to_string(),
    };
    if code != 200 {
        return json!({"error": format!("Xbox Live 认证失败（HTTP {code}）: {text}")}).to_string();
    }
    let (xbl_token, xbl_uhs) = match json_parse(&text).ok().and_then(|v| {
        Some((
            v["Token"].as_str()?.to_string(),
            v["DisplayClaims"]["xui"][0]["uhs"].as_str()?.to_string(),
        ))
    }) {
        Some(pair) => pair,
        None => return json!({"error": "Xbox Live 响应缺少 Token / uhs"}).to_string(),
    };

    // 2) XSTS 令牌。
    let xsts_body = json!({
        "Properties": {
            "SandboxId": "RETAIL",
            "UserTokens": [xbl_token],
        }
    })
    .to_string();
    let (code, text) = match http_post(
        "https://xsts.auth.xboxlive.com/xsts/authorize",
        "application/json",
        &xsts_body,
        &[("x-xbl-contract-version", "1")],
    ) {
        Ok(ok) => ok,
        Err(e) => return json!({"error": e}).to_string(),
    };
    if code != 200 {
        let xerr = json_parse(&text).ok().and_then(|v| v["XErr"].as_i64()).unwrap_or(0);
        let hint = match xerr {
            2148916233 => "该微软账户没有关联 Xbox 账户",
            2148916236 => "该账户所在地区不支持 Xbox 登录",
            2148916237 => "该账户需要家长/成人验证后才能登录",
            2148916238 => "该账户未通过 Xbox 权限检查（可能未满年龄要求）",
            _ => "XSTS 授权失败",
        };
        return json!({"error": format!("{hint}（XErr {xerr}）")}).to_string();
    }
    let (xsts_token, xsts_uhs) = match json_parse(&text).ok().and_then(|v| {
        Some((
            v["Token"].as_str()?.to_string(),
            v["DisplayClaims"]["xui"][0]["uhs"].as_str()?.to_string(),
        ))
    }) {
        Some(pair) => pair,
        None => return json!({"error": "XSTS 响应缺少 Token / uhs"}).to_string(),
    };

    // 3) 换取 Minecraft 服务令牌。
    let identity = json!({"identityToken": format!("XBL3.0 x={xsts_uhs};{xsts_token}")}).to_string();
    let (code, text) = match http_post(
        "https://api.minecraftservices.com/login_with_xbox",
        "application/json",
        &identity,
        &[],
    ) {
        Ok(ok) => ok,
        Err(e) => return json!({"error": e}).to_string(),
    };
    if code != 200 {
        return json!({"error": format!("Minecraft 登录失败（HTTP {code}）: {text}")}).to_string();
    }
    let mc_token = match json_parse(&text).ok().and_then(|v| v["access_token"].as_str().map(|s| s.to_string())) {
        Some(t) => t,
        None => return json!({"error": "Minecraft 登录响应缺少 access_token"}).to_string(),
    };

    // 4) 拉取档案（含激活皮肤地址）。
    let (code, text) = match http_get_bearer("https://api.minecraftservices.com/minecraft/profile", &mc_token) {
        Ok(ok) => ok,
        Err(e) => return json!({"error": e}).to_string(),
    };
    if code != 200 {
        return json!({"error": format!("拉取 Minecraft 档案失败（HTTP {code}）: {text}")}).to_string();
    }
    match json_parse(&text).ok().and_then(|v| {
        Some((
            v["id"].as_str()?.to_string(),
            v["name"].as_str()?.to_string(),
        ))
    }) {
        Some((id, name)) => {
            let skin_url = v_or_null_skin(&text);
            json!({
                "id": id,
                "name": name,
                "mc_access_token": mc_token,
                "skin_url": skin_url,
            })
            .to_string()
        }
        None => json!({"error": "Minecraft 档案响应缺少 id / name（账户可能未购买 Minecraft）"}).to_string(),
    }
}

/// 从 profile 文本中提取激活皮肤的 URL（皮肤服务器地址统一换成 https）。
fn v_or_null_skin(profile_text: &str) -> Value {
    let parsed = match json_parse(profile_text) {
        Ok(v) => v,
        Err(_) => return Value::Null,
    };
    let skins = parsed["skins"].as_array();
    if let Some(skins) = skins {
        let active = skins
            .iter()
            .find(|s| s["state"].as_str() == Some("ACTIVE"))
            .or_else(|| skins.first());
        if let Some(url) = active.and_then(|s| s["url"].as_str()) {
            return Value::String(url.replacen("http://", "https://", 1));
        }
    }
    Value::Null
}

/// 第三方（authlib-injector / yggdrasil）验证服务器登录。
/// 成功返回 {"id","name","access_token","skin_url"}（skin_url 尽力获取，可能为 null），失败返回 {"error"}。
pub fn third_party_authenticate(api_root: String, username: String, password: String) -> String {
    let root = api_root.trim().trim_end_matches('/').to_string();
    if root.is_empty() {
        return json!({"error": "请填写验证服务器的 API 根地址"}).to_string();
    }
    let body = json!({
        "agent": {"name": "MinecraftLauncher", "version": 1},
        "username": username,
        "password": password,
        "clientToken": new_client_token(),
        "requestUser": true,
    })
    .to_string();
    let (code, text) = match http_post(&format!("{root}/authserver/authenticate"), "application/json", &body, &[]) {
        Ok(ok) => ok,
        Err(e) => return json!({"error": e}).to_string(),
    };
    if code != 200 {
        let msg = json_parse(&text)
            .ok()
            .and_then(|v| v["errorMessage"].as_str().map(|s| s.to_string()))
            .unwrap_or_else(|| format!("HTTP {code}: {text}"));
        return json!({"error": format!("第三方服务器登录失败: {msg}")}).to_string();
    }
    let parsed = match json_parse(&text) {
        Ok(v) => v,
        Err(e) => return json!({"error": e}).to_string(),
    };
    let access_token = match parsed["accessToken"].as_str() {
        Some(t) => t.to_string(),
        None => return json!({"error": "服务器响应缺少 accessToken"}).to_string(),
    };
    let (id, name) = match parsed["selectedProfile"].as_object().and_then(|p| {
        Some((
            p.get("id")?.as_str()?.to_string(),
            p.get("name")?.as_str()?.to_string(),
        ))
    }) {
        Some(pair) => pair,
        None => {
            return json!({"error": "该账号在此服务器上没有关联的 Minecraft 档案（selectedProfile 为空）"}).to_string()
        }
    };
    let skin_url = fetch_yggdrasil_skin(&root, &id, &name);
    json!({
        "id": id,
        "name": name,
        "access_token": access_token,
        "skin_url": skin_url,
    })
    .to_string()
}

/// 尽力获取第三方档案的皮肤地址：先走 authlib-injector 的 /minecraft/profile/{uuid}，
/// 失败再回退传统 yggdrasil 的 /api/profiles/minecraft。任何失败都返回 null。
fn fetch_yggdrasil_skin(root: &str, uuid: &str, name: &str) -> Value {
    let extract = |text: &str| -> Option<String> {
        let v = json_parse(text).ok()?;
        let props = v["properties"].as_array()?;
        let tex = props.iter().find(|p| p["name"].as_str() == Some("textures"))?;
        let decoded = BASE64.decode(tex["value"].as_str()?).ok()?;
        let tex_json: Value = serde_json::from_slice(&decoded).ok()?;
        tex_json["textures"]["SKIN"]["url"].as_str().map(|s| s.to_string())
    };
    // 1) authlib-injector 扩展接口。
    if let Ok((200, text)) = http_get_plain(&format!("{root}/minecraft/profile/{uuid}")) {
        if let Some(url) = extract(&text) {
            return Value::String(url);
        }
    }
    // 2) 传统 yggdrasil 批量查询。
    if let Ok((200, text)) = http_post(
        &format!("{root}/api/profiles/minecraft"),
        "application/json",
        &json!([name]).to_string(),
        &[],
    ) {
        if let Ok(v) = json_parse(&text) {
            if let Some(first) = v.as_array().and_then(|a| a.first()) {
                let props_text = json!(first).to_string();
                if let Some(url) = extract(&props_text) {
                    return Value::String(url);
                }
            }
        }
    }
    Value::Null
}

/// 不带鉴头的 GET（用于 yggdrasil 档案接口）。
fn http_get_plain(url: &str) -> Result<(u16, String), String> {
    match ureq::get(url)
        .set("User-Agent", DEFAULT_UA)
        .set("Accept", "application/json")
        .timeout(Duration::from_secs(30))
        .call()
    {
        Ok(resp) => Ok((resp.status(), resp.into_string().map_err(|e| e.to_string())?)),
        Err(ureq::Error::Status(code, resp)) => {
            let text = resp.into_string().unwrap_or_default();
            Ok((code, text))
        }
        Err(e) => Err(format!("网络请求失败: {e}")),
    }
}

/// 读取本地账号：~/.omcl/accounts.json，格式 {"currentUuid": "...", "accounts": [...]}。
/// 文件不存在时返回 "[]" 的包装对象 {"currentUuid": null, "accounts": []}。
pub fn accounts_load() -> String {
    match accounts_path() {
        Ok(path) => match std::fs::read_to_string(path) {
            Ok(text) => match json_parse(&text) {
                Ok(v) => v.to_string(),
                Err(e) => json!({"currentUuid": Value::Null, "accounts": [], "error": format!("账号文件损坏，已返回空列表: {e}")}).to_string(),
            },
            Err(_) => json!({"currentUuid": Value::Null, "accounts": []}).to_string(),
        },
        Err(e) => json!({"currentUuid": Value::Null, "accounts": [], "error": e}).to_string(),
    }
}

/// 保存本地账号（参数为 {"currentUuid": "...", "accounts": [...]} 的 JSON 文本）。
/// 成功返回 "ok"，失败返回 {"error"}。
pub fn accounts_save(accounts_json: String) -> String {
    let parsed = match json_parse(&accounts_json) {
        Ok(v) => v,
        Err(e) => return json!({"error": format!("账号数据不是合法 JSON: {e}")}).to_string(),
    };
    if parsed["accounts"].as_array().is_none() {
        return json!({"error": "账号数据缺少 accounts 数组"}).to_string();
    }
    let path = match accounts_path() {
        Ok(p) => p,
        Err(e) => return json!({"error": e}).to_string(),
    };
    if let Some(dir) = path.parent() {
        if let Err(e) = std::fs::create_dir_all(dir) {
            return json!({"error": format!("无法创建账号目录: {e}")}).to_string();
        }
    }
    match std::fs::write(&path, parsed.to_string()) {
        Ok(_) => "ok".to_string(),
        Err(e) => json!({"error": format!("写入账号文件失败: {e}")}).to_string(),
    }
}
