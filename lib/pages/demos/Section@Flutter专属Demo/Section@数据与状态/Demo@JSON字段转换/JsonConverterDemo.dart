import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'dart:convert';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@JSON字段转换/example_model.dart';
import 'package:flutter/widgets.dart';

// 作用：把不同字段类型的 JSON 样例转换成模型字段，观察转换结果。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@JSON字段转换/JsonConverterDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'JSON字段转换',
);

const demoDescription = '把不同字段类型的 JSON 样例转换成模型字段，观察转换结果。';

void legacyOriginalMain() {
  final jsonData = {
    'cfg':
        '{'
        '"name":"single",'
        '"value":1'
        '}', // value 是 JSON 字符串
    'cfgList': jsonEncode([
      {
        'name': 'list1',
        'value': 10,
      },
      {
        'name': 'list2',
        'value': 20,
      },
    ]),
    'cfgMap': {
      'a': {
        'name': 'map-a',
        'value': 100,
      },
      'b': {
        'name': 'map-b',
        'value': 200,
      },
    },
  };

  legacyDebugPrint('=== 原始 JSON ===');
  legacyDebugPrint(const JsonEncoder.withIndent('  ').convert(jsonData));

  final model = ExampleModel.fromJson(jsonData);
  legacyDebugPrint('\n=== 解析结果 ===');
  legacyDebugPrint(model.toJson().toString());

  legacyDebugPrint('\n=== 再转回 JSON（验证一致性） ===');
  legacyDebugPrint(const JsonEncoder.withIndent('  ').convert(model.toJson()));
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'JsonConverterDemo',
);
