import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@3rd集成@区分设备条件编译/Demo@Flutter调用原生代码/Flutter调用原生代码.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证 Flutter 发起 Swift、Kotlin 和 Java 调用并展示回传结果。

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() {
    messenger.setMockMethodCallHandler(flutterCallsNativeChannel, null);
  });

  Future<void> openDemo(WidgetTester tester) async {
    await tester.pumpWidget(
      JobsDemoApp(
        settings: JobsDemoSettings(
          locale: const Locale('en'),
        ),
        showSettings: false,
        home: const FlutterCallsNativeDemo(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Flutter dispatches to Swift and displays the returned bytes',
    (
      tester,
    ) async {
      MethodCall? request;
      messenger.setMockMethodCallHandler(
        flutterCallsNativeChannel,
        (call) async {
          request = call;
          return {
            'language': 'Swift',
            'system': 'iOS 27.2',
            'uppercase': 'HI 张',
            'utf8Bytes': 6,
          };
        },
      );
      await openDemo(tester);
      await tester.enterText(
        find.byType(TextField),
        'hi 张',
      );
      await tester.tap(find.text('Flutter → Swift'));
      await tester.pumpAndSettle();
      expect(request?.method, 'processText');
      expect(
        request?.arguments,
        {
          'implementation': 'swift',
          'text': 'hi 张',
        },
      );
      expect(
        find.text('Swift · iOS 27.2'),
        findsOneWidget,
      );
      expect(
        find.text('HI 张'),
        findsOneWidget,
      );
      expect(
        find.text('UTF-8 bytes · 6'),
        findsOneWidget,
      );
      expect(
        find.text('Flutter → Java'),
        findsNothing,
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets(
    'Android dispatches separate Kotlin and Java implementations',
    (
      tester,
    ) async {
      final languages = <String>[];
      messenger.setMockMethodCallHandler(
        flutterCallsNativeChannel,
        (call) async {
          final implementation =
              (call.arguments as Map)['implementation'] as String;
          languages.add(implementation);
          return {
            'language': implementation == 'kotlin' ? 'Kotlin' : 'Java',
            'system': 'Android 16',
            'uppercase': 'NATIVE',
            'utf8Bytes': 6,
          };
        },
      );
      await openDemo(tester);
      await tester.enterText(
        find.byType(TextField),
        'native',
      );
      await tester.tap(find.text('Flutter → Kotlin'));
      await tester.pumpAndSettle();
      expect(
        find.text('Kotlin · Android 16'),
        findsOneWidget,
      );
      await tester.tap(find.text('Flutter → Java'));
      await tester.pumpAndSettle();
      expect(
        find.text('Java · Android 16'),
        findsOneWidget,
      );
      expect(
        languages,
        ['kotlin', 'java'],
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    'a mismatched host response is reported without a fake result',
    (
      tester,
    ) async {
      messenger.setMockMethodCallHandler(
        flutterCallsNativeChannel,
        (call) async => {
          'language': 'Java',
          'system': 'iOS 27.2',
          'uppercase': 'UNEXPECTED',
          'utf8Bytes': 10,
        },
      );
      await openDemo(tester);
      await tester.tap(find.text('Flutter → Swift'));
      await tester.pumpAndSettle();
      expect(
        find.text('The native response has an unexpected format'),
        findsOneWidget,
      );
      expect(
        find.text('UNEXPECTED'),
        findsNothing,
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets(
    'desktop explains that the host is not supported',
    (
      tester,
    ) async {
      await openDemo(tester);
      expect(
        find.text('This native example is unavailable on the current platform'),
        findsOneWidget,
      );
      expect(
        find.text('Flutter → Swift'),
        findsNothing,
      );
      expect(
        find.text('Flutter → ArkTS'),
        findsNothing,
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );
}
