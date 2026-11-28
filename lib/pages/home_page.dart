import 'package:material_ui/material_ui.dart';

import '../widgets/page_placeholder.dart';

/// 主页（占位页面：本阶段只做页面搭建，不实现任何实际逻辑功能）。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icon: Icons.home_rounded,
      title: '主页',
      description: '启动游戏与常用快捷入口将在这里展示。',
    );
  }
}
