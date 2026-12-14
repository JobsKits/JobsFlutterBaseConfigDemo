import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：先测量 A 再依据它的宽度定位 B。每个子项用 LayoutId 标识，让委托决定测量顺序和相互位置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CustomMultiChildLayout多子项布局代理/custom_multi_child_layout_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CustomMultiChildLayout',
    home: CustomMultiChildLayoutTeachingDemo(),
  ),
);

const customMultiChildLayoutDescription =
    '先测量 A 再依据它的宽度定位 B。每个子项用 LayoutId 标识，让委托决定测量顺序和相互位置。';

class CustomMultiChildLayoutTeachingDemo extends StatelessWidget {
  const CustomMultiChildLayoutTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final labelStyle = AppTextStyles.text(
      fontSize: scale.font(18),
      color: colors.onPrimaryContainer,
    );
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CustomMultiChildLayout'),
        description: customMultiChildLayoutDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(208),
            height: scale.height(104),
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: CustomMultiChildLayout(
                key: const ValueKey(
                  'custom-multi-child-layout-example',
                ), // 组件身份。
                delegate: _PairLayoutDelegate(
                  gap: scale.width(10),
                ), // 布局多个子项的委托。
                children: [
                  // 通过各自 LayoutId 向委托提供待布局子组件。
                  LayoutId(
                    id: 'first',
                    child: SizedBox(
                      width: scale.width(66),
                      height: scale.height(46),
                      child: ColoredBox(
                        color: colors.primaryContainer,
                        child: Center(
                          child: Text(
                            'A',
                            style: labelStyle,
                          ),
                        ),
                      ),
                    ),
                  ),
                  LayoutId(
                    id: 'second',
                    child: SizedBox(
                      width: scale.width(52),
                      height: scale.height(36),
                      child: ColoredBox(
                        color: colors.primaryContainer,
                        child: Center(
                          child: Text(
                            'B',
                            style: labelStyle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PairLayoutDelegate extends MultiChildLayoutDelegate {
  _PairLayoutDelegate({required this.gap});

  final double gap;

  @override
  void performLayout(Size size) {
    final constraints = BoxConstraints.loose(size);
    final first = layoutChild('first', constraints);
    final second = layoutChild('second', constraints);
    final left = (size.width - first.width - second.width - gap) / 2;
    positionChild(
      'first',
      Offset(
        left,
        (size.height - first.height) / 2,
      ),
    );
    positionChild(
      'second',
      Offset(
        left + first.width + gap,
        (size.height - second.height) / 2,
      ),
    );
  }

  @override
  bool shouldRelayout(_PairLayoutDelegate oldDelegate) =>
      oldDelegate.gap != gap;
}
