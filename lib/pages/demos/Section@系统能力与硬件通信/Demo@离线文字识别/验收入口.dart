// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_rust_ocr/jobs_rust_ocr.dart';

import '离线文字识别.dart';
import '识别文案.dart';

// 作用：用固定样例启动离线文字识别页面，供截图和自动化验收。
// 独立验收：flutter run -t "lib/pages/demos/Section@系统能力与硬件通信/Demo@离线文字识别/验收入口.dart" --dart-define=JOBS_OCR_AUTO=true
// 只调用真实原生插件；结构化输出供原生验收脚本收集。

void main() {
  registerOCRTranslations();
  const auto = bool.fromEnvironment('JOBS_OCR_AUTO');
  const runId = String.fromEnvironment('JOBS_OCR_RUN_ID');
  var emitted = false;
  void emit(Map<String, Object?> evidence) {
    if (emitted || !auto) return;
    emitted = true;
    debugPrint(
      'JOBS_OCR_EVIDENCE: ${jsonEncode({
        'schema_version': 1,
        'run_id': runId,
        'platform': defaultTargetPlatform.name,
        'recorded_at': DateTime.now().toUtc().toIso8601String(),
        'source': 'JobsRustOCR/real-native-sample',
        ...evidence,
      })}',
      wrapWidth: null,
    );
  }

  runApp(
    JobsDemoApp(
      description: demoDescription,
      home: RustOCRDemo(
        autoRecognize: auto,
        onResult: (result) => emit(
          ocrSampleEvidence(
            result,
            platform: defaultTargetPlatform.name,
          ),
        ),
        onFailure: (Object error) => emit({
          'passed': false,
          'error': error.toString(),
        }),
      ),
    ),
  );
}

Map<String, Object> ocrSampleEvidence(
  JobsOCRResult result, {
  required String platform,
}) {
  // 按运行平台选择随包样本和预期引擎，防止串用另一平台的结果。
  final harmony = platform == 'ohos';
  final expectedEngine = harmony
      ? JobsOCRResult.harmonyEngine
      : 'jobs-rust-ocr/indra';
  final anchor = harmony ? 'Jobs OCR 2026' : 'DIOCESE OF SEOUL';
  String normalize(String text) =>
      harmony ? text.replaceAll(RegExp(r'\s+'), '') : text;
  final found = normalize(result.text).contains(normalize(anchor));
  return {
    'passed':
        result.engine == expectedEngine &&
        result.width > 0 &&
        result.height > 0 &&
        result.lines.isNotEmpty &&
        found,
    'engine': result.engine,
    'width': result.width,
    'height': result.height,
    'line_count': result.lines.length,
    'has_line_confidence': result.hasLineConfidence,
    'elapsed_ms': result.elapsedMs,
    'anchor': anchor,
    'anchor_found': found,
    'text_sha256': sha256.convert(utf8.encode(result.text)).toString(),
    'text_preview': String.fromCharCodes(result.text.runes.take(200)),
  };
}

const demoDescription = '通过验收入口自动加载内置样例，运行离线文字识别并检查识别结果。';
