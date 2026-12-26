# <span id="前言">Jobs Demo Foundation</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

---

## 🔥 前言

> 当前总行数：108（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**演示应用基座**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_demo_foundation/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

把单个演示页放进统一的应用外壳，复用主题、导航和输入工具。

**适用环境**　`jobs_demo_foundation 0.1.0` · `Dart >=3.10.0 <4.0.0 · Flutter >=3.38.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[flutter_localizations](https://github.com/flutter/flutter/tree/stable/packages/flutter_localizations)、[shared_preferences](https://github.com/flutter/packages/tree/main/packages/shared_preferences/shared_preferences)、[http](https://github.com/dart-lang/http/tree/master/pkgs/http)、[audioplayers](https://github.com/bluefireteam/audioplayers/tree/main/packages/audioplayers)、[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)、[cupertino_ui](https://github.com/flutter/packages/tree/main/packages/cupertino_ui)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_demo_foundation:
    path: JobsByPubs/JobsDemoFoundationByPub
```

**调用示例**　home 接收页面 Widget。宿主演示目录和业务路由仍由调用方管理。

```dart
import 'package:flutter/widgets.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

void main() {
  runApp(const JobsDemoApp(home: Center(child: Text('示例页'))));
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_demo_foundation"]
  P --> A["JobsDemoApp"]
  A --> B["装配应用主题"]
  P -.-> D["flutter_localizations · shared_preferences 等"]
```

**关键流程图**

```mermaid
flowchart LR
  A["独立演示页"] --> B["JobsDemoApp"] --> C["装配应用主题"] --> D["显示首页"]
```

**数据库与版本**　通过 shared_preferences 保存主题、语言、刷新时间和图标缓存，平台外观选择仅在本次会话共享，不独立建业务库。

**工程评分 · 接入就绪度 100/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | lib/jobs_demo_foundation.dart 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsDemoFoundationByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。包内测试 通过 28 项，失败 0，跳过 0。刷新交互、应用导航栏和侧边菜单。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。宿主载入首页，并从明亮切换到暗色主题，首页读到的亮度同步变化。 |
<!-- /component-guide -->

