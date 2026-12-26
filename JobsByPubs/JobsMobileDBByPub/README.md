# <span id="前言">JobsMobileDB 的 [**Flutter**](https://flutter.dev/) 本地包</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

## 🔥 前言

> 当前总行数：63（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**离线消息存储**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_mobile_db/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

在本地写入待发消息，重新打开数据库后检查待发状态，再确认投递。

**适用环境**　`jobs_mobile_db 0.1.0-dev` · `Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[ffi](https://github.com/dart-lang/native/tree/main/pkgs/ffi)、[path_provider](https://github.com/flutter/packages/tree/main/packages/path_provider/path_provider)、[web](https://github.com/dart-lang/web/tree/main/web)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_mobile_db:
    path: JobsByPubs/JobsMobileDBByPub
```

**调用示例**　只在空白样例环境顺序执行。支持 iOS、Android 和满足 JSPI、OPFS 条件的浏览器，鸿蒙清单只用于依赖解析。

```dart
import 'package:jobs_mobile_db/jobs_mobile_db.dart';

Future<void> verifyOutbox() async {
  const db = JobsMobileDB();
  await db.run(SampleAction.seed);
  await db.run(SampleAction.send);
  final state = await db.run(SampleAction.reopen);
  assert(state['pending'] == 1);
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_mobile_db"]
  P --> A["JobsMobileDB.run"]
  A --> B["写入后重开"]
  P -.-> D["ffi · path_provider 等"]
```

**关键流程图**

```mermaid
flowchart LR
  A["样例账号"] --> B["JobsMobileDB.run"] --> C["写入后重开"] --> D["读取待发数"]
```

**数据库与版本**　组件 0.1.0-dev 随包声明 SQLite 3.53.0，Android 和 iOS 通过原生桥操作本地文件，Web 使用 OPFS，仅保存 A、B 明文样例，运行时版本未实测。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | lib/jobs_mobile_db.dart 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsMobileDBByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 4 项，失败 0，跳过 0。账号选择、页码边界和桌面不支持分支，未执行原生数据库读写。 |
| 应用联验 | 0 / 5 |  **待验证产品宿主内原生写入、重开与重复投递。** |
<!-- /component-guide -->

本包为跨平台应用提供离线消息的写入与核对接口。

## 一、<span id="应用依赖">应用依赖</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

把整个目录放在应用的 `Packages/Flutter/`，在应用的 `pubspec.yaml` 里声明相对路径并执行 `flutter pub get`。已有 `dependencies` 时只添加下面的 `jobs_mobile_db` 项。

```yaml
dependencies:
  jobs_mobile_db:
    path: Packages/Flutter
```

## 二、<span id="公开接口与数据范围">公开接口与数据范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 [**Dart**](https://dart.dev) 调用[公开接口](./lib/jobs_mobile_db.dart)。首次运行用样例账号 A 生成历史消息，再写入一条待发消息。重开后检查待发数为 1，确认后即使重复确认也只有 1 条已发送。

```dart
import 'package:jobs_mobile_db/jobs_mobile_db.dart';

Future<void> verifyOutbox() async {
  const db = JobsMobileDB();
  await db.run(SampleAction.seed);
  await db.run(SampleAction.send);
  final pending = await db.run(SampleAction.reopen);
  assert(pending['pending'] == 1);
  await db.run(SampleAction.ack);
  final sent = await db.run(SampleAction.ack);
  assert(sent['pending'] == 0 && sent['sent'] == 1);
}
```

- **数据范围**　只操作 A、B 两个账号的明文样例。账号 B 用 `JobsMobileDB(account: SampleAccount.b)`。应用冷启动先调用 `SampleAction.status`，重进已有样例时按照回读结果继续。调用方按顺序等待完成，校验失败会抛出异常。`SampleAction.reset` 会清空当前账号样例，调用前请先确认。
- **移动端**　[原生桥](./lib/src/bridge_native.dart)在后台调用 [**C**](https://www.open-std.org/jtc1/sc22/wg14/) 演示接口。[**Android**](https://developer.android.com/) 由[库配置](./android/build.gradle)打包三种架构。[**iOS**](https://developer.apple.com/ios/) 由 [**CocoaPods**](https://cocoapods.org/) 读取[本地配置](./ios/jobs_mobile_db.podspec)并链接静态框架。宿主无需再手动添加库或链接标记。
- **浏览器**　[网页桥](./lib/src/bridge_web.dart)从[包资源](./assets/web/Flutter.js)加载 [**WebAssembly**](https://webassembly.org/)。使用支持 [**JSPI**](https://v8.dev/blog/jspi) 和 [**OPFS**](https://developer.mozilla.org/en-US/docs/Web/API/File_System_API/Origin_private_file_system) 的浏览器，通过 HTTPS 或 localhost 打开。站点数据清空后样例随之消失。
- **兼容范围**　[专版清单](./pubspec.ohos.yaml)只供靶场工具解析依赖。其他原生平台会返回 `UnsupportedError`。分发时保留[许可证](./LICENSE)和[第三方声明](./ThirdPartyNotices.txt)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
