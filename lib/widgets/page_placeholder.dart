import 'package:material_ui/material_ui.dart';

/// 占位页面通用组件（Material You 风格）：
/// 圆形图标容器 + 「此页面为某某」标题 + 一句说明 + 占位徽章。
///
/// 细节与动画：
/// - 整体入场：淡入 + 轻微上浮（一次性，页面切换时随新页面重放）；
/// - 图标容器：主色容器圆底 + 柔和主色投影，带一次性回弹放大；
/// - 底部徽章：圆角胶囊，标注当前为界面占位阶段。
///
/// 性能说明：动画仅在页面挂载时播放一次（透明度 / 位移 / 缩放），
/// 无循环动画，空闲时零开销。
class PagePlaceholder extends StatelessWidget {
  const PagePlaceholder({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  /// 页面代表性图标（filled / rounded 风格）。
  final IconData icon;

  /// 页面名（标题文案为「此页面为$title」）。
  final String title;

  /// 一句话说明该页面的规划用途。
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: child,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 圆形图标容器：回弹放大（一次性）。
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.7, end: 1),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutBack,
              builder: (context, t, child) =>
                  Transform.scale(scale: t, child: child),
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.primaryContainer,
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.16),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 40,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '此页面为$title',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // 占位徽章：胶囊形，说明当前阶段。
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.construction_rounded,
                    size: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '界面占位 · 功能将在后续阶段实现',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
