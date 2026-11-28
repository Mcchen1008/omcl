import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omcl/index.dart';

void main() {
  Future<void> pumpIndex(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Index()));
    await tester.pumpAndSettle();
  }

  testWidgets('默认展示主页占位内容与标题栏', (tester) async {
    await pumpIndex(tester);
    expect(find.text('OMCL'), findsOneWidget);
    expect(find.text('此页面为主页'), findsOneWidget);
  });

  testWidgets('侧边栏包含 6 个图标项', (tester) async {
    await pumpIndex(tester);
    const labels = ['主页', '用户管理', '版本管理', '下载', '设置', '任务'];
    for (final label in labels) {
      expect(find.byTooltip(label), findsOneWidget, reason: '缺少图标项：$label');
    }
  });

  testWidgets('点击侧边栏项后内容区联动切换', (tester) async {
    await pumpIndex(tester);

    // 点击底部的任务图标，切换到任务页面。
    await tester.tap(find.byTooltip('任务'));
    await tester.pumpAndSettle();
    expect(find.text('此页面为任务页面'), findsOneWidget);
    expect(find.text('此页面为主页'), findsNothing);

    // 点击设置图标，切换到设置页面。
    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    expect(find.text('此页面为设置页面'), findsOneWidget);
    expect(find.text('此页面为任务页面'), findsNothing);
  });
}
