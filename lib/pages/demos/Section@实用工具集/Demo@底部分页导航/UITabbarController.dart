import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：切换底部导航项，查看页面切换与当前选中项如何同步。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用工具集/Demo@底部分页导航/UITabbarController.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '底部分页导航',
);

const demoDescription = '切换底部导航项，查看页面切换与当前选中项如何同步。';

// 公共测试器路径

// 高仿iOC.UITabbarController
// 真机运行如果出现空白页面的解决方案：
// 方案1、在工程根目录下执行 flutter run --release 或者
// 方案2、通过 flutter devices 拿到设备id，然后 flutter run -d 设备ID

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    MyHomePage(),
    title: 'Flutter TabBar Demo',
  ),
);

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Flutter TabBar Demo'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [HomeTab(), SearchTab(), ProfileTab()],
      ),
      bottomNavigationBar: Material(
        color: Colors.blue,
        child: TabBar(
          controller: _tabController,
          tabs: [
            // Tab本身默认就是上下结构：上图下文
            Tab(
              icon: Icon(Icons.home),
              text: legacyControlLabel(context, 'Home'),
            ),
            Tab(
              icon: Icon(Icons.search),
              text: legacyControlLabel(context, 'Search'),
            ),
            Tab(
              icon: Icon(Icons.person),
              text: legacyControlLabel(context, 'Profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: LegacyText('Home Tab Content'),
    );
  }
}

class SearchTab extends StatelessWidget {
  const SearchTab({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: LegacyText('Search Tab Content'),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: LegacyText('Profile Tab Content'),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const MyHomePage();
