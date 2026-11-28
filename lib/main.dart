import 'package:material_ui/material_ui.dart';
import 'package:omcl/index.dart';
import 'package:omcl/src/rust/frb_generated.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化 Rust 核心（本阶段只做页面搭建，暂不调用具体的 Rust 功能）。
  await RustLib.init();

  // 桌面窗口初始化：隐藏系统原生标题栏（由自定义标题栏接管拖动），
  // 设置初始尺寸与最小尺寸；隐藏标题栏后窗口仍保持可调节大小。
  final window = WindowManager.instance.getCurrent();
  if (window != null) {
    window.titleBarStyle = TitleBarStyle.hidden;
    // nativeapi 的 Size 与 Flutter 的 Size 是不同类型，用 toNative() 转换。
    window.minimumSize = const Size(820, 560).toNative();
    window.setSize(const Size(1100, 720).toNative(), false);
    window.focus();
  }

  runApp(const OmclApp());
}

/// 应用根组件：注入 MD3 主题（亮 / 暗两套），并挂载主框架 [Index]。
class OmclApp extends StatelessWidget {
  const OmclApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OMCL',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      builder: (context, child) {
        // 无边框窗口的虚拟边框：提供窗口阴影与边缘缩放把手（Linux 等平台）。
        return VirtualWindowFrame(child: child ?? const SizedBox.shrink());
      },
      home: const Index(),
    );
  }
}

/// 基于 MD3 规范生成主题：由种子色派生出完整的 ColorScheme 色板。
ThemeData _buildTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF4C6FB1),
    brightness: brightness,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
  );
}
