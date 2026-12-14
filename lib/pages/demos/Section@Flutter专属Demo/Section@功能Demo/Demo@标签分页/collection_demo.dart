import '../../../../demo_hub/demo_collections.dart';

// 作用：提供「标签分页」专题列表和独立启动入口，按登记顺序打开各个子示例。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/collection_demo.dart"

void main() => demoCollections['tab-pagination']!.runStandalone();
