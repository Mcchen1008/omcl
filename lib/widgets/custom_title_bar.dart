import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

/// 自定义标题栏：
/// - 整个标题栏区域包在 [DragToMoveArea] 中，按住拖动即可移动窗口；
/// - 仅包含「最小化」「关闭」两个圆形按钮（按需求不提供最大化按钮），
///   参照 HMCL / PCL2 的圆形按钮观感，配色与状态层遵循 MD3 规范；
/// - 高度 48，使用 MD3 表面配色。
class CustomTitleBar extends StatelessWidget {
  const CustomTitleBar({super.key});

  /// 标题栏高度。
  static const double height = 48;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DragToMoveArea(
      child: Container(
        height: height,
        color: theme.colorScheme.surface,
        child: Row(
          children: [
            const SizedBox(width: 16),
            // 应用名称（仅展示，不参与拖动以外的交互）。
            Text(
              'OMCL',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                letterSpacing: 0.15,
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
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

/// 获取当前桌面窗口；在非桌面环境（如 widget 测试）中返回 null。
Window? get currentDesktopWindow => WindowManager.instance.getCurrent();

/// 标题栏操作按钮：MD3 filled-tonal 图标按钮样式的圆形按钮，
/// 始终显示圆形底色，悬停 / 按下时叠加 MD3 状态层（8% / 12%）；
/// 关闭按钮遵循桌面惯例，悬停时为红色圆形、白色图标。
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
  /// 圆形按钮直径（对应 MD3 tonal icon button 的视觉尺寸）。
  static const double _diameter = 36;

  /// 按钮占位宽度（含左右留白，保证相邻圆形之间有间距）。
  static const double _slotWidth = 44;

  bool _hovering = false;
  bool _pressing = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // 基础配色：MD3 filled-tonal 图标按钮（secondaryContainer / onSecondaryContainer）。
    Color background = colorScheme.secondaryContainer;
    Color iconColor = colorScheme.onSecondaryContainer;

    if (widget.isCloseButton && (_hovering || _pressing)) {
      // 关闭按钮悬停：桌面惯例红色圆形（参照 PCL2），白色图标。
      background = const Color(0xFFE81123);
      iconColor = Colors.white;
    } else {
      // MD3 状态层：悬停 8%、按下 12%，叠加在 tonal 底色之上。
      final double overlay =
          _pressing ? 0.12 : (_hovering ? 0.08 : 0.0);
      if (overlay > 0) {
        background = Color.alphaBlend(
          colorScheme.onSecondaryContainer.withValues(alpha: overlay),
          background,
        );
      }
    }

    return Tooltip(
      message: widget.tooltip,
      child: SizedBox(
        width: _slotWidth,
        height: CustomTitleBar.height,
        child: Center(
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
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOutCubic,
                width: _diameter,
                height: _diameter,
                decoration: BoxDecoration(
                  shape: BoxShape.circle, // 圆形按钮
                  color: background,
                ),
                child: Icon(widget.icon, size: 18, color: iconColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
