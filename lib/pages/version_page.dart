import 'package:material_ui/material_ui.dart';

import '../widgets/page_placeholder.dart';

/// 版本管理页（占位页面：本阶段只做页面搭建，不实现任何实际逻辑功能）。
class VersionPage extends StatelessWidget {
  const VersionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icon: Icons.layers_rounded,
      title: '版本管理',
      description: '游戏版本列表与安装、隔离等管理功能将在这里提供。',
    );
  }
}
