# JobsAdvancedList

## 🔥 <span id="前言">前言</span>

> 当前总行数：52（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**多选与滑动列表**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_advanced_list/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

用稳定的条目 ID 维护选中和置顶状态，让自定义单元格也能参与多选与滑动操作。

**适用环境**　`jobs_advanced_list 1.0.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_advanced_list:
    path: JobsByPubs/JobsAdvancedListByPub
```

**调用示例**　在页面状态中持有模型，编辑后由宿主决定如何保存。条目 ID 需要唯一。

```dart
import 'package:jobs_advanced_list/jobs_advanced_list.dart';

final model = JobsAdvancedListModel<String>()
  .byEntries(const [JobsListEntry(id: 'inbox', value: '收件箱')]);

final inbox = JobsAdvancedList<String>(model: model)
  .byConfig(JobsAdvancedListConfig<String>().byCheckboxes(true));
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_advanced_list"]
  P --> A["JobsListEntry"]
  A --> B["模型接收列表"]
  P -.-> D["material_ui"]
```

**关键流程图**

```mermaid
flowchart LR
  A["稳定 ID 与值"] --> B["JobsListEntry"] --> C["模型接收列表"] --> D["交给列表视图"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_advanced_list.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsAdvancedListByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 3 项，失败 0，跳过 0。多选删除确认、左滑与置顶、网格单元及消息弹窗。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。模型由收件箱替换为草稿箱，列表刷新，点击新行后回传对应值。 |
<!-- /component-guide -->

`JobsAdvancedListModel<T>` 接收宿主的稳定 ID、原始数据和置顶状态。`JobsAdvancedListConfig<T>` 链式配置多选、网格、左滑菜单与长按。视图可用 `byConfig` 和 `byCellBuilder` 接入配置与自定义单元格。

## 一、<span id="usage">列表配置与示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

默认使用列表，多选编辑、左滑删除和长按删除／置顶均可用。`byCheckboxes(false)` 关闭编辑多选，`byLongPress(false)` 关闭长按。自定义左滑菜单可复用默认删除项，按钮过多时横向滚动。删除确认后模型更新，宿主可监听并写回自己的数据源。

```dart
final model = JobsAdvancedListModel<String>()
  .byEntries(const [JobsListEntry(id: 'one', value: '示例')]);
final config = JobsAdvancedListConfig<String>()
  .byCheckboxes(true)
  .byLongPress(false);
final list = JobsAdvancedList<String>(model: model)
  .byConfig(config)
  .byCellBuilder((context, item) {
    return ListTile(title: Text(item.value));
  });
```

[消息 Demo](../../lib/pages/demos/Section@一些常见功能模块页面/Demo@聊天与站内信/聊天与站内信.dart)

目录说明见 [lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
