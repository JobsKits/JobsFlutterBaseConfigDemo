# JobsAdaptiveUIByPub

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、接入和用法](#usage)
- [二、实现与边界](#coverage)
- [三、预览与验证](#preview)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：76（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**自适应界面**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_adaptive_ui/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

给现有应用或控件加上 .ui，让同一处声明随平台选择界面风格。

**适用环境**　`jobs_adaptive_ui 0.1.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[flutter_localizations](https://github.com/flutter/flutter/tree/stable/packages/flutter_localizations)、[get](https://github.com/jonataslaw/getx)、[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)、[cupertino_ui](https://github.com/flutter/packages/tree/main/packages/cupertino_ui)、[cupertino_icons](https://github.com/flutter/packages/tree/main/third_party/packages/cupertino_icons)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_adaptive_ui:
    path: JobsByPubs/JobsAdaptiveUIByPub
```

**调用示例**　将入口交给 runApp。只对包中已定义扩展的类型使用 .ui，示例还需 get 依赖。

```dart
import 'package:flutter/widgets.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';

import 'package:get/get.dart';

void main() {
  runApp(GetMaterialApp(home: const Text('首页')).ui);
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_adaptive_ui"]
  P --> A["GetMaterialApp.ui"]
  A --> B["匹配平台风格"]
  P -.-> D["flutter_localizations · get 等"]
```

**关键流程图**

```mermaid
flowchart LR
  A["应用入口"] --> B["GetMaterialApp.ui"] --> C["匹配平台风格"] --> D["渲染应用外壳"]
```

**数据库与版本**　组件清单检查工具读取本地例外配置，界面运行时不依赖该文件，不独立建业务库。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_adaptive_ui.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsAdaptiveUIByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。包内测试 通过 139 项，失败 0，跳过 0。Material、Cupertino 双向适配及平台变体，使用模拟平台。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。在 iOS 选择 Cupertino 外壳，首页可见且只有一个导航器。 |
<!-- /component-guide -->

`jobs_adaptive_ui` 为 [**GetX**](https://pub.dev/packages/get) 与 [**Flutter**](https://flutter.dev/) SDK 的 App 壳，以及 Material、Cupertino 组件提供无参数的 `.ui` 扩展。

## 一、<span id="usage">接入和用法</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在原生 [**iOS**](https://developer.apple.com/ios/) 和 [**Android**](https://developer.android.com/) 上分别选择设备风格。鸿蒙按 Android 处理。Web 和桌面在没有指定预览风格时沿用源码组件。

用 `withJobsUiPlatform` 局部预览控件。下例只在回调内按 `platform` 指定的风格适配 `control`。

```dart
final preview = withJobsUiPlatform(platform, () {
  return control.ui;
});
```

由框架稍后执行的独立 `build` 和点击回调需要各自传入风格，应用根与原生能力仍读取设备平台。[带弹窗和日期选择的完整示例](../../lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@双向UI自适应/双向UI自适应.dart)

在消费工程的 `pubspec.yaml` 中添加到本包的相对路径依赖，并导入 `package:jobs_adaptive_ui/jobs_adaptive_ui.dart`。GetX App 壳来自 `package:get/get.dart`。SDK App 壳可从 `package:flutter/material.dart` 或 `package:flutter/cupertino.dart` 导入。控件级适配使用 `package:material_ui/material_ui.dart` 与 `package:cupertino_ui/cupertino_ui.dart`。

Flutter 3.50 起，SDK 中原有的同名控件与官方独立包中的控件是不同的 Dart 类型。已有页面可迁移控件的 import 后继续使用原来的构造语法。SDK 的 App 壳与页面路由仍提供显式适配。 [Flutter 官方迁移指南](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)

```dart
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';

void main() {
  runApp(GetMaterialApp(home: const SettingsPage()).ui);
}
```

```dart
// 同一份状态与回调，选择任一种源码写法。
Switch(value: enabled, onChanged: setEnabled).ui;
CupertinoSwitch(value: enabled, onChanged: setEnabled).ui;
```

App 的 `.ui` 交给目标 App 壳处理导航和主题。GetX 继续管理路由、依赖注入及生命周期，SDK App 沿用 SDK 导航。iOS 模拟器和 Android 模拟器遵循各自平台，与真机使用相同的 Flutter 平台判断。页面及控件可以各自加 `.ui`。页面骨架会处理明确支持的导航栏、抽屉等插槽，业务子树由自己的构建代码决定。同端的适配入口通常返回原控件，目标风格与源码风格不同时按可用字段转换。

`showJobsDialog`、`showJobsActionSheet` 和 `showJobsDatePicker` 在展示前决定路由风格。对话框建造器可返回 `AlertDialog(...).ui` 或 `CupertinoAlertDialog(...).ui`。跨端的封装表单字段使用 `JobsAdaptiveTextFormField(...).ui`，把控制器、密码遮罩、验证与保存参数交给同一个表单字段。

## 二、<span id="coverage">实现与边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以锁定的 `material_ui 1.11.1` 和 `cupertino_ui 1.1.7` 核对了 249 个公开导出且有公开构造器的具体 Widget 类。Material 137/190 类、Cupertino 57/59 类可直接或通过父类调用 `.ui`，合计 194 类。其余 55 类是主题、组件配置作用域、菜单键盘绑定和兼容桥接，完整名称和复核命令见[控件审计](./tool/README.md)。本统计按类型计数，下面列出构造变体的行为边界。

| 范围 | 适配与保留的行为 | 变体边界 |
| --- | --- | --- |
| 应用、页面与路由 | GetX 和两套 App 壳、页面骨架、普通与 Sliver 导航、抽屉、标签、路由和弹出层。保留路由结果、观察器、文本本地化和可以对应的主题字段。 | iOS 页面使用 Cupertino 页面壳承载可访问的 Material Scaffold 布局状态。调用方的自定义路由与业务子组件由各自的构建入口决定。 [App 壳](./lib/src/app_ui.dart) · [页面与导航](./lib/src/navigation_ui.dart) |
| 按钮、选择与反馈 | 常用按钮、浮动按钮、开关、滑块、步进、分段、单选、复选、进度和步骤条。保留值、禁用状态及回调。iOS 复用 `ScaffoldMessenger` 协议展示适配样式的 `SnackBar`、`MaterialBanner`。 | `.extended` FAB 在原控件上应用 iOS 主题，保留私有 label 和 Hero 动画。部分进度指示、组件内主题和复杂手势使用源控件或源内核。 [按钮](./lib/src/control_buttons.dart) · [提示](./lib/src/modal_feedback_ui.dart) |
| 输入、表单与菜单 | 文本输入、自动补全、搜索、下拉框、菜单锚点和文本选择工具栏。保留键盘操作、焦点、控制器、验证、菜单选中项和回调。 | iOS 搜索如需程序化开关并使用 Cupertino 展开页，使用 `JobsAdaptiveSearchController`。原生 `SearchController` 继续走原路由，避免丢失私有的控制器绑定。需要替换内部输入控件时使用 `JobsAdaptiveTextFormField` 或 `JobsAdaptiveDropdownFormField`。 [搜索](./lib/src/input_surface_ui.dart) · [下拉](./lib/src/dropdown_input_ui.dart) · [表单](./lib/src/form_ui.dart) |
| 弹窗、日期与计时 | 两端提醒框、操作面板、自定义模态路由、公历日期、时间、日期加时间及月年选择。确认返回结果，取消返回 `null`。 | 自定义选择遮罩、复杂日历与带输入验证的日期时间对话框保留源行为。 [日期](./lib/src/picker_ui.dart) · [时间与月年](./lib/src/cupertino_date_modes.dart) |
| 列表、表格与滚动 | 列表项、卡片、标签、底部页签、轮播、拖拽重排、下拉刷新、展开面板和分页表格。分页表格沿用 `DataTableSource`、排序、选中与 `GlobalKey<PaginatedDataTableState>.pageTo()`。 | 轮播与重排沿用源控件的滚动、手势和控制器，适配外观。Android 上的刷新 Sliver 需要可超滚的父容器。 [表格](./lib/src/table_ui.dart) · [滚动](./lib/src/scroll_interaction_ui.dart) |

## 三、<span id="preview">预览与验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 主工程从「功能实验室 → Flutter 专属 Demo → 基础与布局 → 双向 UI 自适应」进入。切换 Material 或 Cupertino 的源码组件会复用当前开关、音量、草稿和日期。
- 在主工程根目录运行以下命令打开同一个独立页面。默认用 `GetMaterialApp` 写法。将 `JOBS_ADAPTIVE_APP` 分别设为 `get-cupertino`、`material` 或 `cupertino`，即可用相同页面验证其它 App 壳。

  ```shell
  flutter run -t 'lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@双向UI自适应/双向UI自适应.dart' \
    --dart-define=JOBS_ADAPTIVE_APP=get-cupertino
  ```

- 在包目录运行 `flutter test`，覆盖 App 壳、控件路由、状态与回调。运行 `dart run tool/widget_inventory.dart --verify`，检查当前导出与已审计清单是否一致。 [测试](./test/) · [工程资产盘点](../../.项目相关报告/Flutter-App骨架资产盘点.md#adaptive-ui-20261209)

目录说明见 [lib/](./lib/README.md)、[test/](./test/README.md)、[tool/](./tool/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
