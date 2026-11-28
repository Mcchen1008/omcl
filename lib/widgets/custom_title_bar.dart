import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

/// 自定义标题栏（Material You 风格）：
/// - 左侧为圆形应用 logo（启动时带一次性回弹入场动画）与应用名、当前页面名；
/// - 整个标题栏区域包在 [DragToMoveArea] 中，按住拖动即可移动窗口；
/// - 右侧仅含「最小化」「关闭」两个圆形按钮（按需求不提供最大化按钮）：
///   静止时透明、悬停时圆形状态层带回弹浮现（MD3 状态层 8%），
///   按下整体微缩（MD3 触感反馈），关闭按钮悬停为红色圆（桌面惯例）；
/// - 高度 48，表面使用 surfaceContainerLow 与内容区形成两层色阶。
///
/// 性能说明：所有动画均为一次性入场或悬停事件触发的隐式动画
/// （透明度 / 缩放 / 颜色，不触发连续重绘），空闲时零开销。
class CustomTitleBar extends StatelessWidget {
  const CustomTitleBar({super.key, required this.pageLabel});

  /// 当前选中的页面名（切换页面时带轻微淡入动画更新）。
  final String pageLabel;

  /// 标题栏高度。
  static const double height = 48;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: height,
      color: theme.colorScheme.surfaceContainerLow,
      // 标题栏整体的一次性入场动画：淡入 + 轻微下落。
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, -6 * (1 - t)),
            child: child,
          ),
        ),
        child: DragToMoveArea(
          child: Row(
            children: [
              const SizedBox(width: 12),
              const _AppLogo(),
              const SizedBox(width: 10),
              Text(
                'OMCL',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.15,
                ),
              ),
              const SizedBox(width: 8),
              // 当前页面名：切换时淡入 + 轻微上滑。
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic.flipped,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: Text(
                  pageLabel,
                  key: ValueKey<String>(pageLabel),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
              const Spacer(),
              _CaptionButton(
                icon: Icons.minimize,
                tooltip: '最小化',
                onTap: () => currentDesktopWindow?.minimize(),
              ),
              _CaptionButton(
                icon: Icons.close,
                tooltip: '关闭',
                isCloseButton: true,
                onTap: () => currentDesktopWindow?.close(),
              ),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// 获取当前桌面窗口；在非桌面环境（如 widget 测试）中返回 null。
Window? get currentDesktopWindow => WindowManager.instance.getCurrent();

/// 圆形应用 logo：
/// - 优先加载 `assets/icons/svg/` 下的 SVG 图标（按 AssetManifest 自动发现）；
/// - 无 SVG 时回退到 `assets/icons/png/` 下的 PNG 图标；
/// - 两者都不存在时使用内置的主色圆底 + Material 图标；
/// - 图标在固定方框内以 contain 方式缩放，保持清晰不变形，
///   尺寸按标题栏高度（48）适配，启动时一次性回弹放大。
class _AppLogo extends StatelessWidget {
  const _AppLogo();

  /// 标题栏内 logo 方框边长（标题栏高 48，留出上下呼吸空间）。
  static const double _logoSize = 28;

  /// 图标在方框内的内边距（SVG/PNG 图标留少量空隙，视觉与圆底版一致）。
  static const EdgeInsets _iconPadding = EdgeInsets.all(4);

  /// 在资源清单中按优先级查找 logo 图标：先 SVG，后 PNG。
  /// 找不到（目录为空 / 清单加载失败）时返回 null，走内置图标回退。
  static Future<String?> _resolveLogoAsset() async {
    try {
      final AssetManifest manifest =
          await AssetManifest.loadFromAssetBundle(rootBundle);
      final List<String> assets = manifest.listAssets().toList()..sort();
      for (final String path in assets) {
        if (path.startsWith('assets/icons/svg/') && path.endsWith('.svg')) {
          return path;
        }
      }
      for (final String path in assets) {
        if (path.startsWith('assets/icons/png/') &&
            (path.endsWith('.png') || path.endsWith('.webp') ||
                path.endsWith('.jpg'))) {
          return path;
        }
      }
    } catch (_) {
      // 资源清单不可用（如部分测试环境）时静默回退到内置图标。
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.5, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: SizedBox(
        width: _logoSize,
        height: _logoSize,
        child: FutureBuilder<String?>(
          future: _resolveLogoAsset(),
          builder: (context, snapshot) {
            final String? assetPath = snapshot.data;
            if (assetPath == null) {
              // 回退：主色圆底 + 白色手柄图标。
              return Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.primary,
                ),
                child: Icon(
                  Icons.sports_esports_rounded,
                  size: 15,
                  color: colorScheme.onPrimary,
                ),
              );
            }
            // 命中 SVG / PNG：contain 缩放，保持清晰不变形。
            final Widget icon = assetPath.endsWith('.svg')
                ? SvgPicture.asset(
                    assetPath,
                    fit: BoxFit.contain,
                  )
                : Image.asset(
                    assetPath,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                  );
            return Padding(
              padding: _iconPadding,
              child: icon,
            );
          },
        ),
      ),
    );
  }
}

/// 标题栏操作按钮（Material You 圆形图标按钮）：
/// - 静止：透明背景，图标 onSurfaceVariant；
/// - 悬停：圆形状态层以「缩放回弹 + 淡入」浮现，颜色为 onSurface 8%；
/// - 按下：状态层加深至 12%，整体微缩至 0.85 提供触感反馈；
/// - 关闭按钮：悬停 / 按下时为红色圆 + 白色图标（Windows / PCL2 惯例）。
class _CaptionButton extends StatefulWidget {
  const _CaptionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isCloseButton = false,
  });

  /// 按钮图标。
  final IconData icon;

  /// 悬停提示文字。
  final String tooltip;

  /// 点击回调（最小化 / 关闭）。
  final VoidCallback onTap;

  /// 是否为关闭按钮（决定悬停配色）。
  final bool isCloseButton;

  @override
  State<_CaptionButton> createState() => _CaptionButtonState();
}

