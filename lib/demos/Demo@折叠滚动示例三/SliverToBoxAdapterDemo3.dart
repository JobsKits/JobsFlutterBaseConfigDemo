// 独立运行：flutter run -t "lib/demos/Demo@折叠滚动示例三/SliverToBoxAdapterDemo3.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

const demoDescription =
    '滚动折叠页头并切换内容，观察第三种折叠滚动配置。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: '折叠滚动示例三');

// 公共测试器路径

void legacyOriginalMain() =>
    legacyCaptureApp(const JobsMaterialRunner(StopAutoScrollDemo()));

class StopAutoScrollDemo extends StatefulWidget {
  const StopAutoScrollDemo({super.key});

  @override
  State<StopAutoScrollDemo> createState() => _StopAutoScrollDemoState();
}

class _StopAutoScrollDemoState extends State<StopAutoScrollDemo> {
  final ScrollController _scrollController = ScrollController();
  int _currentIndex = 0;
  bool _scrolling = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoScroll();
    });
  }

  void _autoScroll() async {
    while (_scrolling) {
      if (_scrollController.hasClients) {
        const itemHeight = 56.0; // Assuming each item has a height of 56.0
        await _scrollController.animateTo(
          _currentIndex * itemHeight,
          duration: const Duration(milliseconds: 500),
          curve: Curves.linear,
        );
        await Future.delayed(const Duration(seconds: 1));
        _currentIndex++;
        if (_currentIndex >= 40) {
          // Assuming there are 40 items in total
          _currentIndex = 0;
          _scrollController.jumpTo(0);
        }
      }
    }
  }

  @override
  void dispose() {
    _scrolling = false;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(description: demoDescription, title: const LegacyText('Stop Auto Scroll Demo')),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: demoScale.height(150.0),
            flexibleSpace: FlexibleSpaceBar(
              title: LegacyText('Stop Auto Scroll'),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((
              BuildContext context,
              int index,
            ) {
              return ListTile(title: LegacyText('Item #$index'));
            }, childCount: 20),
          ),
          SliverToBoxAdapter(
            child: Container(
              height: demoScale.height(200.0),
              color: Colors.red,
              child: Center(
                child: LegacyText(
                  'SliverToBoxAdapter Content',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: demoScale.font(20),
                  ),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((
              BuildContext context,
              int index,
            ) {
              return ListTile(title: LegacyText('Item #${index + 20}'));
            }, childCount: 20),
          ),
        ],
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'SliverToBoxAdapterDemo3',
);
