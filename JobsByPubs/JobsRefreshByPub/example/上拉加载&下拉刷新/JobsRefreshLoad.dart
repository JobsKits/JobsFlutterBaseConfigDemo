import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_refresh_load/jobs_refresh_load.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示包内控制器驱动的下拉刷新与上拉加载。

void main() => runApp(const JobsDemoApp(
      title: 'JobsRefreshLoad',
      home: DemoPage(),
    ));

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  late final JobsRefreshLoadController<String> controller;

  @override
  void initState() {
    super.initState();
    // 初始化控制器：模拟分页加载
    controller = JobsRefreshLoadController<String>(
      pageSize: 20,
      fetchPage: (page, size) async {
        await Future.delayed(const Duration(
          milliseconds: 800,
        )); // 模拟网络延迟
        if (page > 3) return []; // 模拟最多三页
        return List.generate(
          size,
          (i) => "Item ${(page - 1) * size + i + 1}",
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsRefreshLoad'),
      ),
      body: SafeArea(
        child: JobsRefreshLoadList<String>(
          controller: controller,
          zebra: true,
          itemBuilder: (
            ctx,
            item,
            index,
          ) {
            final scale = JobsDemoScale.of(ctx);
            return ListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: scale.width(16),
              ),
              minTileHeight: scale.height(56),
              title: Text(
                item,
                style: TextStyle(
                  fontSize: scale.font(16),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
