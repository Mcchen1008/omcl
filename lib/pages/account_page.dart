import 'package:material_ui/material_ui.dart';

import '../widgets/page_placeholder.dart';

/// 用户管理（账号管理）页（占位页面：本阶段只做页面搭建，不实现任何实际逻辑功能）。
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icon: Icons.account_circle_rounded,
      title: '用户管理',
      description: '账号的添加、切换与管理功能将在这里提供。',
    );
  }
}
