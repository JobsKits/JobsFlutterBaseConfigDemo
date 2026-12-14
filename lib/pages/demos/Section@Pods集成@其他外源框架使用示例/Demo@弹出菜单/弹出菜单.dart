import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：打开弹出菜单并触发所选操作，查看选择回调与空菜单的反馈。
// 独立运行：flutter run -t "lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@弹出菜单/弹出菜单.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: PopupMenuDemo(),
  ),
);

const parallelPopupDescription = '打开弹出菜单并触发所选操作，查看选择回调与空菜单的反馈。';

class PopupMenuDemo extends StatefulWidget {
  const PopupMenuDemo({super.key});
  @override
  State<PopupMenuDemo> createState() => _PopupMenuDemoState();
}

class _PopupMenuDemoState extends State<PopupMenuDemo> {
  List<int> _items = [1, 2, 3];
  final Set<int> _favorites = {};
  Future<void> _action(String action, int item) async {
    if (action == '删除') {
      setState(() {
        _items.remove(item);
        _favorites.remove(item);
      });
      return;
    }
    if (action == '收藏') {
      setState(
        () => _favorites.contains(item)
            ? _favorites.remove(item)
            : _favorites.add(item),
      );
      return;
    }
    await Clipboard.setData(
      ClipboardData(
        text: 'Jobs Demo $item',
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, '已复制')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: parallelPopupDescription,
      title: Text(tr(context, '弹出菜单')),
    ),
    body: _items.isEmpty
        ? JobsEmptyState(
            title: '暂无数据',
            onReload: () => setState(() => _items = [1, 2, 3]),
          )
        : ListView(
            padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
            children: _items
                .map(
                  (item) => Card(
                    margin: EdgeInsets.only(
                      bottom: JobsDemoScale.of(context).height(12),
                    ),
                    child: ListTile(
                      title: Text('Jobs Demo $item'),
                      leading: Icon(
                        _favorites.contains(item)
                            ? Icons.favorite
                            : Icons.favorite_outline,
                      ),
                      subtitle: Text(tr(context, '弹出菜单')),
                      trailing: PopupMenuButton<String>(
                        onSelected: (action) => _action(action, item),
                        itemBuilder: (_) => ['复制', '收藏', '删除']
                            .map(
                              (key) => PopupMenuItem(
                                value: key,
                                child: Text(tr(context, key)),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
  );
}
