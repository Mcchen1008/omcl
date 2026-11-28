import 'package:material_ui/material_ui.dart';

import 'home_announcement_panel.dart';
import 'home_launcher_panel.dart';

/// 主页（启动器主屏幕）。
///
/// 布局（左右两列）：
///
/// ┌───────────────────────────┬─────────────┐
/// │                           │             │
/// │   公告（Markdown 渲染）     │   选择账号   │
/// │   （占位公告数据，稍后接入）  │   （占位，   │
/// │                           │    等待接入）  │
/// │                           │             │
/// │                           │   选择版本    │
/// │                           │   （占位，   │
/// │                           │    等待接入）  │
/// │                           │             │
/// │                           │   启动游戏    │
/// │                           │   （按钮，   │
/// │                           │    占位无逻辑） │
/// │                           │             │
/// └───────────────────────────┴─────────────┘
///
/// 左侧公告 + 右侧一个容器（账号 / 版本 / 启动），
/// 目前全部为占位，未接入任何真实逻辑。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 左边：公告（Markdown 渲染，临时测试数据）。
          Expanded(
            flex: 2,
            child: HomeAnnouncementPanel(
              content: '''
# 📢 OMCL 公告

## 版本更新

欢迎使用 **OMCL**（Open Minecraft Launcher）原型启动器，当前为 **v0.1.0** 开发版。

## 当前状态

⚠️ 本项目目前仅为 **原型 demo**，不能正常使用：

1. 所有页面均为占位实现，不含任何真实的 Minecraft 启动、下载、登录或版本管理逻辑；
2. 请勿将其用于实际游玩。

## 技术栈

| 层 | 技术 |
| --- | --- |
| UI 框架 | Flutter（Material Design 3） |
| 核心逻辑 | Rust（`flutter_rust_bridge`，接入中） |

> 💡 公告内容使用 Markdown 渲染（`flutter_markdown`），
> 数据源待后续接入。

---

*本页面内容为临时测试数据，上线前会被真实公告数据流替换。*
''',
            ),
          ),
          const SizedBox(width: 16),
          // 右边：账号选择 + 版本选择 + 启动按钮。
          Expanded(
            flex: 1,
            child: HomeLauncherPanel(),
          ),
        ],
      ),
    );
  }
}
