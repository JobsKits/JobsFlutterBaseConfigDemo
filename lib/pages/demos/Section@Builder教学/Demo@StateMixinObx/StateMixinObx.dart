import 'package:get/get.dart'
    show GetxController, RxStatus, StateExt, StateMixin;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：用 controller.obx 按加载、成功、空内容和失败状态构建。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@StateMixinObx/StateMixinObx.dart'

const title = 'StateMixin.obx';
const description = '用 controller.obx 按加载、成功、空内容和失败状态构建。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: ControllerStatusBuilderDemo(),
  ),
);

class _MessageController extends GetxController with StateMixin<String> {
  void loading() => change(null, status: RxStatus.loading());
  void succeed() => change('已读到内容', status: RxStatus.success());
  void empty() => change(null, status: RxStatus.empty());
  void fail() => change(null, status: RxStatus.error('示例错误'));
}

class ControllerStatusBuilderDemo extends StatefulWidget {
  const ControllerStatusBuilderDemo({super.key});

  @override
  State<ControllerStatusBuilderDemo> createState() =>
      _ControllerStatusBuilderDemoState();
}

class _ControllerStatusBuilderDemoState
    extends State<ControllerStatusBuilderDemo> {
  final _controller = _MessageController()..loading();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        // 成功时调用第一个回调，其他状态使用对应的备用组件。
        _controller.obx(
          (message) => Text(message ?? ''),
          onLoading: const Text('正在加载'),
          onEmpty: const Text('暂无内容'),
          onError: (message) => Text(message ?? '读取失败'),
        ),
        Wrap(
          spacing: JobsDemoScale.of(context).width(8),
          children: [
            TextButton(onPressed: _controller.loading, child: const Text('等待')),
            TextButton(onPressed: _controller.succeed, child: const Text('成功')),
            TextButton(onPressed: _controller.empty, child: const Text('空内容')),
            TextButton(onPressed: _controller.fail, child: const Text('失败')),
          ],
        ),
      ],
    ),
  );
}
