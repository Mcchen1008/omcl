# omcl

Flutter 桌面应用（含 Rust 核心，通过 flutter_rust_bridge 接入）。

## 界面结构（MD3 桌面壳，本阶段仅页面搭建）

整体布局：顶部自定义标题栏 + 左侧窄条图标侧边栏 + 右侧内容区，全部拆分为独立类：

- `lib/main.dart` — 应用入口：初始化 Rust 核心与桌面窗口（隐藏原生标题栏、可拖动、可调节大小），注入 MD3 亮 / 暗主题
- `lib/index.dart` — 主框架 `Index`：组合标题栏、侧边栏、内容区，维护「当前选中项」状态
- `lib/widgets/custom_title_bar.dart` — 自定义标题栏 `CustomTitleBar`：整个标题栏可拖动窗口，仅含「最小化」「关闭」两个按钮（无最大化按钮）
- `lib/widgets/side_nav.dart` — 侧边栏 `SideNav`：窄条仅容纳图标，上方 5 个（主页 / 用户管理 / 版本管理 / 下载 / 设置）、下方 1 个（任务），带 MD3 选中指示器与悬停态
- `lib/widgets/content_area.dart` — 内容区 `ContentArea`：展示当前选中侧边栏项对应的页面，联动切换
- `lib/pages/` — 6 个占位页面（`HomePage` / `AccountPage` / `VersionPage` / `DownloadPage` / `SettingsPage` / `TaskPage`），仅显示占位说明文字，不实现实际逻辑

## 验证

- `flutter analyze` — 0 issues
- `flutter test test/index_widget_test.dart` — 侧边栏 6 图标存在性与页面联动切换的 widget 测试（需要带 GTK 开发包的桌面环境运行）
- `flutter run -d windows`（或 `-d linux` / `-d macos`）— 直接运行

## Getting Started

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
