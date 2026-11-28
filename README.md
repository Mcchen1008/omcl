# OMCL

OMCL（oh Minecraft Launch）是一个基于 Flutter 的 Minecraft 启动器项目，核心逻辑计划由 Rust 实现，通过 flutter_rust_bridge 接入 Flutter 层。

> **⚠️ 请注意：本项目目前仅为原型 demo，不能正常使用。** 界面仍处于测试阶段，除主页有初步布局外，其余页面均为占位实现，不含任何真实的 Minecraft 启动、下载、登录或版本管理逻辑，请勿将其用于实际游玩。

## 项目简介

OMCL 的目标是做一个桌面端 Minecraft 启动器，当前阶段只搭建了 Material Design 3（MD3）风格的桌面壳：顶部自定义标题栏、左侧窄条图标侧边栏、右侧内容区，以及六个页面（主页已做初步布局，其余五个仍为占位）。Rust 核心已通过 flutter_rust_bridge 生成接入层，但尚未承载业务功能。

## 当前功能

- **自定义标题栏**（`lib/widgets/custom_title_bar.dart`）：
  - 整个标题栏可拖动窗口；右侧提供「最小化」「关闭」两个窗口控制按钮（按设计不提供最大化按钮）；
  - 左侧圆形 logo 已接入图标资源：优先加载 `assets/icons/svg/` 下的 SVG 图标（flutter_svg 渲染），无 SVG 时回退 `assets/icons/png/` 下的 PNG 图标，两者都没有时显示内置 Material 图标；
  - 图标在 48 高的标题栏内以 28×28 方框、`BoxFit.contain` 方式缩放，按标题栏高度适配、保持清晰不变形；
  - **这些图标仅用于标题栏内的展示**，不是应用启动图标、桌面图标或任务栏图标，Android / iOS / Windows / macOS / Linux 等平台的原生图标配置未被修改。
- **侧边栏与页面联动**：6 个侧边栏项（主页 / 用户管理 / 版本管理 / 下载 / 设置 / 任务）切换右侧对应页面，带 MD3 选中指示器、悬停态与切换动画。
- **主页**（`lib/pages/home_page.dart`）：左右两列的启动器主屏幕，暂时全部为占位：
  - 左侧大框「公告」（Markdown 渲染）：使用 `flutter_markdown` 渲染公告文本，当前为临时测试数据；
  - 右侧大框「运行器」，自上而下放置：
    - 「选择账号」：展示当前登录状态（未登录），等待账号系统接入；
    - 「选择版本」：等待版本管理接入；
    - 「启动游戏」按钮：等待 Rust 启动逻辑接入。
- **主题**：MD3 亮 / 暗主题，支持 dynamic_color 跟随系统强调色（不支持时回退种子色）。
- **Rust 核心接入**：flutter_rust_bridge 初始化已在入口完成，`rust/` 与 `rust_builder/` 为生成的基础设施。

## 构建与运行

前置要求：Flutter SDK（`environment: sdk ^3.14.0`）、对应平台桌面端工具链（Windows 需 Visual Studio，Linux 需 GTK 开发包，macOS 需 Xcode），以及 Rust 工具链（flutter_rust_bridge 构建 rust_builder 需要）。

```bash
# 拉取依赖
flutter pub get

# 直接运行（桌面端）
flutter run -d windows   # 或 -d linux / -d macos

# 静态检查与测试
flutter analyze
flutter test test/index_widget_test.dart   # 需要 GTK 桌面环境
```

标题栏图标：把 SVG 图标放进 `assets/icons/svg/`、PNG 图标放进 `assets/icons/png/`（文件名不限，目录已在 `pubspec.yaml` 中声明），运行 `flutter pub get` 后即可在标题栏显示；不需要改动任何代码。

## 技术栈

| 层 | 技术 |
| --- | --- |
| UI 框架 | Flutter（Material Design 3） |
| 状态与布局 | 原生 StatefulWidget / StatelessWidget（无额外状态管理库） |
| 桌面窗口 | window_manager（隐藏原生标题栏、自定义标题栏拖动与窗口控制） |
| 图标渲染 | flutter_svg（SVG）+ Flutter 内置 Image（PNG） |
| 动态取色 | dynamic_color |
| Markdown 渲染 | flutter_markdown（公告区） |
| 核心逻辑 | Rust，经 flutter_rust_bridge 2.x 接入（目前仅基础设施） |

代码结构：

- `lib/main.dart` — 应用入口：初始化 Rust 核心与桌面窗口
- `lib/index.dart` — 主框架 `Index`：组合标题栏、侧边栏、内容区，维护「当前选中项」状态
- `lib/widgets/custom_title_bar.dart` — 自定义标题栏 `CustomTitleBar`（含图标加载逻辑）
- `lib/widgets/side_nav.dart` — 侧边栏 `SideNav`
- `lib/widgets/content_area.dart` — 内容区 `ContentArea`
- `lib/pages/home_page.dart` — 主页：左右两列的启动器主屏幕（占位）
- `lib/pages/home_announcement_panel.dart` — 左侧公告面板（Markdown 渲染，临时测试数据）
- `lib/pages/home_launcher_panel.dart` — 右侧运行器面板（账号 / 版本 / 启动按钮）
- `lib/pages/` — 其余 5 个占位页面（用户管理 / 版本管理 / 下载 / 设置 / 任务）
- `assets/icons/svg/`、`assets/icons/png/` — 标题栏展示用图标目录

## 已知限制

- **仅为原型 demo，不能正常使用**：页面均为占位或演示数据，没有真实的启动器逻辑（无法下载 Minecraft、无法登录账户、无法启动游戏）。
- **主页为占位布局**：左侧公告框（Markdown 渲染）和右侧运行器框（账号 / 版本 / 启动按钮）均无真实数据源，仅在桌面端展示占位效果。
- 仅搭建并测试了桌面端壳；Android / iOS 等移动端目录虽由模板生成，但未做适配验证。
- Rust 核心尚无业务功能，只有 flutter_rust_bridge 生成的桥接样板代码。
- 标题栏图标目录已放入 `converted.svg` 与 `converted.png`（标题栏优先显示 SVG）；若目录为空，标题栏自动回退到内置 Material 图标。
- 公告区使用的 `flutter_markdown` 包官方已停止维护，后续如有需要可迁移到社区分支。
- 未提供最大化按钮，窗口最大化 / 还原行为尚未设计。

## 反馈

如有问题或建议，欢迎在本仓库提交 [Issue](https://github.com/Mcchen1008/omcl/issues)，或提交 Pull Request；请在反馈中说明运行的操作系统、Flutter 版本与复现步骤。
