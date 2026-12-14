import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：查看不同高度的样例如何排列成瀑布流，再加载更多条目观察列分配。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@瀑布流/瀑布流.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: MasonryDemo(),
  ),
);

const parallelMasonryDescription = '查看不同高度的样例如何排列成瀑布流，再加载更多条目观察列分配。';

class MasonryDemo extends StatefulWidget {
  const MasonryDemo({super.key});
  @override
  State<MasonryDemo> createState() => _MasonryDemoState();
}

class _MasonryDemoState extends State<MasonryDemo> {
  int _count = 16;
  final Set<int> _favorites = {};
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: parallelMasonryDescription,
      title: Text(tr(context, '瀑布流')),
    ),
    // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
    body: LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 220).floor().clamp(2, 4);
        return ListView(
          padding: EdgeInsets.all(JobsDemoScale.of(context).radius(16)),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                columns,
                (column) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: JobsDemoScale.of(context).width(5),
                    ),
                    child: Column(
                      children: [
                        for (int i = column; i < _count; i += columns)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: JobsDemoScale.of(context).height(10),
                            ),
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                  JobsDemoScale.of(context).radius(12),
                                ),
                                onTap: () => setState(
                                  () => _favorites.contains(i)
                                      ? _favorites.remove(i)
                                      : _favorites.add(i),
                                ),
                                child: SizedBox(
                                  height: 120 + (i * 47 % 140).toDouble(),
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                      JobsDemoScale.of(context).radius(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            '${tr(context, '条目')} ${i + 1}',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                        ),
                                        const Spacer(),
                                        Align(
                                          alignment: Alignment.bottomRight,
                                          child: Icon(
                                            _favorites.contains(i)
                                                ? Icons.favorite
                                                : Icons.favorite_outline,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                        ),
                                      ],
                                    ),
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
            SizedBox(
              height: JobsDemoScale.of(context).height(12),
            ),
            FilledButton.tonal(
              onPressed: () => setState(() => _count += 12),
              child: Text(tr(context, '加载更多')),
            ),
          ],
        );
      },
    ),
  );
}
