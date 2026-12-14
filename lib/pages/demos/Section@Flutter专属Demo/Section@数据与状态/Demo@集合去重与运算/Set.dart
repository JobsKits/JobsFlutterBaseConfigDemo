import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart';

// 作用：对集合去重并计算交集、并集等结果，观察集合运算。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@集合去重与运算/Set.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '集合去重与运算',
);

const demoDescription = '对集合去重并计算交集、并集等结果，观察集合运算。';

// 公共测试器路径

void legacyOriginalMain() {
  final controller = Get.put(Legacy37RotaryController()); // 注册控制器
  legacyCaptureApp(
    JobsMaterialRunner.builder(
      title: 'CustomRxString Demo',
      builder: (ctx) {
        return Center(
          // Obx 追踪构建时读到的 Rx 值。修改这些值只会重建这个观察区域。
          child: Obx(
            () => LegacyText('Currency ID: ${controller.currencyId.value}'),
          ),
        );
      },
    ),
  );
}

class Legacy37RotaryController extends GetxController {
  final currencyId = CustomRxString('701'); // 自定义的 RxString
  void someMethod() {
    currencyId.value = '702'; // 触发 setter 打印堆栈
  }

  @override
  void onInit() {
    super.onInit();
    someMethod();
  }
}

class CustomRxString extends RxString {
  CustomRxString(super.initial);
  @override
  set value(dynamic val) {
    super.value = val;
    legacyDebugPrint('currencyId setter called');
    legacyDebugPrint(StackTrace.current.toString()); // 打印当前这行代码是如何被调用的路径（堆栈）
  }
}

typedef RotaryController = Legacy37RotaryController;

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'Set',
  onDispose: () {
    if (Get.isRegistered<RotaryController>()) Get.delete<RotaryController>();
  },
);
