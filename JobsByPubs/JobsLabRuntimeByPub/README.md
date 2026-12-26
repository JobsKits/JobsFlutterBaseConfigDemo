# Jobs Lab Runtime

## 🔥 <span id="前言">前言</span>

> 当前总行数：54（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**实验室运行时**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_lab_runtime/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

在独立页面复用沙盒、编解码与计时工具。下面用一段中文演示压缩往返。

**适用环境**　`jobs_lab_runtime 0.1.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[shared_preferences](https://github.com/flutter/packages/tree/main/packages/shared_preferences/shared_preferences)、[archive](https://github.com/brendan-duncan/archive)、[crypto](https://github.com/dart-lang/core/tree/main/pkgs/crypto)、[encrypt](https://github.com/leocavalcante/encrypt)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_lab_runtime:
    path: JobsByPubs/JobsLabRuntimeByPub
```

**调用示例**　传入 decompress 的内容须符合编码格式。压缩只改变表示方式，不提供保密性。

```dart
import 'package:jobs_lab_runtime/jobs_lab_runtime.dart';

void main() {
  final data = JobsLabCodec.compress('离线演示');
  assert(JobsLabCodec.decompress(data) == '离线演示');
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_lab_runtime"]
  P --> A["JobsLabCodec.compress"]
  A --> B["GZip 与 Base64"]
  P -.-> D["shared_preferences · archive 等"]
```

**关键流程图**

```mermaid
flowchart LR
  A["原始文本"] --> B["JobsLabCodec.compress"] --> C["GZip 与 Base64"] --> D["decompress 还原文本"]
```

**数据库与版本**　沙盒按命名空间把字符串映射编码为 JSON 并写入 shared_preferences，仅用于本机实验，不独立建业务库。

**工程评分 · 接入就绪度 100/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | lib/jobs_lab_runtime.dart 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsLabRuntimeByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 8 项，失败 0，跳过 0。沙箱、能力调用、回滚、输入校验、编解码、本地记录与计时器。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。点击后执行含中文的 GZip 与 Base64 往返，确认编码内容有变化并还原原文。 |
<!-- /component-guide -->

[Flutter](https://flutter.dev/) 功能实验室的可复用运行时，宿主依赖使用相对路径，包自身不依赖主工程。

## 一、<span id="usage">公共接口与宿主接入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| API | 演示能力 |
| --- | --- |
| `JobsLabSandbox` | 按应用与账号命名空间持久化，拒绝绝对路径、编码后的越界路径；同一空间串行写入 |
| `JobsLabBridge` | 显式方法白名单、应用能力授权、结构化响应 |
| `JobsLabPatchRegistry` | 校验配置补丁、应用及回滚；原生方法替换见 `jobs_platform_lab` |
| `JobsLabCodec` | Unicode GZIP、Base64、随机盐与 AES-GCM 验证加密 |
| `JobsLabRecordStore` | 对象记录持久化、查询、新增、修改、删除 |
| `JobsLabTimerHub` | 多个可独立开始、暂停、重置、删除的计时器，共用底层调度 |
| `validateCNID18` | 地区码、实际生日、顺序码和校验位检查 |

```yaml
dependencies:
  jobs_lab_runtime:
    path: ./JobsByPubs/JobsLabRuntimeByPub
```

公共包资源通过 `packages/jobs_lab_runtime/assets/catalog.json` 访问，独立命令入口为 `bin/jobs_lab_runtime.dart`。实际页面在宿主 `lib/pages/demos/` 下的 `Demo@名字/` 目录，统一支持独立启动、十语与主题切换。

验证：宿主 `test/lab_runtime_test.dart` 覆盖跨空间隔离、并发写入、白名单拒绝、补丁回滚、校验边界、压缩、密文篡改、CRUD 与计时生命周期。

目录说明见 [assets/](./assets/README.md)、[bin/](./bin/README.md)、[lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
