import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：切换滚动行为并观察指示器的显示与位置反馈。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@滚动指示器控制/ShowsVerticalScrollIndicator.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '滚动指示器控制',
);

const demoDescription = '切换滚动行为并观察指示器的显示与位置反馈。';

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    ScrollViewWithScrollbar(),
    title: 'Scroll View with Scrollbar',
  ),
);

class ScrollViewWithScrollbar extends StatefulWidget {
  const ScrollViewWithScrollbar({super.key});
  @override
  State<ScrollViewWithScrollbar> createState() =>
      _ScrollViewWithScrollbarState();
}

class _ScrollViewWithScrollbarState extends State<ScrollViewWithScrollbar> {
  final ScrollController _scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return RawScrollbar(
      thumbColor: Theme.of(context).colorScheme.primary,
      thickness: scale.width(6),
      controller: _scrollController,
      thumbVisibility: true, // 始终显示滚动条
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: List.generate(
            50,
            (index) => ListTile(
              title: LegacyText(
                'Item $index',
                style: AppTextStyles.sized(
                  fontSize: scale.font(16),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'ShowsVerticalScrollIndicator',
);
