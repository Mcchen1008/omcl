import 'package:material_ui/material_ui.dart';
import 'package:omcl/src/rust/api/simple.dart';
import 'package:omcl/src/rust/frb_generated.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final window = WindowManager.instance.getCurrent()!;
  window.titleBarStyle = TitleBarStyle.hidden; //隐藏系统原生标题栏

  await RustLib.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kWindowCaptionHeight),
          child: const CustomTitleBar(title: Text('我的主界面')),
        ),
        body: Center(
          child: Text(
            'Action: Call Rust `greet("Tom")`\nResult: `${greet(name: "Tom")}`',
          ),
        ),
      ),
    );
  }
}

/// 专门用于自定义标题栏的组件类
class CustomTitleBar extends StatelessWidget {
  const CustomTitleBar({
    super.key,
    this.title = const Text('我的应用'),
    this.backgroundColor,
  });

  /// 标题文字，可自定义
  final Widget title;

  /// 标题栏背景色，不传则跟随主题
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return WindowCaption(
      brightness: Theme.of(context).brightness,
      backgroundColor: backgroundColor,
      title: title,
      // 如果你不想用内置的最小化/最大化/关闭按钮，
      // 可以取消下面 leading 和 trailing 的注释，用 WindowCaptionButton 完全自定义。
      // leading: Row(
      //   mainAxisSize: MainAxisSize.min,
      //   children: [
      //     WindowCaptionButton(
      //       onPressed: () async { /* 自定义行为 */ },
      //       icon: WindowCaptionButtonIcon.close,
      //     ),
      //   ],
      // ),
      // trailing: Row(
      //   mainAxisSize: MainAxisSize.min,
      //   children: [
      //     WindowCaptionButton(
      //       onPressed: () async { await WindowManager.instance.getCurrent()!.minimize(); },
      //       icon: WindowCaptionButtonIcon.minimize,
      //     ),
      //     // ... 最大化、关闭等按钮
      //   ],
      // ),
    );
  }
}