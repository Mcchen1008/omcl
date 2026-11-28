import 'package:dynamic_color/dynamic_color.dart';
// dynamic_color 插件基于 SDK 的 flutter/material 类型提供动态取色；
// 此处导入仅用于类型适配——material_ui 与 flutter/material 的 ColorScheme
// 是两个不同的类（见 _schemeFromDynamic）。
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as fm;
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

/// 应用根组件：注入 Material You 主题（亮 / 暗两套），并挂载主框架 [Index]。
///
/// 通过 [DynamicColorBuilder] 接入 Material You 动态取色：
/// 在支持读取系统强调色的平台上（Windows 10+ / 支持 GTK 主题的桌面环境）
/// 跟随系统取色；不支持时回退到「橙黄 × vibrant」鲜活暖色配色（见
/// [_seedSchemeLight] / [_seedSchemeDark]）。
class OmclApp extends StatelessWidget {
  const OmclApp({super.key});

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      // DynamicColorBuilder 回调中的 ColorScheme 是 SDK（flutter/material）的类型，
      // 与 material_ui 的 ColorScheme 是两个不同的类，需要经 [_schemeFromDynamic] 适配。
      builder: (fm.ColorScheme? lightDynamic, fm.ColorScheme? darkDynamic) {
        return MaterialApp(
          title: 'OMCL',
          debugShowCheckedModeBanner: false,
          theme: _buildTheme(
            lightDynamic != null
                ? _schemeFromDynamic(lightDynamic)
                : _seedSchemeLight,
          ),
          darkTheme: _buildTheme(
            darkDynamic != null
                ? _schemeFromDynamic(darkDynamic)
                : _seedSchemeDark,
          ),
          themeMode: ThemeMode.system,
          builder: (context, child) {
            // 无边框窗口的虚拟边框：提供窗口阴影与边缘缩放把手（Linux 等平台）。
            return VirtualWindowFrame(child: child ?? const SizedBox.shrink());
          },
          home: const Index(),
        );
      },
    );
  }
}

/// 默认展示的「鲜活年轻」配色：橙黄种子 + vibrant 方案变体
/// （主色 #8E4E00，亮色表面为奶油暖白、容器带蜜桃橙晕染，
/// 三级色为阳光黄；暗色模式下主色为亮橙 #FFB778）。
/// 在不支持系统动态取色的平台上使用；支持时仍优先跟随系统取色。
final ColorScheme _seedSchemeLight = ColorScheme.fromSeed(
  seedColor: Color(0xFFFF9100),
  brightness: Brightness.light,
  dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
);
final ColorScheme _seedSchemeDark = ColorScheme.fromSeed(
  seedColor: Color(0xFFFF9100),
  brightness: Brightness.dark,
  dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
);

/// 基于 MD3 规范生成主题。
ThemeData _buildTheme(ColorScheme colorScheme) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
  );
}

/// 把 dynamic_color 读取的系统动态配色（flutter/material 的 ColorScheme）
/// 适配为 material_ui 的 ColorScheme：
/// 将全部色角色作为 fromSeed 的显式覆盖传入——显式传入的角色会被原样采用，
/// 因此映射结果与系统取色完全一致。
ColorScheme _schemeFromDynamic(fm.ColorScheme dynamicScheme) {
  return ColorScheme.fromSeed(
    seedColor: dynamicScheme.primary,
    brightness: dynamicScheme.brightness,
    primary: dynamicScheme.primary,
    onPrimary: dynamicScheme.onPrimary,
    primaryContainer: dynamicScheme.primaryContainer,
    onPrimaryContainer: dynamicScheme.onPrimaryContainer,
    primaryFixed: dynamicScheme.primaryFixed,
    primaryFixedDim: dynamicScheme.primaryFixedDim,
    onPrimaryFixed: dynamicScheme.onPrimaryFixed,
    onPrimaryFixedVariant: dynamicScheme.onPrimaryFixedVariant,
    secondary: dynamicScheme.secondary,
    onSecondary: dynamicScheme.onSecondary,
    secondaryContainer: dynamicScheme.secondaryContainer,
    onSecondaryContainer: dynamicScheme.onSecondaryContainer,
    secondaryFixed: dynamicScheme.secondaryFixed,
    secondaryFixedDim: dynamicScheme.secondaryFixedDim,
    onSecondaryFixed: dynamicScheme.onSecondaryFixed,
    onSecondaryFixedVariant: dynamicScheme.onSecondaryFixedVariant,
    tertiary: dynamicScheme.tertiary,
    onTertiary: dynamicScheme.onTertiary,
    tertiaryContainer: dynamicScheme.tertiaryContainer,
    onTertiaryContainer: dynamicScheme.onTertiaryContainer,
    tertiaryFixed: dynamicScheme.tertiaryFixed,
    tertiaryFixedDim: dynamicScheme.tertiaryFixedDim,
    onTertiaryFixed: dynamicScheme.onTertiaryFixed,
    onTertiaryFixedVariant: dynamicScheme.onTertiaryFixedVariant,
    error: dynamicScheme.error,
    onError: dynamicScheme.onError,
    errorContainer: dynamicScheme.errorContainer,
    onErrorContainer: dynamicScheme.onErrorContainer,
    outline: dynamicScheme.outline,
    outlineVariant: dynamicScheme.outlineVariant,
    surface: dynamicScheme.surface,
    onSurface: dynamicScheme.onSurface,
    surfaceDim: dynamicScheme.surfaceDim,
    surfaceBright: dynamicScheme.surfaceBright,
    surfaceContainerLowest: dynamicScheme.surfaceContainerLowest,
    surfaceContainerLow: dynamicScheme.surfaceContainerLow,
    surfaceContainer: dynamicScheme.surfaceContainer,
    surfaceContainerHigh: dynamicScheme.surfaceContainerHigh,
    surfaceContainerHighest: dynamicScheme.surfaceContainerHighest,
    onSurfaceVariant: dynamicScheme.onSurfaceVariant,
    inverseSurface: dynamicScheme.inverseSurface,
    onInverseSurface: dynamicScheme.onInverseSurface,
    inversePrimary: dynamicScheme.inversePrimary,
    shadow: dynamicScheme.shadow,
    scrim: dynamicScheme.scrim,
    surfaceTint: dynamicScheme.surfaceTint,
  );
}
