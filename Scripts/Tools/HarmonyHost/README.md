# <span id="前言">Flutter 调用鸿蒙原生验收宿主</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [一、生成并构建](#build)
- [二、通道与验证内容](#contracts)

</details>
<!-- jobs-toc:end -->

---

主工程要求 Dart 3.14 及其 UI 包。此处使用 [**Flutter for OpenHarmony**](https://gitcode.com/CPF-Flutter/flutter_flutter) [`3.41.10-ohos-1.0.0`](https://gitcode.com/CPF-Flutter/flutter_flutter/tree/3.41.10-ohos-1.0.0)（Dart 3.11.5）生成只依赖 Flutter SDK 的验收宿主。验收页调用与主工程相同的 [**ArkTS**](https://developer.huawei.com/consumer/cn/arkts/) 方法通道和 RDB 实现，数据保存到该宿主的应用沙盒。

## 一、<span id="build">生成并构建</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

已核对的组合为 arm64 MacOS 上的 [**DevEco Studio**](https://developer.huawei.com/consumer/cn/deveco-studio/) 6.1.1.280 Command Line Tools、HarmonyOS API 24、JDK 17、[**Node.js**](https://nodejs.org/) 和上文固定的 Flutter for OpenHarmony 版本。宿主的最低兼容系统为 API 18。DevEco CLI 归用户管理的工具缓存，可从 [**SDL 镜像**](https://libsdl.org/harmonyos-devtools/) 获取。下面的 `DEVECO_CLT_HOME` 和 `FLUTTER_OHOS` 分别填写命令行工具目录与鸿蒙 Flutter 可执行文件的绝对路径。

```sh
export DEVECO_SDK_HOME="$DEVECO_CLT_HOME/sdk"
export DEVECO_NODE_HOME="$DEVECO_CLT_HOME/tool/node"
export DEVECO_HVIGOR_HOME="$DEVECO_CLT_HOME/hvigor"
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
export PATH="$DEVECO_CLT_HOME/ohpm/bin:$DEVECO_HVIGOR_HOME/bin:$DEVECO_NODE_HOME/bin:$DEVECO_SDK_HOME/default/openharmony/toolchains:$PATH"

node Scripts/Tools/HarmonyHost/prepare.mjs "$FLUTTER_OHOS" "$PWD/../jobs_harmony_native_demo"
cd "$PWD/../jobs_harmony_native_demo"
"$FLUTTER_OHOS" pub get
"${FLUTTER_OHOS%/*}/dart" analyze lib
"$FLUTTER_OHOS" build hap --debug --no-codesign
```

生成器要求目标目录尚不存在，避免覆盖现有宿主。它将 Flutter 页面写入 `lib/main.dart`，将 [**入口与插件**](./entryability/README.md) 写入 `ohos/entry/src/main/ets/entryability/`，并保留 SDK 创建的页面、模块、权限和构建配置。本机已在 `build/ohos/hap/entry-default-unsigned.hap` 生成 arm64 Debug HAP，通过压缩校验并核对包内 Dart kernel、Flutter 引擎和 ArkTS 字节码。安装到设备前须在 DevEco 配置签名并等待设备连接。

## 二、<span id="contracts">通道与验证内容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 点按「Flutter → ArkTS」。`com.jobs.demo/flutter_calls_native` 的 `processText` 返回系统版本、大写文本和原文本的 UTF-8 字节数。用中英文混合字符核对实际转换结果。
- 在原生 RDB 区新增、选中修改、查询、删除和清空。重启后查询尚未删除的记录，验证跨进程恢复。通道 `com.jobs.demo/native_database` 的 `list` 返回 `[{ id: String, name: String, age: int }]`，`add`、`update`、`delete` 和 `clear` 等待写入完成后返回。
- RDB 文件为沙盒中的 `jobs_flutter_native_demo.db`。诊断和样例只用验收宿主自己的数据。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