[**Flutter**](https://flutter.dev/) 演示基础包。公共能力位于本目录，具体功能页面位于宿主 `lib/pages/demos/` 下的 `Demo@名字/` 目录。页面可以从首页进入，也可以作为独立目标启动。

## 一、组件入口 <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| API | 能力 |
| --- | --- |
| `JobsDemoApp(home:)` | 独立预览壳，包含十语设置和白天／黑夜／跟随系统 |
| `JobsDemoAppBar(title:, actions:)` | 按当前风格呈现导航栏，右侧提供手机、问号、明暗按钮，业务动作另收进菜单 |
| `JobsDemoActions`、`JobsDemoActionHost` | Cupertino导航动作复用；已有外层导航的捕获入口集中代理内层动作，避免重复按钮 |
| `JobsDemoSettings`、`JobsDemoScope` | 主题与语言偏好写入 SharedPreferences，平台风格仅在当前会话共享 |
| `tr(context, key)` | 十语业务词库；中文键不存在时保留原文 |
| `JobsSideMenu`、`JobsSideMenuController` | 左边缘滑动、半开／全开、可配置宽度、遮罩／返回／向左拖动关闭 |
| `JobsEmptyState` | 图标、标题、说明及重新加载入口 |
| `JobsAdaptiveRefresh(onRefresh:, onLoadMore:, axis:, historyKey:, child:)` | 全局刷新样式、横纵双端、独立成功时间、运行留区与回弹；保留列表状态 |
| `JobsEdgeRefreshController`、`JobsEdgeRefreshView`、`JobsRefreshIndicator` | 四边状态／自定义教学动效、互斥、失败／无更多及两种角色历史 |
| `JobsRefreshScrollPhysics(maxOverscroll:, parent:)` | 基于 `BouncingScrollPhysics` 的跟手阻尼及弹簧回弹，默认将首尾越界限制在120逻辑像素 |
| `JobsSnowflake`、`JobsDebouncer`、`JobsThrottle` | 本地教学算法；具体签名以公开源码为准 |

## 二、宿主接入 <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

在宿主 `pubspec.yaml` 声明相对于该配置文件的依赖：

```yaml
dependencies:
  jobs_demo_foundation:
    path: ./JobsByPubs/JobsDemoFoundationByPub
```

独立 Demo 文件保留顶层入口，将实际页面 Widget 同时暴露给首页。不要在已经运行的应用中调用另一个文件的 `main()` 或 `runApp()`。

```dart
import 'package:flutter/material.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

void main() {
  runApp(const JobsDemoApp(home: MyDemo()));
}

class MyDemo extends StatelessWidget {
  const MyDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(title: Text(tr(context, '功能实验室'))),
      body: const Center(child: Text('Jobs')),
    );
  }
}
```

共享根应用可传入 `settings`，或者使用 `JobsDemoScope`、`jobsDemoTheme`、`jobsDemoLocales` 和 `jobsDemoLocalizationDelegates` 自行组装。

使用 `JobsDemoAppBar` 时，点手机图标打开 `showJobsDemoPlatformSheet`。两种风格同组，取消单独成组。自定义导航可直接放入 `JobsDemoPlatformAction`，在 `JobsDemoScope` 下用 `JobsDemoPlatformTheme` 包住正文。问号打开说明，明暗按钮直接切换主题。原有 `IconButton`、文字按钮和泛型 `PopupMenuButton` 共用业务菜单，保留回调、禁用状态与选项。跟随系统仍在原设置中选择，快捷切换写回同一主题偏好。Cupertino导航可将`JobsDemoActions()`放入`trailing`；已有捕获外壳的入口通过`JobsDemoActionHost`和外层`actionHost: true`代理内层动作，不另添导航条。具体Demo和源码独立入口使用同一API。

普通列表通过 `JobsAdaptiveRefresh` 接入 `onRefresh`，可选 `onLoadMore` 和 `axis: Axis.horizontal`；它读取全局 `refreshStyle`，无scope时默认Flutter样式。纵向默认样式保留Material提示，横向使用Jobs四边协议。首端默认刷新、末端默认加载；`reverseRoles`交换角色，实际左右／上下位置与文案由列表的AxisDirection处理，支持reverse和RTL。未配置加载回调的首页不伪造加载更多。

Jobs效果达到64逻辑像素后松手触发，未达阈值或反向收手取消；刷新区随内容露出，运行时保留区域，结束状态展示350ms后用250ms曲线收回，双球只在运行且未减少动态效果时转动。拖动／惯性仍受120逻辑像素边界约束，短列表也可拉动，同一控制器刷新与加载互斥。`hasMore: false`阻止加载并展示无更多；业务恢复更多数据后可重新启用。抛错显示失败并允许重试，不丢原内容或时间。

传入稳定且列表独有的`historyKey`后，`jobs_refresh.<key>.refresh`和`.load`分别保存最近成功完成的时间；无键只保留控制器内存，不能用类名拼接导致不同列表串记录。首次明确无记录，今天／跨日时间按当前语言显示，失败不推进。正常完成的本地演示回退也属已完成操作，不表示服务同步成功。可传入外部`controller`，适配器借用而不销毁；调用方负责释放。示例：

```dart
JobsAdaptiveRefresh(
  historyKey: 'product-gallery',
  axis: Axis.horizontal,
  onRefresh: reload,
  onLoadMore: loadNextPage,
  hasMore: hasMore,
  child: ListView.builder(
    scrollDirection: Axis.horizontal,
    physics: const JobsRefreshScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
    itemCount: items.length,
    itemBuilder: buildItem,
  ),
)
```

Jobs反馈在有效用户触发和完成／失败时各派发一次，自动首屏及自动预取保持安静；声音和触觉分别由`refreshSound`／`refreshHaptics`控制，默认开启并保存为`jobs_demo_refresh_sound`／`jobs_demo_refresh_haptics`。进入后台、覆盖路由或销毁后不补放；关闭声音立即停止当前提示。音频为[本包原创短WAV](./assets/audio/README.md)，以本地资源播放，iOS遵循静音与音量，不中断其它音乐。无硬件能力仍保留视觉状态，真实听感／触感与通道调用分开验收。

滚动物理从本包聚合入口公开导出。列表显式设置 `physics` 时，可使用 `const JobsRefreshScrollPhysics(parent: AlwaysScrollableScrollPhysics())`；`maxOverscroll` 默认120且必须大于0。拖动及惯性阶段均受限幅，边缘释放使用弹簧回到正常范围，不把内容固定在原位。适配器提供默认值，专门演示其它物理的页面仍可自行显式配置。该物理不新增偏好键，语言／主题和已选刷新样式沿用宿主设置。

## 三、语言与兼容边界 <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

业务文案支持简体中文、繁体中文、藏文、英文、日文、法文、西班牙文、德文、俄文和韩文。Flutter 暂无藏语 Material／Cupertino 内置控件词典，因此藏语下的系统控件提示采用英语，业务文案继续使用藏文。未知 Demo 文案没有自动翻译。

本包沿用宿主的 Flutter Material／Cupertino 类型。Flutter 3.50 已将这些入口标为弃用；宿主及既有插件尚未整体迁移到独立 UI 包时，不应局部替换而混用两套 Theme／Scaffold 类型。

菜单只接管左边缘 24 像素的开启手势；正文内部横向滚动保留。完整展开时仍有右上角关闭按钮。设置持久化属于本机演示偏好；解锁和验证码 Demo 均不构成生产认证方案。

## 四、验证 <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

在本包目录运行：

```shell
flutter pub get
flutter test
flutter analyze --no-fatal-infos
```

交互测试验证边缘打开、短拖动回收、左滑关闭、全宽布局、遮罩及返回关闭；刷新专项覆盖两种样式的实际内容位移、阻尼限幅、反向收手取消、松手回弹、惯性边缘回弹与请求去重。宿主 [原生能力测试](../../test/native_parity_demos_test.dart)另验证 ID 唯一性、节点位和节流防抖的时序边界。原生硬件能力需在宿主目标设备另验。

## 五、原生功能平行公共组件 <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- `UiDemoStore`：服务端优先的演示数据源，短超时回退并保留本地可操作状态，后续成功响应恢复真实数据。
- `JobsPointSphere`、`JobsAnalogClock`、`JobsFrozenTable`：透视球面点选、模拟时钟、任意数量冻结列与四种文字布局。
- `JobsScrollingText`、`JobsNotificationQueue`：文字滚动策略与有限并发的通知队列。
- `jobsIconfontSamples`、`JobsIconfontImage` 与图片缓存组件：沿用原生工程的 iconfont 字体和图标数据，资源来源说明见 `assets/fonts/README.md` 与 `assets/iconfont/README.md`。

跨端平台桥接独立位于 `../JobsPlatformLabByPub`；数据与微应用运行时位于 `../JobsLabRuntimeByPub`。

目录说明见 [assets/](./assets/README.md)、[lib/](./lib/README.md)、[test/](./test/README.md)。

<a id="🔚" href="#前言">返回首页</a>
