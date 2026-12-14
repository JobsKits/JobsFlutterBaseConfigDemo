import 'dart:convert';
import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

// 作用：驱动设备集成测试，并保存截图及检测结果。

Future<void> main() async {
  final directory = Directory(
    'build/inspection/websocket-${DateTime.now().millisecondsSinceEpoch}',
  );
  await directory.create(
    recursive: true,
  );
  await integrationDriver(
    writeResponseOnFailure: true,
    responseDataCallback: (data) async {
      final result = Map<String, dynamic>.of(data ?? {});
      final screenshots = result['screenshots'] as List<dynamic>? ?? [];
      result['screenshots'] = screenshots
          .map((item) => '${item['screenshotName']}.png')
          .toList();
      await File('${directory.path}/result.json')
          .writeAsString(const JsonEncoder.withIndent('  ').convert(result));
    },
    onScreenshot:
        (
          name,
          bytes, [
          args,
        ]) async {
          await File('${directory.path}/$name.png').writeAsBytes(bytes);
          return bytes.isNotEmpty;
        },
  );
}
