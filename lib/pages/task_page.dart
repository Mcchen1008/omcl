import 'package:material_ui/material_ui.dart';

import '../widgets/page_placeholder.dart';

/// 任务页（占位页面：本阶段只做页面搭建，不实现任何实际逻辑功能）。
class TaskPage extends StatelessWidget {
  const TaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icon: Icons.checklist_rounded,
      title: '任务',
      description: '下载、更新等后台任务的进度将在这里显示。',
    );
  }
}
