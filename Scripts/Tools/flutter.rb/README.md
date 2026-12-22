# <span id="前言">按目标平台选择 [**Flutter**](https://flutter.dev/) SDK</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、运行与检查](#usage)
- [二、版本来源与缓存](#selection)
- [三、执行边界](#limitations)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：43（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[选版脚本](./flutter.rb)每次从发布源确定目标版本。默认工程与编辑器跟随官方 stable，鸿蒙单次使用 [**CPF-Flutter**](https://gitcode.com/CPF-Flutter) 最新适配稳定版。[根目录的流程图](../../../README.md#flutter-sdk-routing)说明两条路径如何检查兼容性。

## 一、<span id="usage">运行与检查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在本目录执行，需 [**Ruby**](https://www.ruby-lang.org/) 2.6 及以上、[**Git**](https://git-scm.com/)、[**curl**](https://curl.se/) 和支持 `api context`、`spawn` 的 [**FVM**](https://fvm.app/documentation/guides/basic-commands)。从其他目录调用时只需调整脚本路径，默认工程按脚本位置定位。

```sh
ruby ./flutter.rb versions
ruby ./flutter.rb stable check
ruby ./flutter.rb ohos --version
ruby ./flutter.rb ohos check
```

| 参数 | 行为 |
| --- | --- |
| `versions` | 只查远端清单与标签，显示官方版本、配套 Dart、鸿蒙标签和提交，不安装 SDK |
| `run -d DEVICE_ID` | 将完整 ID 与 `hdc list targets` 逐行匹配。命中走鸿蒙，未命中或找不到 hdc 走官方。hdc 执行出错则停止 |
| `build hap`、`build app` | 使用鸿蒙 SDK。其他构建目标使用官方 SDK |
| `stable`、`ios`、`android`、`macos`、`windows`、`linux`、`web` | 指定官方 SDK，后接命令。指定平台只决定 SDK，仍用 `-d` 选择设备 |
| `ohos` | 明确使用鸿蒙 SDK，无需通过设备列表猜测平台 |
| `ohos --host DIR` | 只接受[生成器](../HarmonyHost/README.md)的独立验收宿主，按调用时的目录解析 DIR，检查宿主自己的依赖 |
| 平台后接 `check` | 核验 SDK 与递归依赖的版本约束。鸿蒙会同步专版源码和清单。此命令不负责第三方求解和应用构建 |
| 平台后接 `launcher` | 供右键运行器调用。成功时 stdout 仅输出一行 JSON，`root` 指向实际工作目录，`flutter` 指向核验后的可执行文件。日志写入 stderr，失败即停止 |
| `stable`、`ohos` 或 `run` 后接 `--package Jobs…ByPub[/example]` | 在对应自建包或示例中执行。指定文件时 `-t` 相对该包根目录。包名按仓库目录白名单校验 |
| 平台后接 `sdk-path`、`--version`、`--version --machine`、`doctor`、`devices` | 仅检查工具或设备，可在主工程不兼容时使用。`sdk-path` 仅向标准输出写入可执行文件路径 |
| 平台后接其他 Flutter 命令 | 通过工程检查后，按原参数运行一次并返回退出码。禁止 `channel`、`upgrade`、`downgrade`。命令名写在选项前 |

常规构建、设备运行与单独启动 Demo 的示例。将 `DEVICE_ID` 替换为实际设备完整 ID。

```sh
ruby ./flutter.rb stable devices
ruby ./flutter.rb run -d DEVICE_ID
ruby ./flutter.rb android run -d DEVICE_ID -t lib/main.dart
ruby ./flutter.rb build apk --debug
ruby ./flutter.rb ohos run -d DEVICE_ID
ruby ./flutter.rb ohos --package JobsAdaptiveUIByPub test
ruby ./flutter.rb run --package JobsRunnersByPub/example -d DEVICE_ID -t lib/main.dart
ruby ./flutter.rb build hap --debug --no-codesign
```

## 二、<span id="selection">版本来源与缓存</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

1、从[官方清单](https://storage.googleapis.com/flutter_infra_release/releases/releases_macos.json)按宿主系统、架构和 `current_release.stable` 提交匹配版本。仅在出口明确为中国大陆时优先核验 Flutter 国内镜像。境外或地区未知时只查询官方存储和官方 JSON API，低速或失败也不自动连接大陆镜像。已指定 `FLUTTER_STORAGE_BASE_URL` 时仅查询该源，显式空值走默认官方地址。使用镜像时标出发布时间。

2、非鸿蒙沿用[根配置](../../../.fvmrc)和 `.fvm/flutter_sdk`。缺失时安装并绑定 stable，已落后且工作树干净时在项目外升级。macOS 复用[网络适配器](<../../ScriptsByDevTools/Scripts/【MacOS】FlutterSDK命令适配.sh/README.md>)。共享 stable 缓存的更新会被引用该缓存的其他项目看到。遇到需升级但有本地修改、来源不符或链接冲突时保留现状并停止。

3、鸿蒙读取[适配仓库](https://gitcode.com/CPF-Flutter/flutter_flutter)远程标签。只匹配 `X.Y.Z+ohos-A.B.C` 和 `X.Y.Z-ohos-A.B.C` 两种完整数字格式，在官方 stable 上限内按两组三段数字选择最高版本。带注解标签取其实际提交。适配仓库若改变命名或推荐规则，需同步核对筛选条件。

4、复用用户缓存中 `JobsFlutter/fvm/harmony/versions/custom_jobs_ohos_<提交>`，可用 `JOBS_HARMONY_FVM_CACHE` 指定独立缓存根目录的绝对路径。缺少该提交时按标签克隆，在同卷临时目录验证后放入缓存。核对来源、提交、实际版本、[**Dart**](https://dart.dev/) 和 `build hap` 能力，单次通过 `fvm spawn` 运行。FVM 可能提示无法按语义版本比较 `custom_` 名称，入口已单独核验提交与版本。保留旧缓存和主工程绑定。

5、在鸿蒙缓存的 `projects/` 下，按仓库真实路径和适配提交分别保存工作目录。复制主工程与[各包](../../../JobsByPubs/README.md#sdk-profiles)源码、资源和测试，避免分析器沿符号链接读回普通版。保留专版自己的依赖锁、编译目录与签名配置。运行、构建或 `launcher` 首次需要宿主时用选中 SDK 生成 `ohos/`，为主工程接入 [ArkTS 模板](../HarmonyHost/README.md)与字节码 HAR 设置。

6、合并各目录的 `environment`。当适配 SDK 尚未达到普通主工程的 Flutter 和 Dart 下限时，再按名称覆盖 `dependencies` 和 `dev_dependencies` 中的差异项。3.44 的 UI 兼容包重导出 SDK 自带组件。[主工程补丁](../../../flutter.ohos.patch)将滚动缓存换成旧参数，省去旧版缺少的断字、按钮选中和复选标记间距参数。[自适应包补丁](../../../JobsByPubs/JobsAdaptiveUIByPub/flutter.ohos.patch)处理控件差异。补丁只在暂存的 `lib/` 中应用，源码变更导致不匹配时停止。鸿蒙达到普通版下限后复用普通版 UI API，继续使用独立 SDK、原生插件和工作目录。

7、[原生插件清单](../HarmonyHost/ohos_plugins.yaml)按包的直接和间接依赖生成 `dependency_overrides`。首次用 Git 浅克隆并核对标签、提交和仓库来源，再用 `git archive` 与 `tar` 导出供 Hvigor 写入生成文件的构建副本。原生插件版本与 SDK 选版分开维护。主工程的蓝牙、麦克风、剪贴板和相机授权由具体功能发起。

8、运行或构建的 `-t` 目标位于选中的工作目录内。Hvigor 会把目标路径拼入命令。遇到空格、括号、`&` 等字符时，项目命令在缓存生成安全文件名，仅转导出原入口的 `main`。

## 三、<span id="limitations">执行边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

日志输出到终端。Ctrl+C 取消。无法确认版本、没有合格标签或 SDK 不兼容时以非零状态退出。选版保留普通版约束与全局 SDK。实际 `pub get`、运行和构建仍可能写入所选工程的锁文件和生成目录。专版每次启动刷新源码，编辑请回原工程，保存后重新运行。不要在缓存目录维护代码。

工程检查覆盖当前使用的数字范围和 `^` 约束。第三方依赖求解、插件适配、DevEco 工具链及设备签名仍需按实际目标验证。可执行[隔离回归](./flutter_test.rb/README.md)检查选版和错误处理。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
