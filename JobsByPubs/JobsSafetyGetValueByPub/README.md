# <span id="前言">jobs_safety_get_value</span>

## 🔥 前言

> 当前总行数：59（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**安全读取字典**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_safety_get_value/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

按泛型从 Map 取值，缺少键或类型不符时返回指定的默认值。

**适用环境**　`jobs_safety_get_value 0.0.1` · `Dart >=3.3.0 <4.0.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　清单未列出额外的包依赖。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_safety_get_value:
    path: JobsByPubs/JobsSafetyGetValueByPub
```

**调用示例**　不会把数字字符串自动转换为整数。省略默认值时需处理 null。

```dart
import 'package:jobs_safety_get_value/jobs_safety_get_value.dart';

void main() {
  final data = <String, dynamic>{'count': '8'};
  final count = safeGet<int>(data, 'count', 0);
  assert(count == 0);
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_safety_get_value"]
  P --> A["safeGet"]
  A --> B["检查值的类型"]
```

**关键流程图**

```mermaid
flowchart LR
  A["字典与键"] --> B["safeGet"] --> C["检查值的类型"] --> D["返回值或默认值"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 100/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | lib/jobs_safety_get_value.dart 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsSafetyGetValueByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 4 项，失败 0，跳过 0。零值、类型不符、空值与缺键、嵌套泛型校验。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。点击后读取整数、类型不符和缺失字段，分别显示原值与两处默认值。 |
<!-- /component-guide -->

安全获取 `Map` 中的值，支持泛型类型判断和默认值回退。

## 安装 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```yaml
dependencies:
  jobs_safety_get_value:
    path: ../JobsSafetyGetValueByPub
```

## 使用 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```dart
import 'package:jobs_safety_get_value/jobs_safety_get_value.dart';

void main() {
  final user = <String, dynamic>{
    'name': 'Jobs',
    'age': 30,
    'isVip': true,
  };

  final String? name = safeGet<String>(user, 'name');
  final String gender = safeGet<String>(user, 'gender', '男')!;
  final bool? isVip = safeGet<bool>(user, 'isVip');
  final int? wrongType = safeGet<int>(user, 'name', -1);

  print(name);      // Jobs
  print(gender);    // 男
  print(isVip);     // true
  print(wrongType); // -1
}
```

目录说明见 [example/](./example/README.md)、[lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
