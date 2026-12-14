import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@动态表单封装用法/dynamic_form_demo.dart'
    as form;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@画布轮盘封装用法/lucky_wheel_demo.dart'
    as wheel;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@复制气泡封装用法/copy_to_clipboard_demo.dart'
    as copy;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证动态表单、轮盘等控件 Demo 的独立入口与操作。

void main() {
  const help = ValueKey('demo-description-action');
  const theme = ValueKey('demo-theme-action');

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> launch(WidgetTester tester, void Function() entry) async {
    await tester.pumpWidget(const SizedBox.shrink());
    entry();
    await tester.pump();
  }

  testWidgets(
    '动态表单独立入口使用本地字段并显示提交回调',
    (tester) async {
      await launch(tester, form.main);
      await tester.pumpAndSettle();
      expect(
        find.byType(TextField),
        findsNWidgets(3),
      );
      const text = 'Sample Name';
      await tester.enterText(
        find.byType(TextField).first,
        text,
      );
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('name: $text'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(help));
      await tester.pumpAndSettle();
      expect(
        find.text(form.demoDescription),
        findsOneWidget,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(theme));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(TextField).first)).brightness,
        Brightness.dark,
      );
      expect(
        find.text(text),
        findsOneWidget,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '轮盘独立入口可在转动中退出并能换色',
    (tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const globalAudio = MethodChannel('xyz.luan/audioplayers.global');
      const globalEvents = MethodChannel('xyz.luan/audioplayers.global/events');
      const audio = MethodChannel('xyz.luan/audioplayers');
      messenger.setMockMethodCallHandler(
        globalAudio,
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        globalEvents,
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        audio,
        (call) async {
          if (call.method == 'create') {
            final id = (call.arguments as Map)['playerId'];
            final events = MethodChannel('xyz.luan/audioplayers/events/$id');
            messenger.setMockMethodCallHandler(
              events,
              (_) async => null,
            );
          }
          return null;
        },
      );

      await launch(tester, wheel.main);
      await tester.pump(
        const Duration(
          milliseconds: 300,
        ),
      );
      await tester.tap(find.byKey(theme));
      await tester.pump();
      await tester.pump(
        const Duration(
          milliseconds: 500,
        ),
      );
      final spin = find.byType(ElevatedButton);
      expect(
        Theme.of(tester.element(spin)).brightness,
        Brightness.dark,
      );
      await tester.tap(spin);
      await tester.pump();
      expect(
        tester.widget<ElevatedButton>(spin).onPressed,
        isNull,
      );
      await tester.pump(
        const Duration(
          seconds: 5,
        ),
      );
      await tester.pump(
        const Duration(
          milliseconds: 300,
        ),
      );
      expect(
        find.text('抽奖结果'),
        findsOneWidget,
      );
      expect(
        find.textContaining('抽中了：'),
        findsOneWidget,
      );
      await tester.tap(find.text('确定'));
      await tester.pump(
        const Duration(
          milliseconds: 400,
        ),
      );
      await tester.pump();
      await tester.tap(spin);
      await tester.pump();
      expect(
        tester.widget<ElevatedButton>(spin).onPressed,
        isNull,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(
        const Duration(
          seconds: 6,
        ),
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '剪贴板独立入口连续复制时只保留一个提示',
    (tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final copied = <String>[];
      messenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );

      await launch(tester, copy.main);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'example',
      );
      final buttons = find.byType(ElevatedButton);
      await tester.tap(buttons.first);
      await tester.pump();
      await tester.tap(buttons.last);
      await tester.pump();
      expect(
        copied,
        ['example', 'example'],
      );
      expect(
        find.text('复制成功'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(
        const Duration(
          seconds: 3,
        ),
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );
}
