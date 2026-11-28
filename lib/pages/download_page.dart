import 'package:material_ui/material_ui.dart';

import '../widgets/page_placeholder.dart';

/// 下载页（占位页面：本阶段只做页面搭建，不实现任何实际逻辑功能）。
class DownloadPage extends StatelessWidget {
  const DownloadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icon: Icons.download_rounded,
      title: '下载',
      description: '模组、整合包与资源文件的下载入口将在这里提供。',
    );
  }
}
