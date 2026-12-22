# <span id="前言">JobsByPubs</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、目录内容](#jobs-toc-heading-2)
- [二、普通版与鸿蒙专版](#sdk-profiles)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：46（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

收纳本工程自维护的本地 Dart 包和 Flutter 插件。可以在多处复用、能通过公开接口单独导入的能力适合放在这里。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、目录内容 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [`JobsAdaptiveUIByPub/`](./JobsAdaptiveUIByPub/README.md) · 按平台切换应用壳、页面路由及控件样式
- [`JobsAdvancedListByPub/`](./JobsAdvancedListByPub/README.md) · 可编辑、多选、置顶和切换网格的列表
- [`JobsContactIndexByPub/`](./JobsContactIndexByPub/README.md) · 联系人分组及字母索引
- [`JobsDemoFoundationByPub/`](./JobsDemoFoundationByPub/README.md) · 独立 Demo 的公共应用壳、样式与组件
- [`JobsFlutterUtilsByPub/`](./JobsFlutterUtilsByPub/README.md) · 安全区、视口监听、路由观察、图片占位和通用扩展
- [`JobsGetXByPub/`](./JobsGetXByPub/README.md) · [**GetX**](https://pub.dev/packages/get) 异步懒加载、并发复用和按标签注销
- [`JobsInteractiveGeometryByPub/`](./JobsInteractiveGeometryByPub/README.md) · 交互几何计算与 Widget
- [`JobsLabRuntimeByPub/`](./JobsLabRuntimeByPub/README.md) · 实验室的本地沙盒、消息分发和数据工具
- [`JobsMediaGridByPub/`](./JobsMediaGridByPub/README.md) · 图片、视频网格和媒体预览
- [`JobsMediaSourceSheetByPub/`](./JobsMediaSourceSheetByPub/README.md) · 拍摄或相册来源选择
- [`JobsMobileDBByPub/`](./JobsMobileDBByPub/README.md) · 离线消息写入、重开回读、重复确认与事务检查
- [`JobsPlatformLabByPub/`](./JobsPlatformLabByPub/README.md) · Flutter 到 iOS 和 Android 原生功能的插件
- [`JobsProfileInteractionsByPub/`](./JobsProfileInteractionsByPub/README.md) · 头像历史、授权交互和操作反馈
- [`JobsRefreshByPub/`](./JobsRefreshByPub/README.md) · 下拉刷新、上拉分页及其列表状态
- [`JobsRunnersByPub/`](./JobsRunnersByPub/README.md) · Material、Cupertino 和 GetX 启动器
- [`JobsRustOCRByPub/`](./JobsRustOCRByPub/README.md) · 基于 Rust 核心的图像文字识别
- [`JobsSafetyGetValueByPub/`](./JobsSafetyGetValueByPub/README.md) · 带类型和默认值的 Map 安全取值

## 二、<span id="sdk-profiles">普通版与鸿蒙专版</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

按 2026-12-16 的清单，目录下 17 个自建包和 2 个带独立清单的示例都由[项目入口](../Scripts/Tools/flutter.rb/README.md)选择 SDK。日常沿用每个包的 `pubspec.yaml`，包原有最低版本和外部项目的引用方式保持不变。鸿蒙在独立缓存合并同目录的 `pubspec.ohos.yaml`，包括通过其他自建包间接引用的包。

| 维护内容 | 普通版 | 鸿蒙专版 |
| --- | --- | --- |
| SDK | 跟随官方 stable，原有清单规定各包下限 | 跟随 CPF-Flutter 最新稳定适配版，最低 Flutter 3.44.9、Dart 3.12.2 |
| 依赖 | 维护 [`pubspec.yaml`](./JobsAdaptiveUIByPub/pubspec.yaml) | [专版差异](./JobsAdaptiveUIByPub/pubspec.ohos.yaml)只覆盖约束和有差异的依赖。3.44 使用 SDK 内置 Material、Cupertino 和本地化委托，分析工具选用与 SDK 的 `meta` 兼容的 analyzer 13 |
| 控件 API | 保留新版控件的全部参数 | [控件兼容补丁](./JobsAdaptiveUIByPub/flutter.ohos.patch)仅作用于缓存副本，避免旧版不认识的构造参数、重复的 `.ui` 扩展。升级后按[适配条件](../Scripts/Tools/flutter.rb/README.md#selection)重新判断 |

每个以 `jobs_` 开头的包都要验证鸿蒙专版。需要原生实现时在包内提供 `ohos/`，在专版差异中登记 `flutter.plugin.platforms.ohos`。普通版继续使用原有平台声明。

| 包 | 鸿蒙接入方式 |
| --- | --- |
| [jobs_platform_lab](./JobsPlatformLabByPub/README.md#ohos) | ArkTS 方法与事件通道，含传感器、蓝牙、录音、窗口隐私、剪贴板、分享、文档选择与 PDF 浏览。运行时先查能力，未接入的操作返回 `unsupported` |
| [jobs_rust_ocr](./JobsRustOCRByPub/ohos/README.md) | 复用 Dart 协议，鸿蒙调用 Core Vision Kit。Apple 使用 Rust 引擎。按引擎展示结果与置信度 |
| [jobs_demo_foundation](./JobsDemoFoundationByPub/README.md)、[jobs_lab_runtime](./JobsLabRuntimeByPub/README.md) | 偏好存储接入鸿蒙实现，刷新提示音使用适配的播放器及[音频参数补丁](./JobsDemoFoundationByPub/flutter.ohos.patch) |
| [jobs_media_grid](./JobsMediaGridByPub/README.md)、[jobs_profile_interactions](./JobsProfileInteractionsByPub/README.md) | 选图、音频和视频走对应鸿蒙实现。系统相机与媒体操作需用户授权。选图插件传递引用的 Android 生命周期包仍会触发右键检查 |
| [jobs_mobile_db](./JobsMobileDBByPub/README.md) | [专版清单](./JobsMobileDBByPub/pubspec.ohos.yaml)供依赖解析。当前支持 [**Android**](https://developer.android.com/)、[**iOS**](https://developer.apple.com/ios/) 和浏览器，鸿蒙运行待接入 |
| 其余 10 个包 | 使用共享 Dart 源码和专版清单。间接引用的自建包也会解析相应的鸿蒙插件 |

适配来源及提交统一记录在[鸿蒙依赖清单](../Scripts/Tools/HarmonyHost/ohos_plugins.yaml)。首次准备需要访问上游。主工程与独立包分别解析，普通版依赖不受这些替换影响。

从主工程根目录执行以下命令。示例可直接用 `frun` 或右键选中对应 Dart 文件。刷新示例有两个独立入口，须选择具体文件。

```sh
ruby Scripts/Tools/flutter.rb/flutter.rb stable --package JobsAdaptiveUIByPub test
ruby Scripts/Tools/flutter.rb/flutter.rb ohos --package JobsAdaptiveUIByPub test
ruby Scripts/Tools/flutter.rb/flutter.rb ohos --package JobsRunnersByPub/example pub get
frun 'JobsByPubs/JobsRefreshByPub/example/上拉加载&下拉刷新/Refresh.dart'
frun JobsByPubs/JobsRunnersByPub/example/lib/main.dart
```

新增包或带清单的示例时，在同目录补齐鸿蒙差异。共享代码仍维护一份。直接进入包目录执行裸 `flutter` 不会应用专版差异。涉及原生平台的包还要检查各自插件声明和实现，见[体检记录](<../.项目相关报告/Flutter-App骨架资产盘点.md#ohos-plugin-check>)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
