# 项目脚本

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、项目级 Agent Skills](#jobs-toc-heading-2)
- [二、开发与验证工具](#jobs-toc-heading-3)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：17（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、项目级 Agent Skills</span><!-- jobs-toc:heading-end -->

在工程根目录运行 `./Scripts/ScriptsByAI.command/ScriptsByAI.command`，安装或更新本工程的 [Agent Skills](./ScriptsByAI.command/README.md)。

iOS 和 macOS 的 [CocoaPods](https://cocoapods.org/) 各自在常规 `pod install` 的 `post_integrate` 阶段非交互调用同一脚本。单次安装可用 `JOBS_SKIP_AI_SKILLS=1 pod install` 跳过 Skills 同步。[iOS 的 Xcode 基础安装](../ios/Scripts/ScriptsByPods/README.md)与 `pod update` 同样跳过。同步失败时显示告警，CocoaPods 继续收尾。

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、开发与验证工具</span><!-- jobs-toc:heading-end -->

- [Flutter 双 SDK 选版](./Tools/flutter.rb/README.md) · 按设备或构建目标核验官方与鸿蒙各自的最新稳定版
- [CocoaPods 源选择](<./ScriptsByPods/【MacOS】🌐CocoaPods源自动选择.command/README.md>) · 选择公共 Specs 源
- [CocoaPods 网络适配](<./ScriptsByPods/【MacOS】🌐CocoaPods网络适配.command/README.md>) · 配置当前安装进程的网络链路
- [Flutter 开发工具](<./ScriptsByDevTools/README.md>) · 准备 Flutter SDK 与开发环境
- [Flutter 鸿蒙验收宿主](<./Tools/HarmonyHost/README.md>) · 生成 OpenHarmony 测试宿主
- [Fastlane 初始化](<./【MacOS】Fastfile.command/README.md>) · 为 Android 工程初始化配置
- [打开 Android 工程](<./【MacOS】双击用Android Studio打开项目.command/README.md>) · 使用 Android Studio 打开 Android 宿主
- [注入 VS Code 配置](<./【MacOS】💉VSCode配置注入@当前项目.command/README.md>) · 更新既有嵌套配置目录
- [启动 JSON Server](<./【MacOS】启动JSON_SERVER.command/README.md>) · 从工程 JSON 资源启动模拟接口
- [CI 运行工具](./CI/README.md) · 准备 Flutter SDK、运行静态分析与测试、检查 iOS 编译产物

更多脚本按 [CocoaPods 工具](./ScriptsByPods/README.md)和[跨平台辅助工具](./Tools/README.md)分组。
