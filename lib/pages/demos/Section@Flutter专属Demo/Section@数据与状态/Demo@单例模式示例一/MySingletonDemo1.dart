import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';

// 作用：多次获取单例并观察对象是否复用。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@单例模式示例一/MySingletonDemo1.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '单例模式示例一',
);

const demoDescription = '多次获取单例并观察对象是否复用。';

// 在 Dart 中，没有内置的方法可以显式销毁一个类的实例，包括单例。
// 这是因为 Dart 像许多现代编程语言一样，依赖垃圾回收来自动管理内存。
// 一旦没有对一个对象的引用，垃圾回收器最终会回收该内存。
class MySingleton {
  // 私有构造函数。只是提醒私有，外部还是可以被调用的。
  MySingleton._();
  // 单例对象
  // 不仅能保证 _instance 是唯一的，还能确保在其声明时就被初始化
  // 单例对象要被重置为null，要求_instance不能被final修饰，因为不能直接赋值null
  static final MySingleton _instance = MySingleton._();
  // 获取单例对象的方法
  static MySingleton get instance => _instance;
  // 销毁单例对象的方法
  // static void destroyInstance() {
  //   _instance = null;
  //   legacyDebugPrint("该单例对象已经被销毁");
  // }

  // 其他方法
  void doSomething() {
    legacyLog("Singleton is doing something.");
  }
}

// 使用示例
void legacyOriginalMain() {
  // 获取单例对象
  MySingleton singleton = MySingleton.instance;
  // 使用单例对象的方法
  singleton.doSomething();
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'MySingletonDemo1',
);
