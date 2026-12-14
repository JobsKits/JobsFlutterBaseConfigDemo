import '../../../demo_hub/demo_collections.dart';

// 作用：提供「Riverpod」专题列表和独立启动入口，按登记顺序打开各个子示例。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@Riverpod/collection_demo.dart"

void main() => demoCollections['riverpod']!.runStandalone();
