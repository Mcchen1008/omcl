import 'package:material_ui/material_ui.dart';

/// 主页（占位页面：本阶段只做页面搭建，不实现任何实际逻辑功能）。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Text(
        '此页面为主页',
        style: theme.textTheme.headlineMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
