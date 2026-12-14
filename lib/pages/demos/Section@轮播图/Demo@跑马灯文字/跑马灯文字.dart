import 'dart:math' as math;
import 'package:jobs_flutter_base_config/commons/demo.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

// 作用：比较连续滚动、间隔分页和分页轮播三种跑马灯方式，观察短文本与超长文本的适配。
// 独立运行：flutter run -t "lib/pages/demos/Section@轮播图/Demo@跑马灯文字/跑马灯文字.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: MarqueeTextDemo(),
    title: '跑马灯文字',
  ),
);

const demoDescription = '比较连续滚动、间隔分页和分页轮播三种跑马灯方式，观察短文本与超长文本的适配。';

class MarqueeTextDemo extends StatefulWidget {
  const MarqueeTextDemo({super.key});
  @override
  State<MarqueeTextDemo> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeTextDemo> {
  // 控制器保存输入框文本和选区。把它交给 controller，离页时调用 dispose。
  final input = TextEditingController(
    text: 'Jobs Flutter • UIKit • SwiftUI • Dart',
  );
  double speed = 40, interval = 2;
  bool playing = true, pictures = false, fit = true;
  int direction = 0, mode = 0, taps = 0, longPresses = 0, current = 0;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  double contentWidth(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final painter = TextPainter(
      text: TextSpan(
        text: '${input.text} 1',
        style: Theme.of(context).textTheme.labelLarge,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width + scale.width(72);
    painter.dispose();
    return math.max(scale.width(100), width);
  }

  Widget item(BuildContext context, int index) => Padding(
    padding: EdgeInsets.all(JobsDemoScale.of(context).radius(4)),
    child: pictures
        ? GestureDetector(
            onTap: () => setState(() => taps++),
            onLongPress: () => setState(() => longPresses++),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Image(
                  image: AppImages.flower,
                  fit: BoxFit.cover,
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.surface.withValues(
                      alpha: .9,
                    ),
                    child: Text(
                      '${uiTr(context, '图片')} ${index + 1}',
                      style: AppTextStyles.colored(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        : TextButton.icon(
            onPressed: () => setState(() => taps++),
            onLongPress: () => setState(() => longPresses++),
            icon: const Icon(Icons.campaign),
            label: Text(
              '${input.text} ${index + 1}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '跑马灯文字')),
    ),
    // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
    body: LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
        children: [
          TextField(
            controller: input,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: uiTr(context, '内容'),
            ),
          ),
          SizedBox(
            height: JobsDemoScale.of(context).height(12),
          ),
          Wrap(
            spacing: JobsDemoScale.of(context).width(6),
            children: [
              for (var i = 0; i < 4; i++)
                ChoiceChip(
                  label: Text(
                    uiTr(
                      context,
                      ['左', '右', '上', '下'][i],
                    ),
                  ),
                  selected: direction == i,
                  onSelected: (_) => setState(() => direction = i),
                ),
            ],
          ),
          Wrap(
            spacing: JobsDemoScale.of(context).width(6),
            children: [
              for (var i = 0; i < 3; i++)
                ChoiceChip(
                  label: Text(
                    uiTr(
                      context,
                      ['连续滚动', '间隔分页', '分页轮播'][i],
                    ),
                  ),
                  selected: mode == i,
                  onSelected: (_) => setState(() => mode = i),
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(uiTr(context, '图片')),
            value: pictures,
            onChanged: (value) => setState(() => pictures = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(uiTr(context, '内容自适应')),
            value: fit,
            onChanged: (value) => setState(() => fit = value),
          ),
          SizedBox(
            height: JobsDemoScale.of(context).height(12),
          ),
          SizedBox(
            height: pictures
                ? JobsDemoScale.of(context).height(160)
                : JobsDemoScale.of(context).height(104),
            child: DecoratedBox(
              decoration: DemoDecorations.outline(
                stroke: Theme.of(context).colorScheme.outline,
              ),
              child: JobsMarqueeView(
                key: ValueKey('$direction-$mode-$pictures-$fit'),
                itemCount: 3,
                itemBuilder: item,
                direction: [
                  AxisDirection.left,
                  AxisDirection.right,
                  AxisDirection.up,
                  AxisDirection.down,
                ][direction],
                mode: JobsMarqueeMode.values[mode],
                itemExtent: direction < 2
                    ? (mode == 2 || !fit || pictures
                          ? math.max(
                              JobsDemoScale.of(context).width(100),
                              constraints.maxWidth -
                                  JobsDemoScale.of(context).width(40),
                            )
                          : contentWidth(context))
                    : pictures
                    ? JobsDemoScale.of(context).height(160)
                    : JobsDemoScale.of(context).height(104),
                speed: speed,
                interval: Duration(
                  milliseconds: (interval * 1000).round(),
                ),
                paused: !playing,
                onItemChanged: (value) {
                  if (mounted) setState(() => current = value);
                },
              ),
            ),
          ),
          Text(
            '${uiTr(context, '条目')}: ${current + 1} · ${uiTr(context, '点击')}: $taps · ${uiTr(context, '长按')}: $longPresses',
          ),
          Text('${uiTr(context, '速度')}: ${speed.round()} px/s'),
          Slider(
            value: speed,
            min: 10,
            max: 200,
            onChanged: (value) => setState(() => speed = value),
          ),
          Text('${uiTr(context, '间隔')}: ${interval.toStringAsFixed(1)}s'),
          Slider(
            value: interval,
            min: .5,
            max: 5,
            onChanged: (value) => setState(() => interval = value),
          ),
          FilledButton(
            onPressed: () => setState(() => playing = !playing),
            child: Text(
              uiTr(
                context,
                playing ? '暂停' : '播放',
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
