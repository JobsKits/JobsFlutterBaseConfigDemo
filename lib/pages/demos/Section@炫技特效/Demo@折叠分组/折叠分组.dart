import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：展开和折叠样例分组，查看组内条目的显隐状态并恢复默认。
// 独立运行：flutter run -t "lib/pages/demos/Section@炫技特效/Demo@折叠分组/折叠分组.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: CollapsibleGroupsDemo(),
  ),
);

const parallelGroupsDescription = '展开和折叠样例分组，查看组内条目的显隐状态并恢复默认。';

class CollapsibleGroupsDemo extends StatefulWidget {
  const CollapsibleGroupsDemo({super.key});
  @override
  State<CollapsibleGroupsDemo> createState() => _CollapsibleGroupsDemoState();
}

class _CollapsibleGroupsDemoState extends State<CollapsibleGroupsDemo> {
  final Set<String> _selected = {};
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: parallelGroupsDescription,
      title: Text(tr(context, '折叠分组')),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
      children: [
        for (final group in ['基础与布局', '交互与动画', '数据与状态'])
          Card(
            margin: EdgeInsets.only(
              bottom: JobsDemoScale.of(context).height(12),
            ),
            child: ExpansionTile(
              key: PageStorageKey(group),
              initiallyExpanded: group == '基础与布局',
              title: Text(tr(context, group)),
              children: List.generate(
                4,
                (i) {
                  final id = '$group$i';
                  return CheckboxListTile(
                    title: Text('${tr(context, '条目')} ${i + 1}'),
                    value: _selected.contains(id),
                    onChanged: (value) => setState(
                      () => value! ? _selected.add(id) : _selected.remove(id),
                    ),
                  );
                },
              ),
            ),
          ),
        SizedBox(
          height: JobsDemoScale.of(context).height(16),
        ),
        OutlinedButton(
          onPressed: () => setState(_selected.clear),
          child: Text(tr(context, '恢复默认')),
        ),
      ],
    ),
  );
}
