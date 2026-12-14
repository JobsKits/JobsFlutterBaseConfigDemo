import 'package:get/get.dart' show BindingsBuilder, Get, Inst;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：先登记一个工厂，观察首次查找依赖时才创建实例。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@BindingsBuilder/BindingsBuilder.dart'

const title = 'BindingsBuilder';
const description = '先登记一个工厂，观察首次查找依赖时才创建实例。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: DependencyBindingsDemo(),
  ),
);

class _LessonService {
  const _LessonService();

  final message = '已经创建实例';
}

class DependencyBindingsDemo extends StatefulWidget {
  const DependencyBindingsDemo({super.key});

  @override
  State<DependencyBindingsDemo> createState() => _DependencyBindingsDemoState();
}

class _DependencyBindingsDemoState extends State<DependencyBindingsDemo> {
  late final _tag = UniqueKey().toString();
  bool _registered = false;
  _LessonService? _service;

  void _bind() {
    final binding = BindingsBuilder(() {
      Get.lazyPut<_LessonService>(_LessonService.new, tag: _tag);
    });
    // GetPage 会在进入路由时执行绑定。本例用按钮模拟绑定执行这一步。
    binding.dependencies();
    setState(() => _registered = true);
  }

  @override
  void dispose() {
    if (_registered) {
      Get.delete<_LessonService>(tag: _tag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: BuilderDemoControls(
      children: [
        Text(_service?.message ?? (_registered ? '工厂已登记' : '尚未绑定')),
        FilledButton(
          onPressed: _registered ? null : _bind,
          child: const Text('执行绑定'),
        ),
        OutlinedButton(
          onPressed: _registered && _service == null
              ? () => setState(
                  () => _service = Get.find<_LessonService>(tag: _tag),
                )
              : null,
          child: const Text('查找实例'),
        ),
      ],
    ),
  );
}
