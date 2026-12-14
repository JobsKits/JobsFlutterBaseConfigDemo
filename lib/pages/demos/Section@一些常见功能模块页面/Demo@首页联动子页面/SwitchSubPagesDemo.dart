import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：操作首页和子页的联动入口，观察页索引与显示内容如何同步。
// 独立运行：flutter run -t "lib/pages/demos/Section@一些常见功能模块页面/Demo@首页联动子页面/SwitchSubPagesDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '首页联动子页面',
);

const demoDescription = '操作首页和子页的联动入口，观察页索引与显示内容如何同步。';

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    MainPage(),
    title: '首页联动子页面',
  ),
);

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with TickerProviderStateMixin {
  final List<String> topTabs = ['活动', '任务', 'VIP', '利息宝', '返水'];

  late TabController _mainTabController;

  @override
  void initState() {
    _mainTabController = TabController(
      length: topTabs.length,
      vsync: this,
    );
    super.initState();
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: topTabs.length,
      child: Scaffold(
        appBar: JobsDemoAppBar(
          description: demoDescription,
          title: TabBar(
            controller: _mainTabController,
            isScrollable: true,
            indicatorColor: colors.primary,
            labelColor: colors.primary,
            unselectedLabelColor: colors.onSurface,
            labelStyle: Theme.of(context).textTheme.titleSmall,
            tabs: topTabs
                .map(
                  (e) => Tab(
                    text: e,
                  ),
                )
                .toList(),
          ),
          backgroundColor: colors.surface,
        ),
        body: TabBarView(
          controller: _mainTabController,
          children: topTabs
              .map(
                (e) => SubPage(
                  title: e,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class SubPage extends StatefulWidget {
  final String title;
  const SubPage({
    super.key,
    required this.title,
  });

  @override
  State<SubPage> createState() => _SubPageState();
}

class _SubPageState extends State<SubPage> {
  int selectedIndex = 0;

  // 不同 Tab（活动/任务/VIP...）对应不同菜单内容
  late List<String> menuList;

  @override
  void initState() {
    super.initState();
    final int suffix = _tabIndexSuffix(widget.title);
    menuList = [
      '日常',
      '新人',
      '电子',
      '体育',
      '棋牌',
      '真人',
      '捕鱼',
      '钱包教程',
    ].map((e) => '$e.$suffix').toList();
  }

  // 为每个 Tab 页标记一个唯一编号后缀
  int _tabIndexSuffix(String title) {
    switch (title) {
      case '活动':
        return 1;
      case '任务':
        return 2;
      case 'VIP':
        return 3;
      case '利息宝':
        return 4;
      case '返水':
        return 5;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        // 左侧菜单
        Container(
          width: demoScale.width(80),
          color: colors.surfaceContainerLow,
          // 列表按需构建可见条目。itemCount 是数量，itemBuilder 按索引提供每行。
          child: ListView.builder(
            itemCount: menuList.length,
            itemBuilder: (context, index) {
              final bool selected = index == selectedIndex;
              // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
              return GestureDetector(
                onTap: () => setState(() => selectedIndex = index),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: demoScale.width(5),
                    vertical: demoScale.height(12),
                  ),
                  decoration: DemoDecorations.leftEdge(
                    color: selected ? colors.primary : Colors.transparent,
                    stroke: selected ? colors.onPrimary : Colors.transparent,
                    width: demoScale.width(4),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.star,
                        size: demoScale.radius(18),
                        color: selected ? colors.onPrimary : colors.onSurface,
                      ),
                      SizedBox(
                        height: demoScale.height(4),
                      ),
                      LegacyText(
                        menuList[index],
                        textAlign: TextAlign.center,
                        softWrap: true,
                        style: AppTextStyles.text(
                          fontSize: demoScale.font(12),
                          color: selected ? colors.onPrimary : colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // 右侧内容
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(demoScale.radius(12)),
            itemCount: 5,
            itemBuilder: (_, index) => _ActivityCard(
              title:
                  '${widget.title} - ${menuList[selectedIndex]} 活动 ${index + 1}',
              subtitle: '神秘彩金等你来拿',
              icon: Icons.mail,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _ActivityCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.only(
        bottom: demoScale.height(12),
      ),
      color: colors.surfaceContainerHigh,
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(demoScale.radius(12)),
        child: Row(
          children: [
            Icon(
              icon,
              size: demoScale.radius(24),
              color: colors.primary,
            ),
            SizedBox(
              width: demoScale.width(10),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LegacyText(
                    title,
                    softWrap: true,
                    style: AppTextStyles.text(
                      fontSize: demoScale.font(16),
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  SizedBox(
                    height: demoScale.height(4),
                  ),
                  LegacyText(
                    subtitle,
                    softWrap: true,
                    style: AppTextStyles.text(
                      fontSize: demoScale.font(14),
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const MainPage();
