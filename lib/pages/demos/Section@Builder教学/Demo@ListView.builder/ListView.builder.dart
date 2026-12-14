import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：滚动按需构建的列表，查看 itemBuilder 的索引用法。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@ListView.builder/ListView.builder.dart'

const title = 'ListView.builder';
const description = '滚动按需构建的列表，查看 itemBuilder 的索引用法。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: LazyListItemsDemo(),
  ),
);

class LazyListItemsDemo extends StatelessWidget {
  const LazyListItemsDemo({super.key});

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: ListView.builder(
      itemCount: 40,
      // 列表需要某个位置的内容时才请求这个回调，缓存区也可能提前构建。
      // index 从 0 开始，可用来读取数据列表中的对应项。
      itemBuilder: (context, index) =>
          ListTile(title: Text('列表项 ${index + 1}')),
    ),
  );
}
