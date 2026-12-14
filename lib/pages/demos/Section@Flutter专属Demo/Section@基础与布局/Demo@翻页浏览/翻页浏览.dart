import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：拖动页面或按上一页、下一页查看样例，观察当前页索引与首尾边界。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@翻页浏览/翻页浏览.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: PageBrowsingDemo(),
  ),
);

const parallelPagesDescription = '拖动页面或按上一页、下一页查看样例，观察当前页索引与首尾边界。';

class PageBrowsingDemo extends StatefulWidget {
  const PageBrowsingDemo({super.key});
  @override
  State<PageBrowsingDemo> createState() => _PageBrowsingDemoState();
}

class _PageBrowsingDemoState extends State<PageBrowsingDemo> {
  // PageController 管理页码和每屏显示比例。若由当前页面创建，离页时释放控制器。
  final _controller = PageController(
    viewportFraction: .86,
  );
  int _index = 0;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) => _controller.animateToPage(
    page,
    duration: const Duration(
      milliseconds: 280,
    ),
    curve: Curves.easeOutCubic,
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: parallelPagesDescription,
      title: Text(tr(context, '翻页浏览')),
    ),
    body: Column(
      children: [
        Expanded(
          // PageView 让页面按整页切换。controller 可以控制页码，onPageChanged 在可见页切换后通知。
          child: PageView.builder(
            controller: _controller,
            itemCount: 5,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => Padding(
              padding: EdgeInsets.symmetric(
                horizontal: JobsDemoScale.of(context).width(8),
                vertical: JobsDemoScale.of(context).height(24),
              ),
              child: Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Center(
                  child: Text(
                    '${i + 1}',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(
          '${_index + 1} / 5',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Padding(
          padding: EdgeInsets.all(JobsDemoScale.of(context).radius(24)),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: JobsDemoScale.of(context).width(16),
            runSpacing: JobsDemoScale.of(context).height(8),
            children: [
              OutlinedButton(
                onPressed: _index > 0 ? () => _go(_index - 1) : null,
                child: Text(tr(context, '上一页')),
              ),
              FilledButton(
                onPressed: _index < 4 ? () => _go(_index + 1) : null,
                child: Text(tr(context, '下一页')),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
