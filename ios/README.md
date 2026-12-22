# <span id="前言">iOS 应用宿主</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、目录内容](#contents)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：17（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

保存应用入口、[**Flutter**](https://flutter.dev/) 原生桥接、小组件配置及 [**Xcode**](https://developer.apple.com/xcode/) 工程文件。

## 一、<span id="contents">目录内容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [Runner](./Runner/README.md) · 应用宿主与原生通道
- [JobsFlutterWidget](./JobsFlutterWidget/README.md) · 小组件权限和翻译
- [Flutter](./Flutter/README.md) · Flutter 构建配置
- [RunnerTests](./RunnerTests/README.md) · 原生测试
- [Runner.xcodeproj](./Runner.xcodeproj/README.md) · 工程和共享 Scheme
- [Runner.xcworkspace](./Runner.xcworkspace/README.md) · 工作区
- [Podfile](./Podfile) · 原生依赖声明
- [Scripts](./Scripts/README.md) · Xcode Behaviors 的 Pod Install 和 Pod Update 入口

**排查模块重复定义**。一键配置从工程根目录执行 `pod install --project-directory=ios`。[Podfile](./Podfile) 在 `ios/` 内调用 Flutter 的插件安装方法，让它按正确的相对路径识别 `Package.swift`。启用 Swift Package Manager 时，已由它接管的插件不再作为 Pod 安装。使用相同的依赖源和锁定版本时，在 `ios/` 执行 `pod install` 应生成相同的 [Podfile.lock](./Podfile.lock)。

打开 `Runner.xcworkspace`，在 `Xcode → Behaviors` 选择相应入口。终端先列出两种模式的差异，只在等待输入时提示一次按键。直接回车仅处理依赖，输入大写 `YES` 使用完整流程。两种模式均可在官方 CDN 请求发生 HTTP/2 帧或流错误后对同一 URL 使用 HTTP/1.1 重试。

在支持彩色的交互终端中，Pod Install 和 Pod Update 的确认提示为红色加粗，成功的步骤整行显示为绿色加粗。最终结论按失败、跳过、成功的顺序判定，分别显示红色 `[ERROR]`、黄色 `[SKIP]`、绿色 `[OK]`，保留命令退出码。终端用绿色下划线标出下载源和代理地址，警告与错误行也保留这个标记。「下载出口」后紧跟的地址使用蓝色下划线。手动终端、Xcode、Sourcetree 与 Finder 的显示和纯文本日志规则见[终端输出说明](./Scripts/ScriptsByPods/jobs_pod_output.rb/README.md)。详见[入口与确认规则](./Scripts/ScriptsByPods/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
