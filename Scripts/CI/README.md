# <span id="前言">Flutter 窗口布局与 iOS CI</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

---

## 🔥 前言

> 当前总行数：26（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[`../../.github/workflows/flutter-window-layout.yml`](../../.github/workflows/flutter-window-layout.yml) 在 `main` 推送、Pull Request 和手动运行时执行。只读仓库权限、完整 SHA 固定的 Actions 和单次 90 分钟限时；任何依赖解析、分析、测试、完整构建或产物校验失败都会使任务失败。

## 一、<span id="coverage">执行范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 阶段 | 实际执行与通过条件 |
| --- | --- |
| 工具链 | [**GitHub**](https://github.com/) 的 `xcode-27` Apple Silicon runner，显式选择 `Xcode_27.1.app`；运行时核对 [**Xcode**](https://developer.apple.com/xcode/) 与 iOS Simulator SDK 均不低于 `27.1`。缺失时失败，不退回 runner 默认 `27.0` |
| Flutter | 从根目录 `.fvmrc` 读取 `stable` 频道并解析当次最新稳定 [**Flutter**](https://flutter.dev/) 归档；核对真实 `flutter --version --machine` 的频道及解析出的具体版本，不把 `stable` 与数字版本直接比较。Flutter `3.50.0` / Dart `3.14.0` 为已验基线 |
| 依赖 | 仅在 CI 临时检出中，将随仓带入的 `.dart_tool` 移至本次 runner 的临时目录，避免复用其他 SDK 编译的原生构建钩子。执行 `flutter pub get --enforce-lockfile` 并确认 `pubspec.lock` 未变化。原生构建由 Flutter 解析 [**CocoaPods**](https://cocoapods.org/) 依赖 |
| 分析 | [`analyze-scope.txt`](./analyze-scope.txt) 覆盖 Runner、主入口、启动初始化、友盟模块、功能实验室、中文功能目录、公共包及对应测试。视口监听和两类安全区实现随 [JobsFlutterUtilsByPub](../../JobsByPubs/JobsFlutterUtilsByPub/README.md) 的公开入口逐项执行 `dart analyze --fatal-warnings`。分析出错、告警或目标缺失都会失败，info 原样保留在日志中 |
| 回归 | 对 `test/` 和 `JobsByPubs/JobsDemoFoundationByPub/test/` 执行完整测试，覆盖布局、友盟、形状按钮、功能实验室、旧目录适配、原生对齐 Demo、网络回退恢复和公共交互等。截图采集按测试自身的开关执行 |
| Web | 用 `flutter build web --no-pub` 编译默认入口 |
| OCR | 按独立 SHA256 核验 Microsoft 同版 NuGet 归档，再从仓内 Rust 源码构建 iOS 真机 ARM64 与模拟器 ARM64/x86_64 静态框架。详见 [OCR 构建入口](../../JobsByPubs/JobsRustOCRByPub/ios/JobsRustOCR/Scripts/README.md) |
| iOS 构建 | 对默认 `lib/main.dart` 执行完整 `flutter build ios --simulator --debug --no-pub --no-codesign`，正常链接全部原生插件，不过滤编译失败 |
| 产物 | 核对固定 `Runner.app`、Bundle ID、真实可执行文件、Simulator 平台、构建 SDK≥27.1 与 arm64；全部成立才上传 `Runner.app.zip`，保存 7 天 |

这是明确范围的回归工作流。旧教学源码中的第三方、生成文件不作为批量整改对象；弃用信息原样记录。iOS 编译通过不代表已完成全部真机硬件、所有语言设备组合、原生统计上传或签名发布验收。

## 二、<span id="commands">脚本入口与日志</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[`verify.zsh`](./verify.zsh) 按自身路径定位仓库。无参数仅显示帮助；复用已有匹配 SDK 和依赖配置；首次Dart自举与iOS平台SDK获取自动持续重试，不安装其它开发工具。可在仓库根目录使用：

```shell
/bin/zsh Scripts/CI/verify.zsh --help
/bin/zsh Scripts/CI/verify.zsh analyze
/bin/zsh Scripts/CI/verify.zsh test
```

工作流先从 `.fvmrc` 读取 SDK 声明，再通过[自有SDK准备包](./【MacOS】PrepareFlutterSdk.zsh/README.md)解析 `stable` 的当前发布版本、获取精确 Flutter 归档并核验完整 SHA；网络失败持续重试，作业预算和用户 Cancel 有效。只写 runner 临时目录及本 job 环境，不改系统代理、项目 FVM 绑定或本机全局 SDK。`toolchain` 补齐 SDK 首次缓存后核对 Flutter 的实际频道与版本，以及 Xcode / Simulator SDK / CocoaPods 版本；需显式设置有效的 `DEVELOPER_DIR`。`ios` 先独立补齐 iOS 平台 SDK，再解析原生依赖并只构建一次，仅允许在 `GITHUB_ACTIONS=true` 的 runner 中运行。分析和测试复用已有 package configuration；测试会写入正常的构建缓存，不修改依赖声明。

日志默认写入系统临时目录的 `jobs-flutter-ci`；可以用 `JOBS_CI_LOG_DIR` 指定本次目录。CI 成功或失败都尝试上传 `*.log`：版本、工具链、依赖、逐项分析、完整测试、iOS 构建与产物身份。失败日志上传不改变前序失败状态；应用包仅在全部前序步骤通过后上传。

runner 来源：[Xcode 27 镜像发布说明](https://github.blog/changelog/2026-10-15-xcode-27-runner-image-generally-available/)、[当前软件清单](https://github.com/actions/runner-images/blob/main/images/macos/xcode-27-arm64-Readme.md)。工作流成功必须以相同提交的真实运行结果为准，本地语法检查不能代替远端执行。

**终端配色保护：** 独立运行时，在支持完整保存与恢复配色的交互终端中临时使用黑底白字及统一强调色；正常结束、失败或可捕获中断后恢复进入前的配色，不修改终端全局偏好或 Shell 启动配置。不支持完整保护、无交互终端、`NO_COLOR`、既有纯文本模式和 Sourcetree 场景不切换配色，并沿用纯文本输出约定。强制终止（如 `kill -9`）无法由脚本自身保证恢复，请使用运行时显示的独立恢复入口。

SDK 获取与错误处理的回归入口见 [CI 脚本测试](./Tests/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
