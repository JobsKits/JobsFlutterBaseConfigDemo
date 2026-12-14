import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_flutter_base_config/commons/demo.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@调试输出与工具函数/JobsCommonUtil.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@控制台打印教学/TimeAgo.dart';

// 作用：触发不同级别的调试输出，观察日志内容及调用位置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@控制台打印教学/Print.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '控制台打印教学',
);

const demoDescription = '触发不同级别的调试输出，观察日志内容及调用位置。';

void legacyOriginalMain() {
  WidgetsFlutterBinding.ensureInitialized(); // 确保 Flutter 绑定初始化
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: MaterialApp(
        home: Scaffold(
          appBar: JobsDemoAppBar(
            description: demoDescription,
            title: const LegacyText('Data Loading Example'),
          ),
          // FutureBuilder 按异步快照重建界面。future 提供任务，builder 根据等待、失败和完成状态绘制。
          body: FutureBuilder(
            future: _loadData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return const Center(
                  child: LegacyText('Data loaded'),
                );
              } else {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}

Future<void> _loadData() async {
  try {
    JobsPrint("AAA");
    String jsonString = await AppJson.teachingData.load();
    JobsPrint(jsonString);

    TimeAgo timeAgo = TimeAgo(123456789098765);
    JobsPrint(timeAgo);
    JobsPrint(timeAgo.yearsAgo);
    JobsPrint(timeAgo.monthsAgo);
    JobsPrint(timeAgo.daysAgo);
    JobsPrint(timeAgo.hoursAgo);
    JobsPrint(timeAgo.minutesAgo);
    JobsPrint(timeAgo.secondsAgo);

    var fruits = ['Apple', 'Banana', 'Orange'];
    JobsPrint(fruits);
  } catch (e) {
    JobsPrint('Error loading local JSON: $e');
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'Print',
);
