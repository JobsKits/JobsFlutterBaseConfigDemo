import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Pods集成@网络请求适用示例/Demo@双向网络通信/双向网络通信.dart';

// 作用：在真实宿主上验证 WebSocket 连接、收发和断开。

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    '双向网络通信实际连接、发送、接收与断开',
    (tester) async {
      final steps = <String>[];
      binding.reportData = {
        'status': 'failed',
        'steps': steps,
      };
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final frames = <String>[];
      final peers = <WebSocket>{};
      final incoming = server.transform(WebSocketTransformer()).listen((peer) {
        peers.add(peer);
        peer.listen(
          (frame) {
            frames.add(frame.toString());
            peer.add('Hello from Flutter inspection');
          },
          onDone: () => peers.remove(peer),
        );
      });
      addTearDown(() async {
        for (final peer in peers.toList()) {
          unawaited(peer.close());
        }
        await incoming.cancel();
        await server.close(
          force: true,
        );
      });
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));

      if (defaultTargetPlatform == TargetPlatform.android) {
        await binding.convertFlutterSurfaceToImage();
      }
      final target = 'ws://127.0.0.1:${server.port}';
      final frame = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: frame,
          child: JobsDemoApp(
            title: '双向网络通信',
            home: WebSocketLabDemo(
              initialAddress: target,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('连接'));
      await _wait(
        tester,
        () => _logContains('connected: 127.0.0.1'),
      );
      steps.add('已实际连接设备回环地址');
      await _capture(
        binding,
        tester,
        frame,
        '01-connected',
      );

      await tester.tap(find.text('发送'));
      await _wait(
        tester,
        () => _logContains('Hello from Flutter inspection'),
      );
      expect(
        frames,
        ['Jobs Flutter'],
      );
      steps.add('服务收到 Jobs Flutter，页面收到 Hello from Flutter inspection');
      await _capture(
        binding,
        tester,
        frame,
        '02-bidirectional',
      );

      await tester.tap(find.text('断开'));
      await _wait(
        tester,
        () => peers.isEmpty,
      );
      steps.add('设备和服务端均完成断开');
      await _capture(
        binding,
        tester,
        frame,
        '03-disconnected',
      );
      binding.reportData!['status'] = 'passed';
    },
  );
}

Future<void> _capture(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  GlobalKey frame,
  String name,
) async {
  await tester.pump();
  if (Platform.isAndroid || Platform.isIOS) {
    await binding.takeScreenshot(name);
    return;
  }
  final boundary =
      frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage();
  try {
    final png = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    expect(png, isNotNull);
    final data = binding.reportData ??= <String, dynamic>{};
    final screenshots = data.putIfAbsent(
      'screenshots',
      () => <dynamic>[],
    ) as List<dynamic>;
    screenshots.add({
      'screenshotName': name,
      'bytes': png!.buffer.asUint8List(),
    });
  } finally {
    image.dispose();
  }
}

bool _logContains(String text) => find
    .textContaining(
      text,
      findRichText: true,
    )
    .evaluate()
    .isNotEmpty;

Future<void> _wait(WidgetTester tester, bool Function() complete) async {
  final deadline = DateTime.now().add(
    const Duration(
      seconds: 12,
    ),
  );
  while (!complete()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待 WebSocket 巡检结果超时');
    }
    await tester.pump(
      const Duration(
        milliseconds: 100,
      ),
    );
  }
}
