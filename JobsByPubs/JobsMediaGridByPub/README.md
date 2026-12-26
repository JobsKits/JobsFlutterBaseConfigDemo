# JobsMediaGridByPub

## 🔥 <span id="前言">前言</span>

> 当前总行数：41（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**媒体九宫格**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_media_grid/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

在三列网格里展示照片、动图和视频，编辑时可拖动排序或删除。

**适用环境**　`jobs_media_grid 1.0.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[image_picker](https://github.com/flutter/packages/tree/main/packages/image_picker/image_picker)、[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)、[jobs_media_source_sheet](../JobsMediaSourceSheetByPub/官网/index.html)、[video_player](https://github.com/flutter/packages/tree/main/packages/video_player/video_player)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_media_grid:
    path: JobsByPubs/JobsMediaGridByPub
```

**调用示例**　最多九项。示例为只读模式，编辑需同时传 editing 和 onChanged，由宿主保存变更。

```dart
import 'package:jobs_media_grid/jobs_media_grid.dart';

JobsMediaGrid gallery(List<JobsGridMedia> items) {
  return JobsMediaGrid(items: items);
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_media_grid"]
  P --> A["JobsMediaGrid"]
  A --> B["排列与预览"]
  P -.-> D["image_picker · material_ui 等"]
```

**关键流程图**

```mermaid
flowchart LR
  A["媒体列表"] --> B["JobsMediaGrid"] --> C["排列与预览"] --> D["编辑结果回传"]
```

**数据库与版本**　通过选择器获取本地媒体，原生视频入口读取文件路径，长期保存原件由宿主负责，不独立建业务库。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_media_grid.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsMediaGridByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 3 项，失败 0，跳过 0。九宫格容量、长按换位和删除、只读预览与关闭。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。预览并关闭本地图片，切换到编辑模式后长按拖动两个节点，宿主收到换位结果。 |
<!-- /component-guide -->

三列媒体九宫格，容纳最多九项，支持 JPEG／PNG、GIF 和视频。界面接入 `JobsMediaGrid(items: media)` 即可只读查看。传入 `editing: true` 及 `onChanged` 绑定编辑结果。

## 一、<span id="usage">媒体编辑与宿主示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

编辑时末尾加号调用公共相册／照相面板。按住资源格可换位或拖入底部删除区，后续资源带动画补位。两种模式在长按资源格时都发出触感反馈。只读预览横滑分页、双指缩放图片，视频默认静音，上下拖动退出。宿主保存清单及用户选择资源的持久化策略。

示例由宿主提供预置图片、GIF 和开屏视频。移动端若开放拍照或视频录制，须使用宿主已有相机／麦克风权限用途声明。

目录说明见 [lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
