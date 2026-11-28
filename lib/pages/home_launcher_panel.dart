import 'package:material_ui/material_ui.dart';

/// 启动器面板（占位，全部为界面占位阶段，无真实逻辑）：
///
/// 右侧一个框，自上而下放置：
/// 1. 选择账号（占位，等待账号系统接入）；
/// 2. 选择版本（占位，等待版本管理接入）；
/// 3. 启动游戏按钮（占位，等待 Rust 启动逻辑接入，按钮显示为“启动”）。
class HomeLauncherPanel extends StatelessWidget {
  const HomeLauncherPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 选择账号（占位）：头像 + 账号名 + 下拉箭头。
            _LauncherSection(
              title: '选择账号',
              badge: '未登录',
              fillable: true,
              child: Row(
                children: [
                  // 头像占位圆形。
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.secondaryContainer,
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 20,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '暂无已登录账号',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '请在用户管理中添加账号',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 28,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // 选择版本（占位）：版本名称 + 右下角小字。
            _LauncherSection(
              title: '选择版本',
              badge: '未选择',
              fillable: true,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '未选择版本',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '等待版本管理数据接入',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 28,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
            const Spacer(),
            // 启动游戏按钮：主色实心，体积足够大，一次操作 `Play`（占位无逻辑）。
            SizedBox(
              width: double.infinity,
              child: _LauncherButton(
                label: '启动游戏',
                icon: Icons.play_arrow_rounded,
                onPressed: () {
                  // 占位：真实启动流后续接入。
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 各选项区：标题 + 占位徽章 + 选项内容（圆角容器）。
class _LauncherSection extends StatelessWidget {
  const _LauncherSection({
    required this.title,
    required this.badge,
    required this.fillable,
    required this.child,
  });

  final String title;
  final String badge;
  final bool fillable;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            // 占位徽章：圆角胶囊，标注当前为占位阶段。
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (fillable)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: child,
          ),
      ],
    );
  }
}

/// 启动按钮：主色实心 + 圆角。
class _LauncherButton extends StatelessWidget {
  const _LauncherButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: colorScheme.onPrimary,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
