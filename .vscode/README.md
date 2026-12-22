# <span id="前言">项目编辑器配置</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、目录内容](#contents)
- [二、选择运行平台](#flutter-sdk)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：14（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

保存编辑器启动项、调试任务和工作区选项。

## 一、<span id="contents">目录内容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [launch.json](./launch.json) · 运行主应用、独立 Demo 与专用调试目标
- [settings.json](./settings.json) · 工作区设置及 Flutter SDK 定位
- [tasks.json](./tasks.json) · 查询双 SDK、校验官方 stable、按设备运行或指定鸿蒙运行
- [extensions.json](./extensions.json) · 扩展推荐
- [icon.png](./icon.png) · 工程图标素材

## 二、<span id="flutter-sdk">选择运行平台</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**VS Code**](https://code.visualstudio.com/) 的三个调试配置启动前调用[项目选版入口](../Scripts/Tools/flutter.rb/README.md)检查官方 stable。调试器与分析器使用 `.fvm/flutter_sdk`。运行任务需要终端能找到 [**Ruby**](https://www.ruby-lang.org/) 和 [**FVM**](https://fvm.app/)。

在「运行任务」选择「Flutter · 查询双 SDK 版本」查看当前发布。选择「Flutter · 按设备运行主工程」并输入完整设备 ID，命中 `hdc list targets` 时走鸿蒙。也可直接选择「Flutter · 鸿蒙运行主工程」。这两个任务在终端中运行，保留编辑器的官方 SDK。版本不兼容时见[主工程与验收宿主的区别](../README.md#flutter-sdk-routing)。

**终端配色保护：** 独立运行时，在支持完整保存与恢复配色的交互终端中临时使用黑底白字及统一强调色；正常结束、失败或可捕获中断后恢复进入前的配色，不修改终端全局偏好或 Shell 启动配置。不支持完整保护、无交互终端、`NO_COLOR`、既有纯文本模式和 Sourcetree 场景不切换配色，并沿用纯文本输出约定。强制终止（如 `kill -9`）无法由脚本自身保证恢复，请使用运行时显示的独立恢复入口。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
