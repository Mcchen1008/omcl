import 'package:material_ui/material_ui.dart';

import 'widgets/content_area.dart';
import 'widgets/custom_title_bar.dart';
import 'widgets/side_nav.dart';

/// 主框架：应用整体布局的入口组件。
///
/// ┌────────────────────────────┐
/// │       CustomTitleBar       │ ← 自定义标题栏（拖动窗口 / 最小化 / 关闭）
/// ├──────┬─────────────────────┤
/// │ Side │                     │
/// │ Nav  │    ContentArea      │ ← 侧边栏与内容区横向排列
/// │      │                     │
/// └──────┴─────────────────────┘
///
/// [Index] 只负责组织布局与维护「当前选中的侧边栏项」状态，
/// 标题栏、侧边栏、内容区均为独立类。
class Index extends StatefulWidget {
  const Index({super.key});

  @override
  State<Index> createState() => _IndexState();
}

class _IndexState extends State<Index> {
  /// 当前选中的侧边栏项下标（与内容区联动）。
  int _selectedIndex = 0;

  /// 当前选中项的页面名（展示在标题栏上，与侧边栏共用同一份导航数据）。
  String get _currentPageLabel => _selectedIndex < sideNavItems.length
      ? sideNavItems[_selectedIndex].label
      : taskNavItem.label;

  /// 侧边栏选中项变化时回调；重复点击同一项不触发重建。
  void _handleSelect(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          // 顶部自定义标题栏：负责拖动窗口，仅含最小化与关闭按钮。
          CustomTitleBar(pageLabel: _currentPageLabel),
          // 标题栏与主体的细分隔线（MD3 divider：outlineVariant）。
          Divider(height: 1, thickness: 1, color: colorScheme.outlineVariant),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 左侧窄条侧边栏：只显示图标，上下分布。
                SideNav(selectedIndex: _selectedIndex, onSelect: _handleSelect),
                // 侧边栏与内容区的细分隔线。
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colorScheme.outlineVariant,
                ),
                // 右侧内容区：展示选中项对应的页面，随侧边栏联动切换。
                Expanded(child: ContentArea(selectedIndex: _selectedIndex)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
