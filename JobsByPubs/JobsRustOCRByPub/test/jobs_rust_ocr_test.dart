import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_rust_ocr/jobs_rust_ocr.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const client = JobsRustOCR();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(JobsRustOCR.channel, null));

  test('鸿蒙样本、图片与取消使用同一协议，系统没有提供置信度', () async {
    // 既支持在包自身执行，也支持宿主按测试文件路径执行。
    final config = File('.dart_tool/package_config.json');
    final data = jsonDecode(await config.readAsString()) as Map;
    final package = (data['packages'] as List).singleWhere(
      (value) => value['name'] == 'jobs_rust_ocr',
    );
    final root = Directory.fromUri(
      config.absolute.uri.resolve(package['rootUri'] as String),
    );
    final resource = root.uri.resolve(
      'ohos/src/main/resources/rawfile/jobs_rust_ocr_sample.png',
    );
    final sample = await File.fromUri(resource).readAsBytes();
    final header = ByteData.sublistView(sample);
    expect(header.getUint32(0), 0x89504e47);
    expect(header.getUint32(16), 1600);
    expect(header.getUint32(20), 500);

    final calls = <String>[];
    messenger.setMockMethodCallHandler(JobsRustOCR.channel, (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'coreVersion':
          return JobsOCRResult.harmonyEngine;
        case 'sampleImage':
          return sample;
        case 'cancel':
          return null;
        case 'recognizeImage':
          expect((call.arguments as Map)['bytes'], sample);
          return _response();
        case 'recognizeSample':
          return _response();
        default:
          fail('Unexpected method ${call.method}');
      }
    });
    expect(await client.coreVersion(), 'HarmonyOS Core Vision Kit');
    final bytes = await client.sampleImage();
    expect(bytes, sample);
    final fromSample = await client.recognize();
    final fromBytes = await client.recognize(image: bytes);
    for (final result in [fromSample, fromBytes]) {
      expect(result.engine, JobsOCRResult.harmonyEngine);
      expect(result.hasLineConfidence, isFalse);
      expect(result.lines.single.hasConfidence, isFalse);
      expect(result.lines.single.bbox, [10.0, 25.0, 130.0, 86.0]);
      expect(result.text, 'Jobs OCR');
    }
    await client.cancel();
    expect(calls, [
      'coreVersion',
      'sampleImage',
      'recognizeSample',
      'recognizeImage',
      'cancel',
    ]);
  });

  test('真实零分和无分数可以区分，原协议拒绝越界分数', () {
    final zero = JobsOCRResult.fromMap(_response(confidence: 0));
    expect(zero.hasLineConfidence, isTrue);
    expect(zero.lines.single.confidence, 0);
    expect(
      () => JobsOCRResult.fromMap(_response(confidence: 1.01)),
      throwsFormatException,
    );
  });

  test('无文字为空结果，取消、解码失败与服务缺失原样上报', () async {
    final empty = JobsOCRResult.fromMap({
      ..._response(),
      'text': '',
      'lines': [],
    });
    expect(empty.text, isEmpty);
    expect(empty.lines, isEmpty);
    expect(empty.hasLineConfidence, isFalse);
    for (final code in ['cancelled', 'invalid_image', 'core_unavailable']) {
      messenger.setMockMethodCallHandler(JobsRustOCR.channel, (call) async {
        throw PlatformException(code: code);
      });
      await expectLater(
        client.recognize(),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', code)),
      );
    }
  });
}

Map<String, Object> _response({double? confidence}) => {
  'engine': confidence == null ? JobsOCRResult.harmonyEngine : 'Rust OCR',
  'width': 1600,
  'height': 500,
  'elapsed_ms': 15,
  'text': 'Jobs OCR',
  'lines': [
    {
      'text': 'Jobs OCR',
      'bbox': [10, 25, 130, 86],
      if (confidence != null) 'confidence': confidence,
    },
  ],
};
