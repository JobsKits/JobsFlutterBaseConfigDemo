# JobsRustOCRByPub

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、能力与调用](#api)
- [二、平台目录与依赖](#native)
- [三、Demo 与验证](#demo)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：69（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**本地文字识别**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_rust_ocr/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

把图片字节交给平台识别引擎，在设备上完成文字识别。

**适用环境**　`jobs_rust_ocr 0.1.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　清单未列出额外的包依赖。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_rust_ocr:
    path: JobsByPubs/JobsRustOCRByPub
```

**调用示例**　使用 PNG 或 JPEG 编码字节。iOS、MacOS 使用 Rust 核心，鸿蒙专版使用系统识别能力。

```dart
import 'package:jobs_rust_ocr/jobs_rust_ocr.dart';

import 'dart:typed_data';

Future<void> recognize(Uint8List bytes) async {
  const client = JobsRustOCR();
  final result = await client.recognize(image: bytes);
  print(result);
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_rust_ocr"]
  P --> A["JobsRustOCR.recognize"]
  A --> B["原生识别引擎"]
```

**关键流程图**

```mermaid
flowchart LR
  A["编码图片"] --> B["JobsRustOCR.recognize"] --> C["原生识别引擎"] --> D["返回文字与引擎信息"]
```

**数据库与版本**　从随包资源读取离线模型和样本，识别结果是否落盘由宿主决定，不独立建业务库。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | lib/jobs_rust_ocr.dart 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsRustOCRByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。包内测试 通过 3 项，失败 0，跳过 0。样本、调用协议、置信度与空结果处理，使用模拟通道，未调用实际识别引擎。 |
| 应用联验 | 0 / 5 |  **待验证真机离线引擎对实际图片的识别。** |
<!-- /component-guide -->

为 [**Flutter**](https://flutter.dev/) 提供统一文字识别接口。iOS 与 MacOS 使用 Jobs 的 [**Rust**](https://www.rust-lang.org/) OCR 核心，鸿蒙专版使用 [**HarmonyOS Core Vision Kit**](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/core-vision-text-recognition-api/)。插件不上传图片，结果中的 `engine` 标明实际引擎。

## 一、<span id="api">能力与调用</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

```dart
const client = JobsRustOCR();
final version = await client.coreVersion();
final sample = await client.sampleImage();
final result = await client.recognize();
// 实际导入的 PNG/JPEG 等图像编码数据：client.recognize(image: bytes)
await client.cancel();
```

- `recognize()` 使用当前平台随包样本，`recognize(image: bytes)` 使用调用者提供的图像数据。
- `JobsOCRResult` 返回 `text`、`lines`、图像像素尺寸、`elapsedMs` 与引擎标识。每行包含文字与 `[x0,y0,x1,y1]` 像素边界。无文字是有效空结果。
- 显示置信度前检查 `line.hasConfidence`。鸿蒙系统未提供此值，旧接口保留的数字 0 仅为兼容默认值。`result.hasLineConfidence` 在结果非空且每行均有分数时为真。
- 原生错误通过 `PlatformException` 返回；无已注册插件为 `MissingPluginException`。结果结构无法解析时抛出 `FormatException`，不把它当成功。
- 调用 `cancel()` 后仍需等待识别结束。鸿蒙系统没有中断句柄，插件会丢弃迟到结果，原请求返回 `cancelled`。
- 此插件不持久保存图片、文字或用户偏好。页面主题与语言由宿主 Foundation 管理。

## 二、<span id="native">平台目录与依赖</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- `lib/` 为公开 Dart 协议与类型；`ios/Classes/`、`macos/Classes/` 为 `jobs/rust_ocr` MethodChannel 桥接。
- Apple 自包含 SDK 副本放在 `ios/JobsRustOCR/`、`macos/JobsRustOCR/`；模型与样本由 SDK 自身资源 bundle 管理，不重复宣告成 Flutter 网络资源。
- 工程 Podfile 在 SDK 的真实 `JobsRustOCR.podspec` 存在时，以相对路径注册本地 Pod。插件同步声明对应依赖；SDK 尚未准备时仍能构建其它 Demo，OCR 页面返回明确 `core_unavailable`。
- SDK 就绪后的构建必须运行宿主原有依赖准备流程，不能把条件编译可通过当作核心已接入。
- 鸿蒙专版通过 `pubspec.ohos.yaml` 登记 [JobsRustOCRPlugin](./ohos/README.md)。普通版保留 Apple 平台声明。鸿蒙宿主需要支持文字识别的 Stage 设备，系统服务不可用时会返回 `core_unavailable`。
- 当前 Apple SDK 最低支持声明为 iOS15.1／macOS14.0，宿主与桥接插件已对齐；更旧系统尚未验证。
- 插件包装层为 MIT；所带核心、推理运行时与模型保持各自许可，模型使用不因本包装层而获得额外授权。

## 三、<span id="demo">Demo 与验证</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- 首页“媒体与设备 → 离线文字识别”，源码 `lib/pages/demos/Section@系统能力与硬件通信/Demo@离线文字识别/离线文字识别.dart`，同文件提供独立 `main`。
- 页面包括预置样本、选图、识别、取消、行框、引擎提供的逐行置信度与复制。页面初次打开不自动执行识别。
- 独立自动验收入口 `lib/pages/demos/Section@系统能力与硬件通信/Demo@离线文字识别/验收入口.dart` 复用同一页面与真实插件；同名 [MacOS 原生验收脚本包](test/【MacOS】🧪移动OCR验收.command/README.md) 支持 `--simulator`／`--device`、自动设备选择和实际样本 JSON 回执，编译成功不能代替通过。
- 宿主 `test/rust_ocr_test.dart` 覆盖协议解析、非法结果、十语、显式识别、取消晚回调及未接入平台。测试注入只用于测试，不进入生产识别路径。
- 当前验证及未验边界见[资产盘点](../../.项目相关报告/Rust-OCR集成资产盘点.md)。Dart 测试不能替代 SDK 模型推理、构建、实际页面或真机验收。
- 2026-11-16已完成独立入口的官方iOS模拟器构建／启动和真实随包样本识别：35行、约645ms，模型／原始许可随App，新kernel含本轮run_id，989份Dart源码SHA未变。证据与冻结App从资产盘点进入；driver JSON是实际回调摘要，不含完整text／lines，真机与Flutter MacOS运行仍未验。

目录说明见 [ios/](./ios/README.md)、[lib/](./lib/README.md)、[macos/](./macos/README.md)、[ohos/](./ohos/README.md)、[test/](./test/README.md)。

<a id="🔚" href="#前言">我是有底线的➤点我回到首页</a>
