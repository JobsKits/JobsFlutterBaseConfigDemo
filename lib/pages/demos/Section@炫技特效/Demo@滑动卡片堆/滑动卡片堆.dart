import 'package:jobs_flutter_base_config/commons/demo.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';

// 作用：滑动移出顶部卡片，再使用撤销恢复，观察卡片堆顺序和滑动反馈。
// 独立运行：flutter run -t "lib/pages/demos/Section@炫技特效/Demo@滑动卡片堆/滑动卡片堆.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: SwipeCardsDemo(),
  ),
);

const demoDescription = '滑动移出顶部卡片，再使用撤销恢复，观察卡片堆顺序和滑动反馈。';

class SwipeCardsDemo extends StatefulWidget {
  const SwipeCardsDemo({super.key});
  @override
  State<SwipeCardsDemo> createState() => _SwipeCardsState();
}

class _SwipeCardsState extends State<SwipeCardsDemo> {
  List<String> cards = ['Flutter', 'Dart', 'Jobs', 'iOS'];
  final dismissed = <String>[];
  Offset drag = Offset.zero;
  @override
  void initState() {
    super.initState();
    UiDemoStore.read('cards', cards).then((value) {
      if (mounted && value is List)
        setState(() => cards = value.cast<String>());
    });
  }

  void swipe() {
    if (cards.isEmpty) return;
    setState(() {
      dismissed.add(cards.removeAt(0));
      drag = Offset.zero;
    });
    UiDemoStore.write('cards', cards).then((result) {
      if (mounted && result is List)
        setState(() => cards = result.cast<String>());
    });
  }

  Widget card(int index, double width, JobsDemoScale scale) => Positioned.fill(
    top: scale.height(index * 10),
    bottom: scale.height(index * 6),
    left: scale.width(index * 8),
    right: scale.width(index * 8),
    child: Transform.translate(
      offset: index == 0 ? drag : Offset.zero,
      child: Transform.rotate(
        angle: index == 0 ? drag.dx / scale.width(700) : 0,
        // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
        child: GestureDetector(
          onPanUpdate: index == 0
              ? (event) => setState(() => drag += event.delta)
              : null,
          onPanEnd: index == 0
              ? (_) {
                  if (drag.dx.abs() > width * .28) {
                    swipe();
                  } else {
                    setState(() => drag = Offset.zero);
                  }
                }
              : null,
          child: Card(
            clipBehavior: Clip.antiAlias,
            elevation: scale.radius(4),
            child: Column(
              children: [
                Expanded(
                  child: Image(
                    image: index.isEven
                        ? AppImages.flower
                        : AppImages.carouselFirst,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(scale.radius(20)),
                  child: Text(
                    cards[index],
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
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
      title: Text(uiTr(context, '滑动卡片堆')),
      actions: [
        IconButton(
          tooltip: uiTr(context, '撤销'),
          onPressed: dismissed.isEmpty
              ? null
              : () {
                  setState(
                    () => cards.insert(
                      0,
                      dismissed.removeLast(),
                    ),
                  );
                  UiDemoStore.write('cards', cards).then((result) {
                    if (mounted && result is List)
                      setState(() => cards = result.cast<String>());
                  });
                },
          icon: const Icon(Icons.undo),
        ),
      ],
    ),
    body: cards.isEmpty
        ? uiEmpty(
            context,
            () {
              setState(() => cards = ['Flutter', 'Dart', 'Jobs', 'iOS']);
              UiDemoStore.write('cards', cards).then((result) {
                if (mounted && result is List)
                  setState(() => cards = result.cast<String>());
              });
            },
          )
        : LayoutBuilder(
            builder: (context, constraints) {
              final scale = JobsDemoScale.of(context);
              final width = (constraints.maxWidth - scale.width(40))
                  .clamp(0.0, scale.width(330))
                  .toDouble();
              final height = (constraints.maxHeight - scale.height(30))
                  .clamp(0.0, scale.height(460))
                  .toDouble();
              return Center(
                child: SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    children: [
                      for (
                        var index = (cards.length > 3 ? 2 : cards.length - 1);
                        index >= 0;
                        index--
                      )
                        card(index, constraints.maxWidth, scale),
                    ],
                  ),
                ),
              );
            },
          ),
  );
}
