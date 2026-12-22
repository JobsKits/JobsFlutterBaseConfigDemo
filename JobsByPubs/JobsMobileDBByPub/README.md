# <span id="前言">JobsMobileDB 的 [**Flutter**](https://flutter.dev/) 本地包</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

## 🔥 前言

> 当前总行数：24（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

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
