# <span id="前言">[**Flutter**](https://flutter.dev/) SDK 命令适配</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、命令转发与网络选路](#network)
- [二、归档获取与缓存](#archive)
- [三、终端显示](#terminal)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：12（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

用 `/bin/sh ./【MacOS】FlutterSDK命令适配.sh 原SDK命令 参数...` 调用，保留原解释器、标准输入和参数。

## 一、<span id="network">命令转发与网络选路</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**fvm**](https://fvm.app) 安装使用公共两阶段接口。普通 Flutter 或 [**Dart**](https://dart.dev) 命令先补齐所属 SDK，再执行原业务一次。SDK 网络设置仅作用于子进程。安装或升级 Flutter cask 时，适配器从 [**Homebrew**](https://brew.sh/) 的 JSON 中读取真实 URL，由 Homebrew 继续核对原地址与摘要。

只有出口明确为中国大陆（`CN`）时，自动选路才探测并优先使用大陆镜像。境外或地区未知时，公开 SDK 只在官方来源间选择，低速或失败也不探测大陆镜像。用户指定的源、代理及空值保持原样。同级[网络选路模块](../【MacOS】FlutterSDK网络选路.zsh/README.md)负责真实制品采样、缓存、失败重测和取消任务。适配器不写入用户 Shell 配置，分发时请随原入口整体复制。

## 二、<span id="archive">归档获取与缓存</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

尚未取得 cask 的原始 URL 时，适配器先对 `brew info` 做限时查询。若没有固定源、私有配置或认证，大陆出口按清华、中科大、官方 API 的顺序重试。其余出口只用官方 API，`--brew-cask-once` 查询失败时交回上层换路。显式设置（包括空值）交由 Homebrew 解释。cask 不存在、权限不足、磁盘或格式错误时停止。SDK 安装包单独测速。`flutter upgrade` 选定目标频道的制品来源后，在同一子进程网络环境核对 SDK 的真实 [**Git**](https://git-scm.com/) 跟踪源，再执行升级。自定义分支仅使用代表性制品测速，保留用户分支。

`--official-archive stable 输出文件`仅取得manifest精确版本/架构并校验SHA256的官方SDK归档，解压留给入口一次执行；`--releases`按出口地区读取并验证 SDK 发布清单，`fvm releases` 沿用原命令输出。公开归档有替代路线时，首轮连续 20 秒低于 128 KiB/s 会保留下载片段并重测，多轮低速后放宽阈值；`--brew-dart brew install|upgrade`只维护既有FVM前置Dart formula，从Brew当前bottle或source元数据读取供应商URL，无法完成原鉴权预检时明确降级原通道继续实际获取，不假称已验证payload。Dart返回0还须验证原生入口。`channel`先测原SDK Git目标ref，后续upgrade单独测新制品。

所有FVM首次执行前（包括metadata/context/version）先用公共`--fvm-runtime`核验真实外部Dart依赖，只有冷Flutter Dart shim需要SDK预备；Mach-O、独立原生Dart及健康缓存免网，取消原码返回。只有 `dart pub global activate fvm` 在大陆出口会比较 [**pub.dev**](https://pub.dev/) 与 `pub.flutter-io.cn`，版本或 SHA-256 不一致时使用官方。境外及地区未知时仅探测 `pub.dev`。如果指定了 `PUB_HOSTED_URL`（包括空值）或额外参数，直接沿用原设置。失败时重测当前出口允许的来源，成功后验证原缓存入口。普通 Dart 项目命令只执行一次。完整资源包含同级SDK获取重试模块。

## 三、<span id="terminal">终端显示</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**终端配色保护：** 独立运行时，在支持完整保存与恢复配色的交互终端中临时使用黑底白字及统一强调色；正常结束、失败或可捕获中断后恢复进入前的配色，不修改终端全局偏好或 Shell 启动配置。不支持完整保护、无交互终端、`NO_COLOR`、既有纯文本模式和 Sourcetree 场景不切换配色，并沿用纯文本输出约定。强制终止（如 `kill -9`）无法由脚本自身保证恢复，请使用运行时显示的独立恢复入口。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
