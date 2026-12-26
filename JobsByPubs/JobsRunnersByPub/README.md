# <span id="前言">jobs_runners</span>

## 🔥 前言

> 当前总行数：70（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**独立页面启动器**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_runners/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

为单个控件补齐应用外壳，直接运行页面并检查布局。

**适用环境**　`jobs_runners 0.1.0` · `Dart >=3.3.0 <4.0.0 · Flutter >=3.19.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[flutter_screenutil](https://github.com/OpenFlutter/flutter_screenutil)、[get](https://github.com/jonataslaw/getx)、[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)、[cupertino_ui](https://github.com/flutter/packages/tree/main/packages/cupertino_ui)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_runners:
    path: JobsByPubs/JobsRunnersByPub
```

**调用示例**　在独立入口调用 runApp，已嵌入现有应用的页面无需再创建应用根节点。

```dart
import 'package:flutter/widgets.dart';
import 'package:jobs_runners/jobs_runners.dart';

void main() {
  runApp(const JobsMaterialRunner(Center(child: Text('预览'))));
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_runners"]
  P --> A["JobsMaterialRunner"]
  A --> B["装配 Material 外壳"]
  P -.-> D["flutter_screenutil · get 等"]
```

**关键流程图**

```mermaid
flowchart LR
  A["入口 Widget"] --> B["JobsMaterialRunner"] --> C["装配 Material 外壳"] --> D["展示独立页面"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_runners.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsRunnersByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 4 项，失败 0，跳过 0。Material、Cupertino、GetX 启动壳和 builder 回调。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。在 Material 壳内显示独立页面与宿主指定的标题。 |
<!-- /component-guide -->

本地使用的 [**Flutter**](https://flutter.dev/) Runner 小包，适合把任意页面快速包一层壳直接运行测试。

## 特性 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `JobsMaterialRunner`：Material 风格
- `JobsCupertinoRunner`：Cupertino 风格
- `JobsGetRunner`：GetX 风格
- 同时支持 `child` 和 `builder` 两种方式
- 统一内置 `ScreenUtilInit`
- 三种 Runner 均启用分屏缩放和 MediaQuery 变化刷新；页面 body 使用逐边 `SafeArea`，支持运行中窗口变化与不对称 inset。`builder` 的 context 位于该安全区内，不应把首次宽高缓存在 `initState`。
- 安全区只负责系统 UI，短窗口里的长内容仍由页面提供 `ListView` / `SingleChildScrollView`；不会为所有 Demo 强制添加滚动层，也不读取机型或固定屏幕尺寸。
- 保守适配不包含 iPhone Duo 原生保留区 / 铰链桥接；11 项窗口与安全区回归测试位于宿主的 `test/iphone_duo_layout_test.dart`，不代表 Duo 原生姿态已验收。

## 本地接入 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在你的主项目 `pubspec.yaml` 里这样写：

```yaml
dependencies:
  jobs_runners:
    path: ./jobs_runners
```

## 使用示例 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```dart
import 'package:flutter/material.dart';
import 'package:jobs_runners/jobs_runners.dart';

void main() {
  runApp(
    const JobsMaterialRunner(
      Center(child: Text('Hello JobsRunners')),
      title: 'Demo',
    ),
  );
}
```

### builder 模式 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```dart
runApp(
  JobsMaterialRunner.builder(
    title: 'Builder Demo',
    builder: (context) {
      return const Center(child: Text('builder'));
    },
  ),
);
```

目录说明见 [example/](./example/README.md)、[lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
