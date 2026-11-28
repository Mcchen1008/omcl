import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:omcl/main.dart';
import 'package:omcl/src/rust/frb_generated.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => await RustLib.init());
  testWidgets('应用启动后展示主页占位内容', (WidgetTester tester) async {
    await tester.pumpWidget(const OmclApp());
    await tester.pumpAndSettle();
    expect(find.text('此页面为主页'), findsOneWidget);
  });
}
