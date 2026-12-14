import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：上下滚动折叠页头和混合列表，观察不同 Sliver 在同一视口中的关系。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@折叠头与混合列表/SliverToBoxAdapterDemo1.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '折叠头与混合列表',
);

const demoDescription = '上下滚动折叠页头和混合列表，观察不同 Sliver 在同一视口中的关系。';

// 公共测试器路径

// 不自动滚动
void legacyOriginalMain() =>
    legacyCaptureApp(const JobsMaterialRunner(SmoothScrollDemo()));

class SmoothScrollDemo extends StatelessWidget {
  const SmoothScrollDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Smooth Scroll Demo'),
      ),
      // CustomScrollView 接收 slivers，让不同滚动区段共用同一个滚动位置。
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: demoScale.height(150.0),
            flexibleSpace: FlexibleSpaceBar(
              title: LegacyText('Smooth Scroll'),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (
                BuildContext context,
                int index,
              ) {
                return ListTile(
                  title: LegacyText('Item #$index'),
                );
              },
              childCount: 20,
            ),
          ),
          // 把普通 Widget 作为一段 sliver，便于将其放进 CustomScrollView 的 slivers。
          SliverToBoxAdapter(
            child: Container(
              height: demoScale.height(200.0),
              color: Colors.blue,
              child: Center(
                child: LegacyText(
                  'SliverToBoxAdapter Content',
                  style: AppTextStyles.text(
                    color: Colors.white,
                    fontSize: demoScale.font(20),
                  ),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (
                BuildContext context,
                int index,
              ) {
                return ListTile(
                  title: LegacyText('Item #${index + 20}'),
                );
              },
              childCount: 20,
            ),
          ),
        ],
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const SmoothScrollDemo();
