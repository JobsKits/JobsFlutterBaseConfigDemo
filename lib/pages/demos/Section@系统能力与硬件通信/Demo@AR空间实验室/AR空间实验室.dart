import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_platform_lab/jobs_platform_lab.dart';
import '../../../demo_hub/platform_support.dart';
import '../../../demo_hub/platform_strings.dart';

// 作用：在支持的设备上进入 AR 场景，通过摄像头寻找平面并放置模型，查看模型在真实空间中的位置。
// 独立运行：flutter run -t "lib/pages/demos/Section@系统能力与硬件通信/Demo@AR空间实验室/AR空间实验室.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: platformArDescription,
    home: ARSpaceLabDemo(),
  ),
);

const platformArDescription = '在支持的设备上进入 AR 场景，通过摄像头寻找平面并放置模型，查看模型在真实空间中的位置。';

class ARSpaceLabDemo extends StatefulWidget {
  const ARSpaceLabDemo({super.key});
  @override
  State<ARSpaceLabDemo> createState() => _ARSpaceLabDemoState();
}

class _ARSpaceLabDemoState extends State<ARSpaceLabDemo> {
  final state = NativeLabState('ar');
  int? viewId;
  String model = 'cube';
  Future<void> command(
    String action, [
    Map<String, dynamic> extras = const {},
  ]) => state.run(
    'ar.command',
    {
      'viewId': viewId,
      'action': action,
      ...extras,
    },
  );
  @override
  void dispose() {
    if (viewId != null) {
      unawaited(
        JobsPlatformLab.invoke<void>(
          'ar.command',
          {
            'viewId': viewId,
            'action': 'pause',
          },
        ).catchError((_) {}),
      );
    }
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NativeLabPanel(
    title: 'AR空间实验室',
    state: state,
    children: [
      SizedBox(
        height: JobsDemoScale.of(context).height(280),
        child: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
            ? UiKitView(
                viewType: 'jobs_platform_lab/ar',
                creationParams: const {},
                creationParamsCodec: const StandardMessageCodec(),
                onPlatformViewCreated: (id) => setState(() => viewId = id),
              )
            : Center(
                child: Text(platformText(context, '平台不支持')),
              ),
      ),
      Wrap(
        spacing: JobsDemoScale.of(context).width(8),
        runSpacing: JobsDemoScale.of(context).height(8),
        children: [
          for (final e in const {
            'preview': '预览',
            'start': '开始AR',
            'place': '放置模型',
            'smaller': '缩小',
            'larger': '放大',
            'rotate': '旋转',
            'clear': '清空',
          }.entries)
            FilledButton.tonal(
              onPressed: viewId == null ? null : () => command(e.key),
              child: Text(platformText(context, e.value)),
            ),
        ],
      ),
      Wrap(
        spacing: JobsDemoScale.of(context).width(8),
        children: [
          for (final e in const {
            'cube': '方块',
            'sphere': '球体',
            'robot': '机器人',
          }.entries)
            ChoiceChip(
              label: Text(platformText(context, e.value)),
              selected: model == e.key,
              onSelected: (_) {
                setState(() => model = e.key);
                command(
                  'select',
                  {
                    'model': e.key,
                  },
                );
              },
            ),
        ],
      ),
    ],
  );
}
