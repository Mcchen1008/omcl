import 'package:material_ui/material_ui.dart';

/// 侧边栏导航项的数据模型。
class _NavItemData {
  const _NavItemData({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  /// 未选中态图标（MD3 惯例：未选中使用 outlined 风格）。
  final IconData icon;

  /// 选中态图标（MD3 惯例：选中使用 filled 风格）。
  final IconData selectedIcon;

  /// 悬停提示文字。
  final String label;
}

/// 左侧窄条侧边栏：只显示图标、不显示文字，宽度仅容纳图标。
///
/// 图标整体上下分布：上方 5 个（主页、用户管理、版本管理、下载、设置），
/// 下方 1 个（任务，通过 [Spacer] 推到侧边栏底部）。
///
/// 交互遵循 MD3 NavigationRail 规范：
/// - 选中项显示胶囊形指示器（56×32，圆角 16），底色 secondaryContainer，
///   图标为 filled 风格、颜色 onSecondaryContainer；
/// - 悬停时叠加 8% 透明度的状态层（未选中 onSurface / 选中 onSecondaryContainer）。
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

  /// 上方 5 个导航项。
  static const List<_NavItemData> _topItems = [
    _NavItemData(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: '主页',
    ),
    _NavItemData(
      icon: Icons.manage_accounts_outlined,
      selectedIcon: Icons.manage_accounts,
      label: '用户管理',
    ),
    _NavItemData(
      icon: Icons.layers_outlined,
      selectedIcon: Icons.layers,
      label: '版本管理',
    ),
    _NavItemData(
      icon: Icons.download_outlined,
      selectedIcon: Icons.download,
      label: '下载',
    ),
    _NavItemData(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: '设置',
    ),
  ];

  /// 下方 1 个导航项：任务。
  static const _NavItemData _taskItem = _NavItemData(
    icon: Icons.task_alt,
    selectedIcon: Icons.task_alt,
    label: '任务',
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: railWidth,
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          const SizedBox(height: 12),
          // 上方 5 个图标：主页 → 用户管理 → 版本管理 → 下载 → 设置。
          for (var i = 0; i < _topItems.length; i++)
            _SideNavItem(
              data: _topItems[i],
              selected: i == selectedIndex,
              onTap: () => onSelect(i),
            ),
          // 弹性间隔：把任务图标推到侧边栏底部。
          const Spacer(),
          _SideNavItem(
            data: _taskItem,
            selected: selectedIndex == _topItems.length,
            onTap: () => onSelect(_topItems.length),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

/// 侧边栏单个图标项：带悬停态与选中态（MD3 胶囊指示器）。
class _SideNavItem extends StatefulWidget {
  const _SideNavItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  /// 导航项数据。
  final _NavItemData data;

  /// 是否处于选中态。
  final bool selected;

  /// 点击回调。
  final VoidCallback onTap;

  @override
  State<_SideNavItem> createState() => _SideNavItemState();
}

class _SideNavItemState extends State<_SideNavItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selected = widget.selected;

    // MD3 交互规范：
    // - 选中：胶囊指示器 secondaryContainer + onSecondaryContainer 图标；
    //   悬停时在指示器上再叠加 8% 的 onSecondaryContainer 状态层；
    // - 未选中：无指示器 + onSurfaceVariant 图标；
    //   悬停时显示 8% 的 onSurface 状态层，图标颜色加深为 onSurface。
    final Color indicatorColor;
    final Color iconColor;
    if (selected) {
      indicatorColor = _hovering
          ? Color.alphaBlend(
              colorScheme.onSecondaryContainer.withValues(alpha: 0.08),
              colorScheme.secondaryContainer,
            )
          : colorScheme.secondaryContainer;
      iconColor = colorScheme.onSecondaryContainer;
    } else if (_hovering) {
      indicatorColor = colorScheme.onSurface.withValues(alpha: 0.08);
      iconColor = colorScheme.onSurface;
    } else {
      indicatorColor = Colors.transparent;
      iconColor = colorScheme.onSurfaceVariant;
    }

    return Tooltip(
      message: widget.data.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: InkWell(
          onTap: widget.onTap,
          onHover: (hovering) => setState(() => _hovering = hovering),
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            width: 56,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: indicatorColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              selected ? widget.data.selectedIcon : widget.data.icon,
              size: 24,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}
