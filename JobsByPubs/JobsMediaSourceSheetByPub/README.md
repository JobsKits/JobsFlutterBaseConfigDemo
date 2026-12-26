# JobsMediaSourceSheet

## 🔥 <span id="前言">前言</span>

> 当前总行数：40（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**相册与拍摄选择**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_media_source_sheet/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

从底部面板选择相册或照相，宿主根据用户选择决定如何读取媒体。

**适用环境**　`jobs_media_source_sheet 1.0.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_media_source_sheet:
    path: JobsByPubs/JobsMediaSourceSheetByPub
```

**调用示例**　需要可用的 Navigator。取消返回 null，权限申请和读取文件由宿主处理。

```dart
import 'package:flutter/widgets.dart';
import 'package:jobs_media_source_sheet/jobs_media_source_sheet.dart';

Future<JobsMediaSource?> choose(BuildContext context) async {
  return showJobsMediaSourceSheet(context, cameraLabel: '拍摄');
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_media_source_sheet"]
  P --> A["showJobsMediaSourceSheet"]
  A --> B["选择或取消"]
  P -.-> D["material_ui"]
```

**关键流程图**

```mermaid
flowchart LR
  A["打开底部面板"] --> B["showJobsMediaSourceSheet"] --> C["选择或取消"] --> D["媒体来源或空值"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_media_source_sheet.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | 宿主经 jobs_profile_interactions、jobs_media_grid 接入 jobs_media_source_sheet，pubspec.lock 已锁定本地路径与版本。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 4 项，失败 0，跳过 0。相册、拍摄、取消与系统返回，仅验证来源选择。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。依次点选相册、照相和取消，宿主收到两个来源枚举和空值。拍摄及权限由调用方处理，未测真机。 |
<!-- /component-guide -->

`showJobsMediaSourceSheet` 从底部显示同组的相册和照相动作，以及独立的取消按钮。动作带图标，取消使用红底白字。选择返回 `JobsMediaSource`，取消、手势关闭或点遮罩返回 `null`。宿主提供本地化标签并负责权限、拍摄和媒体读取。

[头像轮播使用示例](../../lib/pages/demos/Section@轮播图/Demo@头像历史/头像历史.dart)

目录说明见 [lib/](./lib/README.md)。
