import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
// main.dart
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@调试输出与工具函数/JobsCommonUtil.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_support.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：连续修改响应式值，比较 GetX 监听、防抖和节流的触发时机。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@GetX/Demo@响应式监听防抖节流/GetX_RxListenerDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '响应式监听防抖节流',
);

const demoDescription = '连续修改响应式值，比较 GetX 监听、防抖和节流的触发时机。';

// ✅ 操作说明：
// 点击“➕ 增加计数”按钮：
// ever 每次触发；
// once 只触发第一次；
// interval 每隔 1 秒只触发一次；
// everAll 也会触发。

// 输入框中输入内容（如：abc）：
// 每次变动不会立即触发 debounce；
// 停止输入约 800ms 后才触发；
// everAll 也会触发。

void legacyOriginalMain() => legacyCaptureApp(
  JobsGetRunner(
    RxListenerDemo(),
    title: '🎯 GetX 监听器演示',
  ),
);

class RxListenerDemo extends StatelessWidget {
  RxListenerDemo({super.key});

  // 把依赖注册给 GetX，随后可按类型查找。lazyPut 会等实际使用时才创建实例。
  final Legacy39MyController controller = Get.put(Legacy39MyController());

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Padding(
      padding: EdgeInsets.all(demoScale.radius(16.0)),
      child: Column(
        children: [
          Obx(
            () => LegacyText(
              '🧮 当前计数：${controller.counter}',
              style: AppTextStyles.sized(
                fontSize: demoScale.font(24),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => controller.counter.value++,
            child: const LegacyText('➕ 增加计数'),
          ),
          SizedBox(
            height: demoScale.height(20),
          ),
          TextField(
            decoration: legacyInputDecoration(
              context,
              InputDecoration(
                labelText: '🔤 输入关键词',
              ),
            ),
            onChanged: (val) => controller.keyword.value = val,
          ),
        ],
      ),
    );
  }
}

class Legacy39MyController extends GetxController {
  // 声明两个响应式变量
  final RxInt counter = 0.obs;
  final RxString keyword = ''.obs;

  // 初始化监听器
  @override
  void onInit() {
    super.onInit();

    // 每次改变都触发
    ever(
      counter,
      (val) => JobsPrint("🔁 ever: counter = $val"),
    );

    // 只触发第一次
    once(
      counter,
      (val) => JobsPrint("🎯 once: counter = $val"),
    );

    // 防抖：停止改变后 800ms 再触发
    debounce(
      keyword,
      (val) => JobsPrint("⏳ debounce: keyword = $val"),
      time: Duration(
        milliseconds: 800,
      ),
    );

    // 节流：每隔 1s 触发一次
    interval(
      counter,
      (val) => JobsPrint("🚦 interval: counter = $val"),
      time: Duration(
        seconds: 1,
      ),
    );

    // 同时监听多个 Rx
    everAll(
      [counter, keyword],
      (valList) {
        JobsPrint(
          "📦 everAll: counter = ${counter.value}, keyword = ${keyword.value}",
        );
      },
    );
  }
}

typedef MyController = Legacy39MyController;

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('响应式监听防抖节流'),
    ),
    body: SafeArea(
      child: LegacyControllerScope<MyController>(
        create: MyController.new,
        builder: (_) => RxListenerDemo(),
      ),
    ),
  ),
);