class _CaptionButtonState extends State<_CaptionButton> {
  /// 命中区边长（留出呼吸空间）。
  static const double _slot = 42;

  /// 可见圆形直径。
  static const double _circle = 34;

  bool _hovering = false;
  bool _pressing = false;

  bool get _showCircle => _hovering || _pressing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // 圆形状态层颜色：关闭按钮悬停红色；其余为 MD3 状态层（8% / 12%）。
    final Color circleColor = widget.isCloseButton
        ? const Color(0xFFE81123)
        : colorScheme.onSurface.withValues(alpha: _pressing ? 0.12 : 0.08);

    // 图标颜色：关闭按钮悬停白色；普通按钮悬停时加深为 onSurface。
    final Color iconColor = widget.isCloseButton && _showCircle
        ? Colors.white
        : _showCircle
            ? colorScheme.onSurface
            : colorScheme.onSurfaceVariant;

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressing = true),
          onTapUp: (_) => setState(() => _pressing = false),
          onTapCancel: () => setState(() => _pressing = false),
          onTap: widget.onTap,
          child: SizedBox(
            width: _slot,
            height: CustomTitleBar.height,
            child: Center(
              // 按下整体微缩（仅 transform，不触发布局）。
              child: AnimatedScale(
                scale: _pressing ? 0.85 : 1,
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                child: SizedBox(
                  width: _circle,
                  height: _circle,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // 圆形状态层：出现时「回弹缩放 + 淡入」，消失时快速收起。
                      AnimatedScale(
                        scale: _showCircle ? 1 : 0.5,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        child: AnimatedOpacity(
                          opacity: _showCircle ? 1 : 0,
                          duration: const Duration(milliseconds: 120),
                          child: Container(
                            width: _circle,
                            height: _circle,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: circleColor,
                            ),
                          ),
                        ),
                      ),
                      Icon(widget.icon, size: 18, color: iconColor),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
