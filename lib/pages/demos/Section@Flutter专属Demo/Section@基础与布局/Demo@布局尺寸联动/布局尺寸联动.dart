import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../../demo_hub/extra_support.dart';

// 作用：调整父视图尺寸，比较不同布局模式下子视图沿轴向联动缩放的效果。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@布局尺寸联动/布局尺寸联动.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: extraLayoutDescription,
    home: ResizeLayoutLabDemo(),
  ),
);

const extraLayoutDescription = '调整父视图尺寸，比较不同布局模式下子视图沿轴向联动缩放的效果。';

class ResizeLayoutLabDemo extends StatefulWidget {
  const ResizeLayoutLabDemo({super.key});
  @override
  State<ResizeLayoutLabDemo> createState() => _State();
}

class _State extends State<ResizeLayoutLabDemo> {
  double width = 300, height = 400;
  bool linked = true;
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return ExtraFrame(
      title: '布局尺寸联动',
      children: [
        Text('${extraTr(context, '宽度')} ${width.round()}'),
        Slider(
          min: 200,
          max: 500,
          value: width,
          onChanged: (v) => setState(() => width = v),
        ),
        Text('${extraTr(context, '高度')} ${height.round()}'),
        Slider(
          min: 200,
          max: 500,
          value: height,
          onChanged: (v) => setState(() => height = v),
        ),
        SwitchListTile(
          title: Text(extraTr(context, '子视图随父级缩放')),
          value: linked,
          onChanged: (v) => setState(() => linked = v),
        ),
        SizedBox(
          height: demoScale.height(360),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: AnimatedContainer(
                duration: const Duration(
                  milliseconds: 250,
                ),
                width: width,
                height: height,
                color: colors.primaryContainer,
                child: Stack(
                  children: [
                    Positioned(
                      left: demoScale.width(20),
                      top: demoScale.height(20),
                      child: Container(
                        width: linked ? width / 2 : demoScale.width(100),
                        height: linked ? height * .3 : demoScale.height(60),
                        color: colors.tertiaryContainer,
                        alignment: Alignment.center,
                        child: const Text('fitHor(20,20,100,60)'),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: linked ? height * .4 : demoScale.height(80),
                      child: Container(
                        width: linked
                            ? width - demoScale.width(50)
                            : demoScale.width(150),
                        height: linked ? height * .3 : demoScale.height(120),
                        color: colors.secondaryContainer,
                        alignment: Alignment.center,
                        child: Text(
                          '${(linked ? width - 50 : 150).round()} × ${(linked ? height * .3 : 120).round()}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
