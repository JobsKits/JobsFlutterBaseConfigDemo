# <span id="前言">Runner 工作区的依赖管理</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、登记两个操作](#jobs-toc-heading-2)
- [二、选择模式](#jobs-toc-heading-3)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：19（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

安装与更新共用 [终端输出说明](jobs_pod_output.rb/README.md) 中的 `jobs_pod_output.rb`。移动工程时保留同名目录，项目根目录终端、Xcode、Sourcetree 与 Finder 入口均可使用它。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、登记两个操作 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在 [**Xcode**](https://developer.apple.com/xcode/) 打开 [Runner.xcworkspace](../../Runner.xcworkspace/)，选择 `Xcode → Behaviors` 下的安装或更新操作。终端显示的目标应为当前项目的 `ios/Podfile` 所在目录。先在项目根运行 `fvm flutter pub get` 准备 [**Flutter**](https://flutter.dev/) 生成配置。

Behaviors 是用户设置。换机时在 `Xcode → Behaviors → Edit Behaviors…` 为下面两项启用 `Run`。同名行为已配置时核对路径即可。路径相对于工作区所在的 `ios/` 目录，不能再加 `ios/` 前缀。

| 操作与说明 | Run 相对路径 |
| --- | --- |
| [🫘当前工程 · Pod Install](<./【MacOS@Xcode】🫘当前工程Pod Install.command/README.md>) | `Scripts/ScriptsByPods/【MacOS@Xcode】🫘当前工程Pod Install.command/【MacOS@Xcode】🫘当前工程Pod Install.command` |
| [🫘当前工程 · Pod Update](<./【MacOS@Xcode】🫘当前工程Pod Update.command/README.md>) | `Scripts/ScriptsByPods/【MacOS@Xcode】🫘当前工程Pod Update.command/【MacOS@Xcode】🫘当前工程Pod Update.command` |

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、选择模式 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 终端输入 | 行为 |
| --- | --- |
| 直接回车 | 运行所选命令，保留 Flutter 插件和工程集成，跳过额外测速、代理探测、源码归档回退与 Skills 同步。 |
| 大写 `YES` 后回车 | 先检查 `pod --version`，再走 [Podfile](../../Podfile) 的常规流程，保留已有环境开关。安装后同步 Skills，更新不触发同步。 |
| 其它输入、EOF、Ctrl+C | 取消，确认前不调用 pod、不写业务日志。 |

基础模式仅给当前 pod 子进程设置 `JOBS_POD_INSTALL_PURE=1`、`JOBS_POD_INSTALL_SKIP_EXTERNAL_SCRIPTS=1`、`JOBS_POD_NETWORK_ADAPT=0`、`JOBS_POD_GITHUB_ARCHIVE_FALLBACK=0`。依赖仍可能联网，两种模式在选中官方 CDN 后均启用 [iOS 下载回退](<../../../Scripts/ScriptsByPods/【MacOS】🌐CocoaPods源自动选择.command/README.md>)。仅发生 HTTP/2 帧或流错误的 GET 在原生重试时改用 HTTP/1.1 新连接。保留私有源、已有重试预算和最终退出码。

脚本使用系统 `/bin/zsh` 和已有 [**CocoaPods**](https://cocoapods.org/)，不自动安装工具。优先读取 `--xcode-path` 提供的绝对路径，然后读取 `XcodeWorkspacePath` 或 `XcodeProjectPath`。从目标向上找到最近的 Podfile，遇仓库边界停止，拒绝生成的 Pods 工程和明确非 iOS 的平台声明。无交互输入时由临时启动器将目标交给终端，最终结果以终端和本次日志为准。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
