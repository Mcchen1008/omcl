import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:material_ui/material_ui.dart';

/// 公告面板（Markdown 渲染）：
///
/// 左侧大框，将公告数据以 Markdown 格式渲染到面板中。
///
/// 当前使用临时测试数据（`content`），后续会被真实的公告数据流替换。
///
/// 样式：MD3 卡片（surfaceContainerHighest 背景 + 圆角），
/// 标题 + 分割线 + 可滚动的 Markdown 内容区。
class HomeAnnouncementPanel extends StatelessWidget {
  const HomeAnnouncementPanel({super.key, required this.content});

  /// 公告 Markdown 文本（临时测试用数据，后续替换为真实数据流）。
  final String content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题区。
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 20, right: 20),
            child: Text(
              '公告',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // 分割线。
          Divider(height: 32, thickness: 1, color: colorScheme.outlineVariant),
          // Markdown 内容区：可滚动，禁止溢出。
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  // 与公告面板（外层）同色：surfaceContainerHighest。
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  child: MarkdownBody(
                    data: content,
                    styleSheet: MarkdownStyleSheet(
                      // 标题：使用主题中的标题样式。
                      h1: theme.textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      h2: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      h3: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      // 正文、列表、引用块：使用主题(onSurface/onSurfaceVariant)。
                      p: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                      listBullet: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                      // 引用块：主色容器 + 左边框。
                      blockquote: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      blockquoteDecoration: BoxDecoration(
                        color:
                            colorScheme.primaryContainer.withValues(alpha: 0.12),
                        border: Border(
                          left: BorderSide(
                            color: colorScheme.primaryContainer,
                            width: 3,
                          ),
                        ),
                      ),
                      // 行内代码：主色 + 浅容器。
                      code: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    // 临时测试：点击链接不跳转，避免占位期无效操作。
                    onTapLink: (text, href, title) {
                      return;
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
