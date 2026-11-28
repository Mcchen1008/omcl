import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

/// 自定义标题栏：
/// - 整个标题栏区域包在 [DragToMoveArea] 中，按住拖动即可移动窗口；
/// - 仅包含「最小化」「关闭」两个按钮（按需求不提供最大化按钮）；
/// - 高度 48，使用 MD3 表面配色与状态层（state layer）悬停反馈。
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

/// 标题栏操作按钮：悬停时显示状态层；
/// 关闭按钮遵循桌面惯例，悬停时为红色背景、白色图标。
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
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final Color background;
    final Color iconColor;
    if (widget.isCloseButton && _hovering) {
      background = const Color(0xFFE81123); // 桌面惯例：关闭按钮悬停红色
      iconColor = Colors.white;
    } else if (_hovering) {
      background = colorScheme.onSurface.withValues(alpha: 0.08); // MD3 状态层
      iconColor = colorScheme.onSurface;
    } else {
      background = Colors.transparent;
      iconColor = colorScheme.onSurfaceVariant;
    }
    return Tooltip(
      message: widget.tooltip,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (hovering) => setState(() => _hovering = hovering),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 46,
          height: CustomTitleBar.height,
          color: background,
          child: Icon(widget.icon, size: 18, color: iconColor),
        ),
      ),
    );
  }
}
