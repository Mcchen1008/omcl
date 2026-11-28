import 'package:material_ui/material_ui.dart';

import '../pages/account_page.dart';
import '../pages/download_page.dart';
import '../pages/home_page.dart';
import '../pages/settings_page.dart';
import '../pages/task_page.dart';
import '../pages/version_page.dart';

/// 内容区：负责展示当前选中的侧边栏项对应的页面内容，
/// 与侧边栏选中项联动切换（MD3 fade-through 风格过渡）。
class ContentArea extends StatelessWidget {
  const ContentArea({super.key, required this.selectedIndex});

  /// 当前选中的侧边栏项下标。
  final int selectedIndex;

  /// 与侧边栏顺序一一对应的页面列表：
  /// 主页、用户管理、版本管理、下载、设置、任务。
  static const List<Widget> _pages = [
    HomePage(),
    AccountPage(),
    VersionPage(),
    DownloadPage(),
    SettingsPage(),
    TaskPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeInOutCubicEmphasized,
      switchOutCurve: Curves.easeInOutCubicEmphasized.flipped,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(selectedIndex),
        child: _pages[selectedIndex],
      ),
    );
  }
}
