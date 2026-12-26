# <span id="前言">JobsFlutterUtilsByPub</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、接入](#usage)
- [二、能力与生命周期](#contents)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：52（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**布局与基础值工具**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_flutter_utils/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

为页面内容预留安全区，并复用视口、路由观察和基础值扩展。

**适用环境**　`jobs_flutter_utils 1.0.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)、[transparent_image](https://github.com/brianegan/transparent_image)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_flutter_utils:
    path: JobsByPubs/JobsFlutterUtilsByPub
```

**调用示例**　在有 MediaQuery 的控件树内使用，避免宿主重复添加相同的边距。

```dart
import 'package:flutter/widgets.dart';
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart';

const content = JobsSmartSafeArea(
  child: Text('屏幕安全区内的正文'),
);
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_flutter_utils"]
  P --> A["JobsSmartSafeArea"]
  A --> B["读取视口边距"]
  P -.-> D["material_ui · transparent_image"]
```

**关键流程图**

```mermaid
flowchart LR
  A["页面内容"] --> B["JobsSmartSafeArea"] --> C["读取视口边距"] --> D["安全区内布局"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_flutter_utils.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsFlutterUtilsByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 4 项，失败 0，跳过 0。数值截断、文件后缀判断、色值转换与嵌套安全区。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。读取模拟器窗口实际上下边距，布局边界与安全区误差小于 0.5 逻辑像素。 |
<!-- /component-guide -->

本地 Flutter 包，提供基础值扩展、视口与路由观察、安全区、Widget 组装和图片透明占位。

## 一、<span id="usage">接入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

将包放到消费工程的 `JobsByPubs` 下，按实际位置声明相对路径。

```yaml
dependencies:
  jobs_flutter_utils:
    path: ./JobsByPubs/JobsFlutterUtilsByPub
```

```dart
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart'
    show DateTimeFormatExt, JobsSmartSafeArea;
```

## 二、<span id="contents">能力与生命周期</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 基础值扩展处理日期格式、数值截断及字符串转换。Widget 扩展负责列表转行列和旋转、平移、缩放。
- `JobsSafeArea` 和 `JobsSmartSafeArea` 根据当前 `MediaQuery` 处理系统边缘留白，支持嵌套。`jobsImageFrameBuilder` 在图片首帧到来前提供透明占位。
- `JobsScreenListener(context)` 返回取消监听的函数，由调用方在页面释放时调用。`GlobalRouteObserver` 由宿主创建并挂载于 Navigator。
- 公开入口在 [lib](./lib/README.md)。实现依赖由 [pubspec.yaml](./pubspec.yaml) 声明。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
