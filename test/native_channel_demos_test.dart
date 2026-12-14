// flutter test test/native_channel_demos_test.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/BasicMessageChannel/basic_message_channel.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/EventChannel/event_channel.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/MethodChannel/method_channel.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/native_channel_demo.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/native_channel_transport.dart';
import 'package:material_ui/material_ui.dart' show FilledButton, ThemeMode;

// 作用：验证三种消息通道页面的入口、原生数据接收及回传。

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  tearDown(() {
    binding.platformDispatcher.clearDefaultRouteNameTestValue();
  });

  const pages = <NativeChannelKind, NativeChannelDemo>{
    NativeChannelKind.basic: BasicMessageChannelDemo(),
    NativeChannelKind.event: EventChannelDemo(),
    NativeChannelKind.method: MethodChannelDemo(),
  };

  for (final MapEntry(
        key: kind,
        value: page,
      )
      in pages.entries) {
    testWidgets(
      '${kind.label} 教学页的三个按钮通过各自通道启动原生页面',
      variant: const TargetPlatformVariant({TargetPlatform.iOS}),
      (tester) async {
        final requests = <Map<Object?, Object?>>[];
        final streamCommands = <String>[];

        mockTransport(
          messenger,
          _root,
          kind,
          (action, values) {
            expect(action, 'open');
            requests.add(values);
            return {
              'value': 'UIKit reply',
            };
          },
        );
        if (kind == NativeChannelKind.event) {
          messenger.setMockMethodCallHandler(
            const MethodChannel('$_root/event'),
            (call) async {
              streamCommands.add(call.method);
              return null;
            },
          );
        }
        await tester.pumpWidget(
          JobsDemoApp(
            settings: JobsDemoSettings(
              locale: const Locale('en'),
              themeMode: ThemeMode.dark,
            ),
            showSettings: false,
            home: page,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(kind.label),
          findsOneWidget,
        );
        await tester.enterText(
          find.byKey(const ValueKey('channel-input')),
          'Sample: 中文',
        );

        for (final scenario in NativeChannelScenario.values) {
          final button = find.byKey(ValueKey('channel-${scenario.name}'));
          await tester.ensureVisible(button);
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(
            requests.last,
            {
              'scenario': scenario.name,
              'text': 'Sample: 中文',
              'locale': 'en',
              'theme': 'dark',
            },
          );
          expect(
            find.textContaining('UIKit reply'),
            findsOneWidget,
          );
        }
        expect(
          requests,
          hasLength(3),
        );

        if (kind == NativeChannelKind.event) {
          expect(
            streamCommands,
            ['listen'],
          );
          await messenger.handlePlatformMessage(
            '$_root/event',
            const StandardMethodCodec().encodeSuccessEnvelope({
              'value': 'UIKit event · 1',
            }),
            null,
          );
          await tester.pump();
          expect(
            find.textContaining('UIKit event · 1'),
            findsOneWidget,
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          expect(
            streamCommands,
            ['listen', 'cancel'],
          );
        }
      },
    );

    for (final scenario in [
      NativeChannelScenario.flutterPage,
      NativeChannelScenario.embedded,
    ]) {
      testWidgets(
        '${kind.label} ${scenario.name} 接收原生数据并回传',
        (tester) async {
          final messages = <Object?>[];
          mockTransport(
            messenger,
            _hosted,
            kind,
            (action, values) {
              if (action == 'load') {
                return kind == NativeChannelKind.event
                    ? {
                        'ready': true,
                      }
                    : {
                        'value': 'Initial UIKit input',
                      };
              }
              expect(action, 'send');
              messages.add(values['value']);
              return {
                'received': true,
              };
            },
          );
          final streamCommands = <String>[];
          if (kind == NativeChannelKind.event) {
            messenger.setMockMethodCallHandler(
              const MethodChannel('$_hosted/event'),
              (call) async {
                streamCommands.add(call.method);
                return null;
              },
            );
          }

          binding.platformDispatcher.defaultRouteNameTestValue =
              '/jobs-native-channel/${kind.name}/${scenario.name}?locale=en&theme=dark';
          expect(
            launchNativeChannelFromRoute(),
            isTrue,
          );
          await tester.pumpAndSettle();
          expect(
            find.text(
              scenario == NativeChannelScenario.embedded
                  ? 'Embedded Flutter element'
                  : 'Full Flutter screen',
            ),
            findsOneWidget,
          );

          final (channel, data) = switch (kind) {
            NativeChannelKind.basic => (
              '$_hosted/basic',
              const StandardMessageCodec().encodeMessage({
                'value': 'Live UIKit input',
              }),
            ),
            NativeChannelKind.event => (
              '$_hosted/event',
              const StandardMethodCodec().encodeSuccessEnvelope({
                'value': 'Live UIKit input',
              }),
            ),
            NativeChannelKind.method => (
              '$_hosted/method',
              const StandardMethodCodec().encodeMethodCall(
                const MethodCall(
                  'nativeUpdate',
                  {
                    'value': 'Live UIKit input',
                  },
                ),
              ),
            ),
          };
          await messenger.handlePlatformMessage(channel, data, null);
          await tester.pump();
          expect(
            find.text('Live UIKit input'),
            findsOneWidget,
          );

          await tester.tap(find.byKey(const ValueKey('send-from-flutter')));
          await tester.pumpAndSettle();
          expect(
            messages,
            ['From Flutter · 1'],
          );
          expect(
            find.text('Sent · 1'),
            findsOneWidget,
          );
          if (kind == NativeChannelKind.event) {
            expect(
              streamCommands,
              ['listen'],
            );
          }

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          if (kind == NativeChannelKind.event) {
            expect(
              streamCommands,
              ['listen', 'cancel'],
            );
          }
        },
      );
    }
  }

  testWidgets(
    'Android 页面解释平台限制，三个操作都禁用',
    variant: const TargetPlatformVariant({TargetPlatform.android}),
    (tester) async {
      final settings = JobsDemoSettings(
        locale: const Locale('zh'),
      );
      await tester.pumpWidget(
        JobsDemoApp(
          settings: settings,
          showSettings: false,
          home: const EventChannelDemo(),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('此示例需要 iOS 真机或模拟器。'),
        findsOneWidget,
      );
      expect(
        tester.widgetList<FilledButton>(find.byType(FilledButton)),
        hasLength(3),
      );
      expect(
        tester.widgetList<FilledButton>(find.byType(FilledButton)),
        everyElement(
          isA<FilledButton>().having(
            (button) => button.onPressed,
            'onPressed',
            isNull,
          ),
        ),
      );
    },
  );
}

const _root = 'com.jobs.demo/native_channels/root';
const _hosted = 'com.jobs.demo/native_channels/hosted';

void mockTransport(
  TestDefaultBinaryMessenger messenger,
  String path,
  NativeChannelKind kind,
  Map<String, Object?> Function(String, Map<Object?, Object?>) receive,
) {
  if (kind == NativeChannelKind.basic) {
    messenger.setMockDecodedMessageHandler(
      BasicMessageChannel<Object?>(
        '$path/basic',
        const StandardMessageCodec(),
      ),
      (message) async {
        final values = Map<Object?, Object?>.from(message as Map);
        final action = values.remove('action')! as String;
        return receive(action, values);
      },
    );
    return;
  }
  final name = kind == NativeChannelKind.event ? 'event_control' : 'method';
  messenger.setMockMethodCallHandler(
    MethodChannel('$path/$name'),
    (call) async => receive(
      call.method,
      call.arguments as Map,
    ),
  );
}
