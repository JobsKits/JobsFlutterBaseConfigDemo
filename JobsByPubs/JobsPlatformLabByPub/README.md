# <span id="前言">Jobs 原生平台实验室</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、能力与入口](#jobs-toc-heading-2)
- [二、接入与调用](#jobs-toc-heading-3)
- [三、Widget 与 Unity 宿主资源](#jobs-toc-heading-4)
- [四、依赖与验证](#jobs-toc-heading-5)
- [五、鸿蒙专版](#ohos)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：99（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**原生能力桥接**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_platform_lab/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

从 Dart 查询设备能力，再按平台支持范围调用传感器等原生接口。

**适用环境**　`jobs_platform_lab 0.1.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　清单未列出额外的包依赖。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_platform_lab:
    path: JobsByPubs/JobsPlatformLabByPub
```

**调用示例**　在已注册插件的宿主中运行。调用具体功能前需核对能力和平台权限。

```dart
import 'package:jobs_platform_lab/jobs_platform_lab.dart';

Future<void> inspectDevice() async {
  final info = await JobsPlatformLab.invoke<Map>('capabilities');
  print(info);
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_platform_lab"]
  P --> A["JobsPlatformLab.invoke"]
  A --> B["原生插件响应"]
```

**关键流程图**

```mermaid
flowchart LR
  A["Dart 查询"] --> B["JobsPlatformLab.invoke"] --> C["原生插件响应"] --> D["能力清单"]
```

**数据库与版本**　原生录音使用应用文件目录，视频和 PDF 可生成临时副本，桌面组件分别读取 iOS App Group 与 Android 本地偏好，不独立建业务库。

**工程评分 · 接入就绪度 100/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | lib/jobs_platform_lab.dart 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsPlatformLabByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。包内测试 通过 4 项，失败 0，跳过 0。平台条件、通道参数与订阅释放，使用模拟消息通道。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。通过真实 iOS 原生通道读取平台、AR、运动、加速度与蓝牙能力字段并回显平台。未验证真机硬件可用性。 |
<!-- /component-guide -->

[**Flutter**](https://flutter.dev/) 与原生 OC／[**Swift**](https://www.swift.org/) Demo 共用语义的系统能力适配层。自有 [**Dart**](https://dart.dev/)／Swift／[**Kotlin**](https://kotlinlang.org/)／[**ArkTS**](https://developer.huawei.com/consumer/cn/arkts/) 代码与第三方引擎分开维护，应用宿主通过公开 MethodChannel 调用。鸿蒙支持范围、权限和测试方式见[鸿蒙专版](#ohos)。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、能力与入口 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

| 能力 | 公开方法 / 事件 | 实际实现 |
| --- | --- | --- |
| AR 空间 | `ar.command`、`ar`事件 | iOS `ARSCNView`，预览、世界追踪、水平／垂直平面、射线放置、缩放、旋转、清空；真 AR 需支持的硬件 |
| BLE | `ble.*`、`ble`事件 | CoreBluetooth／Android BluetoothGatt，扫描、过滤、连接、服务特征、Read／Write／Notify、描述符、RSSI、MTU及重连 |
| BLE 协议工具 | `JobsBleCommandQueue`、`JobsBleCodec`、`JobsBleTrace` | 串行队列、取消排队、超时重试、MTU拆包、示例长度帧／CRC16、录制与回放；显式 Mock 设备单独标注 |
| 传感器 | `motion.start/stop`、`motion`事件 | CoreMotion／Android SensorManager，姿态、加速度、陀螺仪、磁力计 |
| 录音管理 | `audio.*`、`audio`事件 | 原生 AAC/M4A 文件、短按住／长录音、暂停／继续、播放、删除；Android 前台麦克风服务支持后台持续录制 |
| 截图与录屏保护 | `screen.*`、`screen`事件 | iOS 截图通知与录屏时遮罩；Android 截图回调及 FLAG_SECURE。iOS没有阻止系统截图的公开 API |
| 系统操作 | `clipboard.*`、`url.open`、`device.risk` | 系统剪贴板、受限外部 URL scheme、安全信号只读检测；风险信号不是完整安全鉴定 |
| 动态图标 | `icon.status/set` | 读取宿主真实备用图标并切换；Android launcher aliases；未知名称拒绝 |
| 多窗口 | `scenes.list/open` | iOS UIScene、Android独立文档任务；宿主和设备需支持多窗口 |
| 桌面组件 | `widget.write/read` | iOS App Group＋WidgetKit timeline；Android AppWidgetProvider＋本地偏好更新广播 |
| 视频 | `video.record/import/list/saveToPhotos` | 系统相机及自有长按录制，摄像头连续预览、松手结束／上滑取消、录后浮窗预览与相册保存；导入仅接收本App沙盒源文件或视频字节并验证视频轨 |
| 视频滤镜 | `video.import(filter: ...)` | iOS录后以Core Image＋AVVideoComposition真实渲染新MP4并保留音轨：原片／黑白／高反差／怀旧／鲜明／胶片／褪色；Android仅原片，拒绝伪造滤镜成功 |
| RTMP 推流 | `rtmp.start/stop`、`video`事件 | iOS HaishinKit 2.0.9、Android RootEncoder 2.8.1，相机 H.264＋麦克风 AAC，真实服务器确认后才返回成功 |
| PDF | `pdf.open/page/close` | iOS PDFKit、Android PdfRenderer、鸿蒙 PDF Kit。密码打开（iOS 和鸿蒙）、页数、分页栅格化与缩放 |
| 播放器 | `player.command`、`player`事件 | iOS AVPlayerLayer＋AVPlayerViewController＋系统PiP，Android VideoView＋原生全屏／PiP Activity；iOS真实AVPlayerItem流量与码率，Android显式标记为App作用域流量 |
| 动态运行时 | `runtime.inspect/define/patch/rollback` | iOS Objective-C真实动态类、方法、属性元数据、IMP替换与恢复；限定本Lab创建的JobsLabRuntime类。Android真实Class方法／字段检查 |
| Unity | `unity.status/open/message/close` | iOS 真机 `UnityFramework` 动态嵌入及消息，Android已嵌入 UnityPlayer 的公开消息接口 |

业务页面在宿主的中文功能目录，注册表为 `../../lib/pages/demo_hub/platform_catalog.dart`；主 App 和每个文件的 `main()` 使用同一页面。

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、接入与调用 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

```yaml
dependencies:
  jobs_platform_lab:
    path: ./JobsByPubs/JobsPlatformLabByPub
```

```dart
final capabilities = await JobsPlatformLab.invoke<Map>('capabilities');
final subscription = JobsPlatformLab.events('motion').listen(print);
await JobsPlatformLab.invoke('motion.start', {'kind': 'device'});
await JobsPlatformLab.invoke('motion.stop');
await subscription.cancel();
```

方法通道 `jobs_platform_lab/methods`，事件通道 `jobs_platform_lab/events`，AR PlatformView 类型 `jobs_platform_lab/ar`。事件结构为 `topic / time / data`。Web／桌面不会返回伪造的硬件成功数据；调用方应显示不支持并提供返回／重新加载。

宿主 iOS 权限声明包括相机、麦克风、蓝牙、体感和相册写入。权限仅在用户发起对应动作时请求；录音后台需要宿主 `UIBackgroundModes` 包含 `audio`。Android manifest 的能力权限和录音服务由本包合并，拒绝权限会明确返回错误。

RTMP 输入为完整 `rtmp(s)://host/app/stream-key`，需要用户可用的真实服务地址。不要把推流密钥写进源码、README或共享日志。本包保留的 `video.streamStart` 是单独的 iOS WebSocket-JPEG 帧演示，不代替 RTMP，也不声称包含音频。

长按视频场景位于宿主 `lib/pages/demos/Section@直播项目相关/Demo@视频录制直播/Demo@长按视频录制/长按视频录制.dart`，沿用`platform-video`入口，不增加重复目录条目。录前选择滤镜，松手后`video.import`才渲染成片；返回真实文件的`name/path/duration/bytes/filter`后预览及保存。`player.command(load,path)`仅接受本App沙盒视频，可避免通过通道复制整段视频；`video.discard(path)`仅清理临时／cache录制，已导入文件用`video.delete(name)`清理。

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">三、Widget 与 Unity 宿主资源 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

iOS Widget extension 源模板在 `./host_integration/JobsFlutterWidget.swift`。Runner与extension的 `JobsWidgetAppGroup` 和 entitlement 使用相同 App Group，默认 `group.com.example.jobsFlutterBaseConfigDemo`；共享键 `jobs.widget.text`、`jobs.widget.updated`，timeline kind 为 `JobsFlutterLabWidget`。App Group与实际签名团队的配置由宿主维护。Android provider和布局随插件合并，明暗资源跟随系统。

Unity真机引擎实体位于 `./ios/Frameworks/UnityFramework.framework`，来自原生参考工程完整导出并用当前 Xcode 重新构建，匹配 Data 位于 framework 内。它仅有 iphoneos arm64，保持原生参考工程的真机条件语义，禁止伪造／混用模拟器切片。宿主只在 `PLATFORM_NAME=iphoneos` 时嵌入该 framework，并在签名开启时按宿主签名身份签名整个 bundle；无需把开发机源码绝对路径固化为运行依赖。动态加载设置主 Mach-O header、Data Bundle ID，提供 UnitySendMessage 和返回 Flutter 窗口控件。

Android UnityPlayer 适配需要相应 Unity Android 导出库。当前参考工程只提供 iOS导出；禁止把 iOS原生二进制当Android库或用占位页面声称引擎运行。

## <span id="jobs-toc-heading-5" data-jobs-toc="v2">四、依赖与验证 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

HaishinKit依据原生锁定版本 `2.0.9`，依赖 Logboard；RootEncoder依据官方 `2.8.1` API，来自官方项目的 JitPack坐标。第三方源码保持上游所有权，不为消除编译警告修改供应商文件。

Android宿主的依赖解析仓库需包含 `https://jitpack.io`，供 `com.github.pedroSG94.RootEncoder:library:2.8.1` 及同组模块解析。播放器Activity与PiP声明随本包Manifest合并。UIKit分享只展示系统目标选择器；是否实际发出由用户后续操作决定。

- [HaishinKit](https://github.com/HaishinKit/HaishinKit.swift/tree/2.0.9)：BSD许可，Pod锁定版本。
- [RootEncoder](https://github.com/pedroSG94/RootEncoder/tree/2.8.1)：Apache-2.0，Gradle固定坐标。
- [Apple ARKit](https://developer.apple.com/documentation/arkit)、[CoreBluetooth](https://developer.apple.com/documentation/corebluetooth)、[WidgetKit](https://developer.apple.com/documentation/widgetkit)：系统框架。

本工程的通道／协议／页面测试位于 `../../test/platform_lab_test.dart`。硬件调用的测试替身不能代替蓝牙外设、真实AR、麦克风、RTMP服务器及Unity真机运行验收。编译、测试与设备观察分别记录在宿主验证证据中。

## 五、<span id="ohos">鸿蒙专版</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

从主工程根目录运行下列命令，分别验证两个 SDK 的包接口。使用 [项目入口](../../Scripts/Tools/flutter.rb/README.md) 可以在独立副本合并 [鸿蒙清单](./pubspec.ohos.yaml)，保留普通工程的 iOS 和 Android 配置。

```shell
ruby Scripts/Tools/flutter.rb/flutter.rb stable --package JobsPlatformLabByPub test
ruby Scripts/Tools/flutter.rb/flutter.rb ohos --package JobsPlatformLabByPub test
```

[插件入口](./ohos/index.ets) 导出 `JobsPlatformLabPlugin`，由宿主自动注册。[通道实现](./ohos/src/main/ets/JobsPlatformLabPlugin.ets) 绑定前台 UIAbility，方法及事件名称与 Dart 端一致。`isHarmonyOS` 用于选择鸿蒙专用调用方式，`hasNativeBridge` 表示可以调用平台通道，具体能力先查询 `capabilities`。原生播放器视图需要另查 `hasNativePlayerView`，目前仅 iOS 和 Android 提供。

| 能力 | 方法和行为 | 条件与生命周期 |
| --- | --- | --- |
| [传感器和摇一摇](./ohos/src/main/ets/LabMotion.ets) | `motion.start/stop` 提供姿态弧度或三轴加速度、陀螺仪、磁场值，`shake.start/stop` 单独监听加速度 | 切换模式先取消旧订阅。需要宿主声明 `ACCELEROMETER` 和 `GYROSCOPE`，设备缺少所选传感器时返回错误 |
| [蓝牙](./ohos/src/main/ets/LabBluetooth.ets) | `ble.*` 提供扫描、名称和服务过滤、连接、服务发现、特征读写、通知、首个描述符读取、RSSI、MTU 查询与协商 | `ACCESS_BLUETOOTH` 按操作授权。扫描默认 10 秒，连接等待 12 秒。开启 `autoReconnect` 后意外断开仅重试一次，主动断开会取消重试 |
| [前台录音与回放](./ohos/src/main/ets/LabAudio.ets) | `audio.*` 提供 AAC/M4A 录制、电平、暂停、继续、保存、取消、列表、回放和删除。正数 `maxSeconds` 最长 3600 秒，默认不设定时器 | 录音需 `MICROPHONE`。仅访问应用文件目录下的 `JobsPlatformLabRecordings`。已保存录音保留到主动删除或清除应用数据，宿主解绑会取消未完成录音并释放回放 |
| 窗口与截图 | `screen.status/protect` 查询或切换当前窗口隐私模式，开始监听截图事件。`scenes.list` 返回当前窗口标识与可见状态 | 需要 `PRIVACY_WINDOW`。解绑时只撤回插件自己启用的保护，不承诺检测持续录屏或枚举所有应用窗口 |
| 剪贴板、链接与系统信息 | `clipboard.read/write` 读写纯文本，`url.open` 仅接受 HTTP(S)，`device.risk` 仅报告系统构建类型信号 | 读取剪贴板需 `READ_PASTEBOARD`。系统构建类型不能证明设备安全性 |
| 系统分享 | `system.share` 通过 Share Kit 打开系统面板，接收 `text`、HTTP(S) 链接 `url` 和可选的 `title` | 至少提供文字或链接之一。`presented: true` 只表示系统面板已调起，用户后续决定是否发送 |
| [PDF 浏览](./ohos/src/main/ets/LabPdf.ets) | `pdf.open` 接收可选密码和 PDF 字节。省略 `bytes` 时打开系统文档选择器，取消返回 `cancelled: true` 并保留旧文档。成功返回 `pages` 与 `cancelled: false`。用 `pdf.page` 传零起始页码 `index` 和宽度 `width`，返回 PNG 字节 | 支持 64 MiB 以内的 PDF，默认渲染宽度 1200 像素，宽度上限 3072、高度上限 4096。仅缓存所选文件，关闭文档、替换文档或宿主解绑时释放临时副本 |

权限在宿主 `entry/src/main/module.json5` 中使用 `ohos.permission.` 前缀。麦克风、蓝牙和读取剪贴板还需要用途说明和 `EntryAbility` 使用场景，[权限检查](./ohos/src/main/ets/LabChannel.ets)在对应动作发生时执行。设备不支持、权限被拒或系统调用失败时返回 `PlatformException`。

鸿蒙尚未实现 AR、原生播放器视图、RTMP、视频录制及滤镜、Unity、桌面组件、动态图标、创建多窗口和运行时类检查或修改。调用这些通道方法会返回 `unsupported`。

[包级测试](./test/platform_channel_test.dart)覆盖平台判断、方法参数、错误传播、事件过滤和订阅释放。两套 SDK 的测试和静态分析已通过，独立鸿蒙宿主已构建未签名调试 HAP。蓝牙外设、传感器、麦克风、剪贴板、窗口隐私、分享、文件选择和 PDF 渲染仍需在签名真机逐项验证。

目录说明见 [android/](./android/README.md)、[host_integration/](./host_integration/README.md)、[ios/](./ios/README.md)、[lib/](./lib/README.md)。

<a id="🔚" href="#前言">返回首页</a>
