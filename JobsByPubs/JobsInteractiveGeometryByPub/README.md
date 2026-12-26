# JobsInteractiveGeometryByPub

## 🔥 <span id="前言">前言</span>

> 当前总行数：68（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**弧形滑杆与交互几何**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_interactive_geometry/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

将弧线上的指针位置换算为进度，复用同一套角度、开口和旋转参数。

**适用环境**　`jobs_interactive_geometry 0.1.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[vector_math](https://github.com/flutter/core-packages/tree/main/packages/vector_math)、[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_interactive_geometry:
    path: JobsByPubs/JobsInteractiveGeometryByPub
```

**调用示例**　由外层状态持有进度，收到变化后更新 value 并重建控件。

```dart
import 'package:jobs_interactive_geometry/jobs_interactive_geometry.dart';

JobsArcSlider slider(double progress, void Function(double) update) {
  return JobsArcSlider(
    value: progress,
    semanticLabel: '播放进度',
    geometry: const ArcGeometry(gap: 2.1, rotation: 1.57),
    onChanged: update,
  );
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_interactive_geometry"]
  P --> A["JobsArcSlider"]
  A --> B["ArcGeometry 换算"]
  P -.-> D["vector_math · material_ui"]
```

**关键流程图**

```mermaid
flowchart LR
  A["触控位置"] --> B["JobsArcSlider"] --> C["ArcGeometry 换算"] --> D["onChanged 回传进度"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_interactive_geometry.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsInteractiveGeometryByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。包内测试 通过 8 项，失败 0，跳过 0。圆弧反解、旋转缩放、螺旋投影命中与粒子模型。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。沿圆弧从 25% 拖至 75%，验证 onChanged 值和界面回显。 |
<!-- /component-guide -->

Jobs 自写的 Flutter 交互几何包，供演示页和业务控件复用。运行依赖仅为 Flutter 和 `vector_math`，无网络、私有包、图片或字体依赖。

## 一、<span id="api">几何接口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| API | 用途 |
| --- | --- |
| `ArcGeometry` / `JobsArcSlider` | 任意旋转和缺口的圆弧进度、指针反解、键盘与无障碍增减 |
| `HysteresisGate` / `JobsNeonSlider` | 独立迟滞状态机与可控闪光滑块，触发后必须低于复位阈值才重新就绪 |
| `SpiralGeometry` | 螺旋位置、四顶点透视、远近排序及逆绘制顺序命中 |
| `CanvasTransform` | 平移、旋转、缩放矩阵及屏幕坐标到局部坐标反解 |
| `ParticleSystem` | 经纬球、Fibonacci 均匀球面、立方体、圆环、心形、Lorenz / Aizawa 吸引子 |
| `SurfaceGeometry` | 可调分辨率的波动网格与扰动面片球，返回可自绘拓扑 |
| `JobsGeometryClock` | 暂停、系统减弱动画、后台和 `TickerMode` 统一管理；恢复时不累积后台时间 |
| `JobsGeometryLabLayout` / `JobsGeometryParameter` | 窄屏纵向滚动、宽屏左右布局及键盘可调参数 |

## 二、<span id="controls">交互示例与参数</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```dart
JobsArcSlider(
  value: progress,
  semanticLabel: label,
  geometry: const ArcGeometry(gap: 2.1, rotation: 1.57),
  onChanged: (value) {
    setState(() {
      progress = value;
    });
  },
)
```

粒子质量档分别为 200 / 700 / 1600 点。球面使用经纬采样，Fibonacci 使用黄金角采样；固定种子的随机分布可复现。Lorenz 参数为 σ=10、ρ=28、β=8/3，Aizawa 参数为 a=.95、b=.7、c=.6、d=3.5、e=.25、f=.1。吸引子采用有界 Euler 子步（单步不超过 .005 秒，每帧最多推进 .05 秒），遇到非有限值或发散至绝对值 1000 时重置该粒子并统计次数，适合交互可视化。

包不持有页面的主题和语言状态，文案通过调用方传入；示例页沿用宿主 `JobsDemoApp` 的三种主题和十种语言。动态画面提供暂停与单步，系统减弱动画时仍可手动查看变化。

## 三、<span id="tests">宿主验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在宿主根目录运行限定验证：

```sh
./.fvm/flutter_sdk/bin/flutter test --no-pub JobsByPubs/JobsInteractiveGeometryByPub/test/geometry_models_test.dart test/geometry_curated_test.dart
```

目录说明见 [lib/](./lib/README.md)、[test/](./test/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
