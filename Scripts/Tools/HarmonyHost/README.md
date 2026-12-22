# <span id="前言">Flutter 调用鸿蒙原生验收宿主</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、生成并构建](#build)
- [二、通道与验证内容](#contracts)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：24（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

要构建完整 App，请走[主工程双 SDK 入口](../../../README.md#flutter-sdk-routing)。这里的[生成器](./prepare.mjs)另建只依赖 [**Flutter**](https://flutter.dev/) SDK 的独立验收宿主，便于单独排查原生通道和数据库。

## 一、<span id="build">生成并构建</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

两者都由[项目 SDK 入口](../flutter.rb/flutter.rb)选择 [**CPF-Flutter**](https://gitcode.com/CPF-Flutter) 最新推荐稳定版。验收页调用与主工程相同的 [**ArkTS**](https://developer.huawei.com/consumer/cn/arkts/) 方法通道和 RDB 实现，数据保存到该宿主的应用沙盒。

完整 App 还会用到本目录的 [UI 兼容包](./compat/material_ui/material_ui.dart.tmpl)和[插件版本清单](./ohos_plugins.yaml)。偏好、路径、音频、视频和图片选择分别取自 [shared_preferences](https://gitcode.com/oh-flutter/shared_preferences)、[path_provider](https://gitcode.com/oh-flutter/path_provider)、[audioplayers](https://gitcode.com/oh-flutter/audioplayers)、[video_player](https://gitcode.com/oh-flutter/video_player) 和 [OpenHarmony Flutter Packages](https://gitcode.com/openharmony-tpc/flutter_packages)。升级插件时一并核对标签、提交、子包路径及依赖关系。兼容包只在专版缓存生成 Dart 源文件。

在 [**MacOS**](https://www.apple.com/macos/) 上准备 [**Node.js**](https://nodejs.org)、[**Ruby**](https://www.ruby-lang.org)、[**fvm**](https://fvm.app) 与 [**DevEco Studio**](https://developer.huawei.com/consumer/cn/deveco-studio/) 命令行工具。DevEco CLI 归用户管理的工具缓存，可从 [**SDL 镜像**](https://libsdl.org/harmonyos-devtools/) 获取。先将 `DEVECO_CLT_HOME` 设为命令行工具目录的绝对路径，再从仓库根目录执行以下命令。首次生成时指定一个尚不存在的目录，已有宿主可直接执行后面三条 `ruby` 命令。

```sh
export DEVECO_SDK_HOME="$DEVECO_CLT_HOME/sdk"
export DEVECO_NODE_HOME="$DEVECO_CLT_HOME/tool/node"
export DEVECO_HVIGOR_HOME="$DEVECO_CLT_HOME/hvigor"
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
export PATH="$DEVECO_CLT_HOME/ohpm/bin:$DEVECO_HVIGOR_HOME/bin:$DEVECO_NODE_HOME/bin:$DEVECO_SDK_HOME/default/openharmony/toolchains:$PATH"

node Scripts/Tools/HarmonyHost/prepare.mjs "$PWD/../jobs_harmony_native_demo"
ruby Scripts/Tools/flutter.rb/flutter.rb ohos --host "$PWD/../jobs_harmony_native_demo" pub get
ruby Scripts/Tools/flutter.rb/flutter.rb ohos --host "$PWD/../jobs_harmony_native_demo" analyze lib
ruby Scripts/Tools/flutter.rb/flutter.rb ohos --host "$PWD/../jobs_harmony_native_demo" build hap --debug --no-codesign
```

生成器先检查目标目录，再通过 `ohos sdk-path` 获取已校验的可执行文件。旧调用仍可在目标目录前传入 Flutter 可执行文件，只有它与自动选定的 SDK 指向同一个真实文件时才会继续。选版失败或路径不符时停止，错误显示在终端。

生成器将 Flutter 页面写入宿主的 `lib/main.dart`，将[入口与插件](./entryability/README.md)写入 `ohos/entry/src/main/ets/entryability/`，并保留 SDK 创建的页面、模块、权限和构建配置。

2026-12-15 在 arm64 MacOS 上由入口选中 `3.44.9+ohos-1.0.0`（Dart 3.12.2），配合 DevEco Studio 的 API 26 工具链和 JDK 17，宿主生成、依赖解析、静态分析与未签名 Debug HAP 构建通过。`build/ohos/hap/entry-default-unsigned.hap` 通过压缩校验，包含 Dart kernel、Flutter 引擎和 ArkTS 字节码。安装到设备前仍须配置签名。较早的 [**Flutter for OpenHarmony** `3.41.10-ohos-1.0.0`](https://gitcode.com/CPF-Flutter/flutter_flutter/tree/3.41.10-ohos-1.0.0)（Dart 3.11.5）、DevEco CLI 6.1.1.280、API 24 和 JDK 17 组合也曾构建通过，当时宿主的最低兼容系统为 API 18。

## 二、<span id="contracts">通道与验证内容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 点按「Flutter → ArkTS」。`com.jobs.demo/flutter_calls_native` 的 `processText` 返回系统版本、大写文本和原文本的 UTF-8 字节数。用中英文混合字符核对实际转换结果。
- 在原生 RDB 区新增、选中修改、查询、删除和清空。重启后查询尚未删除的记录，验证跨进程恢复。通道 `com.jobs.demo/native_database` 的 `list` 返回 `[{ id: String, name: String, age: int }]`，`add`、`update`、`delete` 和 `clear` 等待写入完成后返回。
- RDB 文件为沙盒中的 `jobs_flutter_native_demo.db`。诊断和样例只用验收宿主自己的数据。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
