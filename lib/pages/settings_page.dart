import 'package:material_ui/material_ui.dart';

import '../widgets/page_placeholder.dart';

/// 设置页（占位页面：本阶段只做页面搭建，不实现任何实际逻辑功能）。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icon: Icons.settings_rounded,
      title: '设置',
      description: '启动器的外观、行为与个性化选项将在这里调整。',
    );
  }
}
