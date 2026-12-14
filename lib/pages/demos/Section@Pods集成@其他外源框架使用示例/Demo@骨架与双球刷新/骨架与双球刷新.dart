import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

// 作用：触发骨架加载和下拉刷新，观察双球刷新动画、加载中过渡以及内容恢复。
// 独立运行：flutter run -t "lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@骨架与双球刷新/骨架与双球刷新.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: SkeletonRefreshDemo(),
  ),
);

const demoDescription = '触发骨架加载和下拉刷新，观察双球刷新动画、加载中过渡以及内容恢复。';

class SkeletonRefreshDemo extends StatefulWidget {
  const SkeletonRefreshDemo({super.key});
  @override
  State<SkeletonRefreshDemo> createState() => _SkeletonState();
}

class _SkeletonState extends State<SkeletonRefreshDemo>
    with SingleTickerProviderStateMixin {
  // 动画控制器推进动画进度。vsync 让它跟随页面帧，离页时应调用 dispose。
  late final animation = AnimationController(
    vsync: this,
    duration: const Duration(
      milliseconds: 1200,
    ),
  )..repeat();
  bool loading = true;
  List<String> items = ['Flutter', 'Dart', 'Jobs'];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    final values = await UiDemoStore.read('skeleton', items);
    if (!mounted) return;
    setState(() {
      if (values is List) items = values.cast<String>();
      loading = false;
    });
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  Widget balls() => AnimatedBuilder(
    animation: animation,
    builder: (context, _) => Center(
      child: SizedBox(
        width: 90.dw,
        height: 40.dh,
        child: Stack(
          children: List.generate(
            2,
            (i) {
              final angle = animation.value * math.pi * 2 + i * math.pi;
              return Positioned(
                left: JobsDemoScale.of(context).width(
                  30 + math.sin(angle) * 26,
                ),
                top: 10.dh,
                child: Transform.scale(
                  scale: 1 + math.cos(angle) * .2,
                  child: DecoratedBox(
                    decoration: DemoDecorations.circle(
                      color: i == 0
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.tertiary,
                    ),
                    child: SizedBox(
                      width: 20.dw,
                      height: 20.dh,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
  Widget skeleton() => AnimatedBuilder(
    animation: animation,
    builder: (context, _) => ListView(
      children: List.generate(
        6,
        (i) => Opacity(
          opacity:
              .35 + .5 * (.5 + .5 * math.sin(animation.value * math.pi * 2)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
            ),
            title: Container(
              height: 18.dh,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            subtitle: Container(
              margin: EdgeInsets.only(
                top: 10.dh,
              ),
              height: 12.dh,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '骨架与双球刷新')),
      actions: [
        IconButton(
          tooltip: uiTr(context, '刷新'),
          onPressed: load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: Column(
      children: [
        SizedBox(
          height: JobsDemoScale.of(context).height(70),
          child: balls(),
        ),
        Expanded(
          child: loading
              ? skeleton()
              : items.isEmpty
              ? uiEmpty(context, load)
              : JobsAdaptiveRefresh(
                  historyKey: 'demo.skeleton-refresh',
                  onRefresh: load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      for (final item in items)
                        ListTile(
                          title: Text(item),
                          leading: const Icon(Icons.widgets_outlined),
                        ),
                      TextButton(
                        onPressed: () => setState(() => loading = true),
                        child: Text(uiTr(context, '骨架与双球刷新')),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    ),
  );
}
