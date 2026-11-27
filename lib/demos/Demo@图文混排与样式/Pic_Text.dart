// 独立运行：flutter run -t "lib/demos/Demo@图文混排与样式/Pic_Text.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

const demoDescription =
    '查看文字与内嵌元素混排时的段落样式和布局。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: '图文混排与样式');

// 公共测试器路径

/// 图片没有加载出来，有点问题
void legacyOriginalMain() =>
    legacyCaptureApp(const JobsMaterialRunner(HomeScreen(), title: 'XXX'));

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// 显示小数点后2位
  String formatNumber(double number) {
    /// toStringAsFixed:把一个数字（double）转换为 保留 n 位小数 的字符串。
    /// truncateToDouble:返回一个去掉小数部分后的 double 类型值，即 向零截断（不是四舍五入）。
    return number.toStringAsFixed(number.truncateToDouble() == number ? 1 : 2);
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('TextStyle 和 Image.asset 示例'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LegacyText(
              '加粗且红色的文字',
              style: TextStyle(
                fontSize: demoScale.font(24.0),
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            SizedBox(height: demoScale.height(20)),
            Container(
              width: demoScale.width(120.0),
              height: demoScale.height(120.0),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.blue,
                  width: demoScale.width(3.0),
                ),
                borderRadius: BorderRadius.circular(demoScale.radius(15.0)),

                /// 支持多个阴影重叠叠加
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.5),
                    spreadRadius: demoScale.radius(5),
                    blurRadius: demoScale.radius(7),
                    offset: Offset(0, demoScale.height(3)),
                  ),
                ],
              ),
              child: Image.asset(
                'lib/demos/Demo@图文混排与样式/assets/share_icon.png',
                color: Colors.red, // 设置你想要的颜色
                colorBlendMode: BlendMode.srcIn, // 设置混合模式
                fit: BoxFit.contain,
                // 当图片加载失败时，打印错误信息
                errorBuilder:
                    (
                      BuildContext context,
                      Object exception,
                      StackTrace? stackTrace,
                    ) {
                      final demoScale = JobsDemoScale.of(context);
                      legacyDebugPrint('图片加载失败: $exception');
                      return Icon(
                        Icons.error,
                        color: Colors.red,
                        size: demoScale.radius(60.0),
                      );
                    },
              ),
            ),
            SizedBox(height: demoScale.height(20)),
            LegacyText(
              '默认样式的图片',
              style: TextStyle(fontSize: demoScale.font(20.0)),
            ),
            Container(
              width: demoScale.width(120.0),
              height: demoScale.height(120.0),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.black,
                  width: demoScale.width(3.0),
                ),
                borderRadius: BorderRadius.circular(demoScale.radius(15.0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.5),
                    spreadRadius: demoScale.radius(5),
                    blurRadius: demoScale.radius(7),
                    offset: Offset(0, demoScale.height(3)),
                  ),
                ],
              ),
              child: Image.asset(
                'lib/demos/Demo@图文混排与样式/assets/share_icon.png',
                fit: BoxFit.contain,
                // 当图片加载失败时，打印错误信息
                errorBuilder:
                    (
                      BuildContext context,
                      Object exception,
                      StackTrace? stackTrace,
                    ) {
                      final demoScale = JobsDemoScale.of(context);
                      legacyDebugPrint('图片加载失败: $exception');
                      return Icon(
                        Icons.error,
                        color: Colors.red,
                        size: demoScale.radius(60.0),
                      );
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) =>
    LegacyLaunchPage(description: demoDescription, action: legacyOriginalMain, title: 'Pic_Text');
