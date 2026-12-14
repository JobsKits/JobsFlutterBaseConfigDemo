import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/ui_parity_strings.dart';

// 作用：打开底部面板、锚点气泡和独立浮层，比较各容器的展示方式、交互与关闭行为。
// 独立运行：flutter run -t "lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@弹出容器/弹出容器.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: PresentationContainersDemo(),
    title: '弹出容器',
  ),
);

const demoDescription = '打开底部面板、锚点气泡和独立浮层，比较各容器的展示方式、交互与关闭行为。';

class PresentationContainersDemo extends StatelessWidget {
  const PresentationContainersDemo({super.key});
  void sheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .5,
        minChildSize: .35,
        maxChildSize: .9,
        snap: true,
        snapSizes: const [.5, .9],
        builder: (context, controller) => _ContainerContent(
          scrollController: controller,
        ),
      ),
    );
  }

  void popover(BuildContext context) {
    final box = context.findRenderObject() as RenderBox;
    final anchor = box.localToGlobal(Offset.zero) & box.size;
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: uiTr(context, '取消'),
      barrierColor: Colors.black26,
      transitionDuration: const Duration(
        milliseconds: 180,
      ),
      pageBuilder:
          (
            context,
            _,
            __,
          ) => LayoutBuilder(
            builder: (context, constraints) {
              final demoScale = JobsDemoScale.of(context);
              final horizontalMargin = demoScale.width(12);
              final verticalMargin = demoScale.height(12);
              final gap = demoScale.height(8);
              final width = math.min(
                demoScale.width(320),
                math.max(
                  0.0,
                  constraints.maxWidth - 2 * horizontalMargin,
                ),
              );
              final visibleBottom =
                  constraints.maxHeight -
                  MediaQuery.viewInsetsOf(context).bottom -
                  verticalMargin;
              final below = visibleBottom - anchor.bottom - gap;
              final above = anchor.top - verticalMargin - gap;
              final showBelow =
                  below >= demoScale.height(180) || below >= above;
              final available = math.max(
                demoScale.height(80),
                showBelow ? below : above,
              );
              final height = math.min(
                demoScale.height(350),
                available,
              );
              final left = anchor.left
                  .clamp(
                    horizontalMargin,
                    math.max(
                      horizontalMargin,
                      constraints.maxWidth - width - horizontalMargin,
                    ),
                  )
                  .toDouble();
              final top =
                  (showBelow ? anchor.bottom + gap : anchor.top - height - gap)
                      .clamp(
                        verticalMargin,
                        math.max(
                          verticalMargin,
                          visibleBottom - height,
                        ),
                      )
                      .toDouble();
              return Stack(
                children: [
                  Positioned(
                    left: left,
                    top: top,
                    width: width,
                    height: height,
                    child: Material(
                      key: const ValueKey('anchored-popover'),
                      elevation: demoScale.radius(16),
                      clipBehavior: Clip.antiAlias,
                      borderRadius: BorderRadius.circular(demoScale.radius(16)),
                      child: const _ContainerContent(),
                    ),
                  ),
                ],
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '弹出容器')),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(24)),
      children: [
        FilledButton(
          key: const ValueKey('presentation-sheet'),
          onPressed: () => sheet(context),
          child: Text(uiTr(context, '半屏')),
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(16),
        ),
        OutlinedButton(
          key: const ValueKey('presentation-fullscreen'),
          // push 把新路由放到当前页面上方。异步结果等目标页 pop 后才返回。
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (context) => Scaffold(
                appBar: JobsDemoAppBar(
                  description: demoDescription,
                  title: Text(uiTr(context, '全屏')),
                ),
                body: const _ContainerContent(),
              ),
            ),
          ),
          child: Text(uiTr(context, '全屏')),
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(16),
        ),
        Builder(
          builder: (anchorContext) => OutlinedButton(
            key: const ValueKey('presentation-popover'),
            onPressed: () => popover(anchorContext),
            child: Text(uiTr(context, '气泡')),
          ),
        ),
      ],
    ),
  );
}

class _ContainerContent extends StatefulWidget {
  const _ContainerContent({this.scrollController});
  final ScrollController? scrollController;
  @override
  State<_ContainerContent> createState() => _ContainerState();
}

class _ContainerState extends State<_ContainerContent> {
  int count = 0;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(
        JobsDemoScale.of(context).width(20),
        JobsDemoScale.of(context).height(20),
        JobsDemoScale.of(context).width(20),
        JobsDemoScale.of(context).height(20) +
            MediaQuery.viewInsetsOf(context).bottom,
      ),
      children: [
        Text(
          '$count',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        FilledButton(
          onPressed: () => setState(() => count++),
          child: Text(uiTr(context, '增加')),
        ),
        TextField(
          decoration: InputDecoration(
            labelText: uiTr(context, '内容'),
          ),
        ),
        TextButton(
          // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
          onPressed: () => Navigator.pop(context),
          child: Text(uiTr(context, '取消')),
        ),
      ],
    ),
  );
}
