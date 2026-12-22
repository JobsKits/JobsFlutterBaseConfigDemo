# CI Flutter SDK 获取

## 🔥 <span id="前言">前言</span>

> 当前总行数：8（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

该包由本仓 GitHub 工作流和 `../verify.zsh` 调用。工作流从项目 `.fvmrc` 读取 `stable` 频道，准备器解析当次最新稳定版的具体版本；架构由工作流声明。

## 一、<span id="sdk-archive">归档与环境变量</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

只写 `RUNNER_TEMP` 及 GitHub 本 job 的 `GITHUB_PATH`、`GITHUB_ENV`，不改系统 Flutter、项目 FVM 绑定、Shell 或代理。

SDK 归档先经随包公共 core 核验解析出的精确版本、架构、可信发布 SHA 和已有网络路线，再持续下载；`stable` 声明另核对 SDK 实际频道，同 SHA 身份可续传，摘要错误保留副本，完整校验及 Flutter / Dart 必要文件检查后原子发布。同版本 / 架构 / SHA 的本 job 可信 SDK 可复用。显式源、Pub 与代理（含空值）保留，自动获取公开 Flutter SDK 时，按当前网络出口选择已验证的路线。只有中国大陆出口优先使用可信大陆镜像。境外和地区未知时只测官方线路，慢速和失败重试也遵守地区限制。可轮换时，归档初次下载连续 20 秒低于 128 KiB/s 会中止该次传输并重新选路。

## 二、<span id="tests">验证与终端输出</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`verify.zsh`仅在SDK获取阶段重试：machine输出先写私有临时文件，成功后发布；iOS构建前独立补齐平台制品。分析、测试、依赖与App构建不因失败重复。SDK内部不设重试总次数，但GitHub工作流90分钟作业预算、步骤预算和用户Cancel仍有效，取消会停止本次下载子树。

隔离回归在同级`Tests/PrepareFlutterSdkTests.rb/`，使用临时假SDK与假网络，不安装真实环境。

**终端配色保护：** 独立运行时，在支持完整保存与恢复配色的交互终端中临时使用黑底白字及统一强调色；正常结束、失败或可捕获中断后恢复进入前的配色，不修改终端全局偏好或 Shell 启动配置。不支持完整保护、无交互终端、`NO_COLOR`、既有纯文本模式和 Sourcetree 场景不切换配色，并沿用纯文本输出约定。强制终止（如 `kill -9`）无法由脚本自身保证恢复，请使用运行时显示的独立恢复入口。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
