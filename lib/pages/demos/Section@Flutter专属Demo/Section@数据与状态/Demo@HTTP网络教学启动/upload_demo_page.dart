import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_helpers.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_http.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_page_base.dart';

// 作用：展示上传文件的参数、执行过程和结果。

class UploadDemoPage extends MethodDemoPageBase {
  const UploadDemoPage({
    super.key,
    required super.client,
    required super.item,
  });

  @override
  State<UploadDemoPage> createState() => _UploadDemoPageState();
}

class _UploadDemoPageState extends MethodDemoPageState<UploadDemoPage> {
  @override
  Future<DemoHttpResponse> performRequest({required bool triggerError}) {
    return widget.client.uploadMultipart(
      path: '/api/upload/file',
      fields: {
        'description': triggerError ? '触发错误' : 'Flutter 上传示例文件',
        'category': 'demo',
      },
      fileField: triggerError ? null : 'file',
      fileName: triggerError ? null : 'flutter_upload_demo.txt',
      fileBytes: triggerError
          ? null
          : utf8.encode('This is a demo upload from Flutter.'),
      contentType: triggerError ? null : 'text/plain',
    );
  }

  @override
  String buildRequestPreview({required bool triggerError}) {
    return triggerError
        ? 'POST /api/upload/file\nform-data: {description: "触发错误"}'
        : 'POST /api/upload/file\nform-data: {file: flutter_upload_demo.txt, description: "Flutter 上传示例文件", category: "demo"}';
  }

  @override
  Widget buildSuccessResult(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final root = asMap(renderData);
    final data = asMap(root['data']);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LegacyText('文件名：${data['fileName'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('大小：${data['size'] ?? '--'} bytes'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('类型：${data['contentType'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('说明：${data['description'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('预览：${data['preview'] ?? '--'}'),
      ],
    );
  }
}
