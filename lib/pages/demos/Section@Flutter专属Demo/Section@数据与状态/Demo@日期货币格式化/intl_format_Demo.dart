import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：比较同一日期、数字和货币在不同地区的格式。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@日期货币格式化/intl_format_Demo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '日期货币格式化',
);

const demoDescription = '比较同一日期、数字和货币在不同地区的格式。';

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    MyHomePage(),
    title: 'Intl Demo',
  ),
);

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    // 当前日期时间
    DateTime now = DateTime.now();
    // 格式化日期
    String formattedDate = DateFormat.yMMMMd().format(now);
    // 格式化货币
    double price = 1234.56;
    String formattedPrice = NumberFormat.currency(
      locale: 'en_US',
      symbol: '\$',
    ).format(price);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Intl Demo'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            LegacyText(
              'Formatted Date:',
              style: AppTextStyles.sized(
                fontSize: demoScale.font(20),
              ),
            ),
            LegacyText(
              formattedDate,
              style: AppTextStyles.sized(
                fontSize: demoScale.font(18),
              ),
            ),
            SizedBox(
              height: demoScale.height(20),
            ),
            LegacyText(
              'Formatted Price:',
              style: AppTextStyles.sized(
                fontSize: demoScale.font(20),
              ),
            ),
            LegacyText(
              formattedPrice,
              style: AppTextStyles.sized(
                fontSize: demoScale.font(18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'intl_format_Demo',
);
