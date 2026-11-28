import 'package:material_ui/material_ui.dart';

/// 导航项数据模型（供侧边栏与标题栏共用）。
class NavItemData {
  const NavItemData({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  /// 未选中态图标（MD3 惯例：未选中使用 outlined 风格）。
  final IconData icon;

  /// 选中态图标（MD3 惯例：选中使用 filled 风格）。
  final IconData selectedIcon;

  /// 悬停提示文字（同时用作标题栏的页面名）。
  final String label;
}

/// 上方 5 个导航项：主页 → 用户管理 → 版本管理 → 下载 → 设置。
const List<NavItemData> sideNavItems = [
  NavItemData(icon: Icons.home_outlined, selectedIcon: Icons.home, label: '主页'),
  NavItemData(
    icon: Icons.manage_accounts_outlined,
    selectedIcon: Icons.manage_accounts,
    label: '用户管理',
  ),
  NavItemData(
    icon: Icons.layers_outlined,
    selectedIcon: Icons.layers,
    label: '版本管理',
  ),
  NavItemData(
    icon: Icons.download_outlined,
    selectedIcon: Icons.download,
    label: '下载',
  ),
  NavItemData(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: '设置',
  ),
];

/// 下方 1 个导航项：任务。
const NavItemData taskNavItem = NavItemData(
  icon: Icons.task_alt,
  selectedIcon: Icons.task_alt,
  label: '任务',
);

/// 左侧窄条侧边栏：只显示图标、不显示文字，宽度仅容纳图标。
///
/// 图标整体上下分布：上方 5 个，下方任务项通过 [Spacer] 推到底部。
///
/// Material You 交互细节：
/// - 选中项显示胶囊指示器（56×32，secondaryContainer），切换时以
///   「缩放回弹 + 淡入」出现 / 收起（easeOutBack，仅 transform 开销）；
/// - 图标在 outlined ↔ filled 之间交叉淡入 + 微缩放；
/// - 悬停时叠加 MD3 状态层（未选中 onSurface 8%，选中混入 onSecondaryContainer 8%）；
/// - 启动时各项按 60ms 间隔级联淡入（一次性入场动画）。
///
/// 性能说明：全部为事件触发的隐式动画（透明度 / 缩放 / 颜色），
/// 无连续循环动画，空闲时零开销。
class SideNav extends StatelessWidget {
  const SideNav({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  /// 当前选中项下标（0-5，与 [ContentArea] 的页面顺序一致）。
  final int selectedIndex;

  /// 选中项变化时触发的回调。
  final ValueChanged<int> onSelect;

  /// 侧边栏宽度：窄条，仅容纳图标。
  static const double railWidth = 72;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: railWidth,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Column(
        children: [
          const SizedBox(height: 12),
          // 上方 5 个图标：主页 → 用户管理 → 版本管理 → 下载 → 设置。
          for (var i = 0; i < sideNavItems.length; i++)
            _SideNavItem(
              data: sideNavItems[i],
              selected: i == selectedIndex,
              entranceIndex: i,
              onTap: () => onSelect(i),
            ),
          // 弹性间隔：把任务图标推到侧边栏底部。
          const Spacer(),
          _SideNavItem(
            data: taskNavItem,
            selected: selectedIndex == sideNavItems.length,
            entranceIndex: sideNavItems.length,
            onTap: () => onSelect(sideNavItems.length),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

/// 侧边栏单个图标项：带悬停态、选中态胶囊指示器与入场级联动画。
class _SideNavItem extends StatefulWidget {
  const _SideNavItem({
    required this.data,
    required this.selected,
    required this.entranceIndex,
    required this.onTap,
  });

  /// 导航项数据。
  final NavItemData data;

  /// 是否处于选中态。
  final bool selected;

  /// 入场级联次序（越靠后越晚出现）。
  final int entranceIndex;

  /// 点击回调。
  final VoidCallback onTap;

  @override
  State<_SideNavItem> createState() => _SideNavItemState();
}

class _SideNavItemState extends State<_SideNavItem> {
  bool _hovering = false;
  bool _pressing = false;

  bool get _showStateLayer => _hovering || _pressing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selected = widget.selected;

    // MD3 交互规范：
    // - 选中：胶囊指示器 secondaryContainer + onSecondaryContainer 图标，
    //   悬停 / 按下时在指示器上再混入 8% 的 onSecondaryContainer 状态层；
    // - 未选中：无指示器 + onSurfaceVariant 图标（悬停加深为 onSurface），
    //   悬停 / 按下时显示 onSurface 8% 的状态层。
    final Color iconColor = selected
        ? colorScheme.onSecondaryContainer
        : _showStateLayer
            ? colorScheme.onSurface
            : colorScheme.onSurfaceVariant;

    // 入场级联：每项按次序延迟出现（一次性，之后不再重放）。
    final double entranceDelay =
        (widget.entranceIndex * 0.08).clamp(0.0, 0.5).toDouble();

    return Tooltip(
      message: widget.data.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Interval(entranceDelay, 1, curve: Curves.easeOutCubic),
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(-10 * (1 - t), 0),
              child: child,
            ),
          ),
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
                width: 56,
                height: 32,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 未选中的悬停 / 按下状态层（淡入淡出）。
                    AnimatedOpacity(
                      opacity: !selected && _showStateLayer ? 1 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: Container(
                        width: 56,
                        height: 32,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface
                              .withValues(alpha: _pressing ? 0.12 : 0.08),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    // 选中的胶囊指示器：出现时回弹缩放，收起时快速缩小淡出。
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeOut,
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: Tween<double>(begin: 0.4, end: 1).animate(animation),
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                      child: selected
                          ? AnimatedContainer(
                              key: const ValueKey<bool>(true),
                              duration: const Duration(milliseconds: 150),
                              width: 56,
                              height: 32,
                              decoration: BoxDecoration(
                                color: _showStateLayer
                                    ? Color.alphaBlend(
                                        colorScheme.onSecondaryContainer
                                            .withValues(alpha: 0.08),
                                        colorScheme.secondaryContainer,
                                      )
                                    : colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                            )
                          : const SizedBox(
                              key: ValueKey<bool>(false),
                              width: 56,
                              height: 32,
                            ),
                    ),
                    // 图标：outlined ↔ filled 交叉淡入 + 微缩放。
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeOut,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.7, end: 1).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Icon(
                        selected ? widget.data.selectedIcon : widget.data.icon,
                        key: ValueKey<bool>(selected),
                        size: 22,
                        color: iconColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
