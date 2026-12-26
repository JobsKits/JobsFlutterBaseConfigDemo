# Jobs [**GetX**](https://pub.dev/packages/get) 异步懒加载

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、声明和取用](#usage)
- [二、生命周期与异常](#lifecycle)
- [三、文件与验证](#check)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：68（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**异步依赖注册**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_getx/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

先登记异步工厂，在服务第一次被请求时完成初始化。

**适用环境**　`jobs_getx 0.1.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[get](https://github.com/jonataslaw/getx)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_getx:
    path: JobsByPubs/JobsGetXByPub
```

**调用示例**　宿主还需声明 get 依赖。注册与查找须使用相同类型和标签。

```dart
import 'package:jobs_getx/jobs_getx.dart';

import 'package:get/get.dart';

Future<String> loadService() async {
  Get.lazyPutAsync<String>(() async {
    return '已就绪';
  }, tag: 'sample');
  return Get.findAsync<String>(tag: 'sample');
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_getx"]
  P --> A["Get.findAsync"]
  A --> B["等待初始化"]
  P -.-> D["get"]
```

**关键流程图**

```mermaid
flowchart LR
  A["登记异步工厂"] --> B["Get.findAsync"] --> C["等待初始化"] --> D["按标签取回实例"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_getx.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsGetXByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 11 项，失败 0，跳过 0。并发共享初始化、异常重试、按标签隔离和注销后回调。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。点击触发异步工厂，按标签取回两次，工厂仅执行一次并完成注销调用。 |
<!-- /component-guide -->

在注册中心声明一次异步工厂，第一次取用才开始初始化。适用于需要异步打开的存储或其他服务。同步构造的依赖继续用原生 `Get.put` 或 `Get.lazyPut`。

## 一、<span id="usage">声明和取用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

主工程通过[本地路径](../../pubspec.yaml)引用包。其他项目可把包放进自己的 `JobsByPubs`，在 `dependencies` 中声明 `jobs_getx` 的相对路径和 `get: ^4.7.3`。以下示例用内存中的字符串演示首次取用、同步查找和注销。

```dart
import 'package:get/get.dart';
import 'package:jobs_getx/jobs_getx.dart';

Future<void> example() async {
  Get.lazyPutAsync<String>(() async {
    return '已就绪';
  }, tag: 'sample');
  final value = await Get.findAsync<String>(tag: 'sample');
  assert(identical(value, Get.find<String>(tag: 'sample')));
  await Get.deleteAsync<String>(tag: 'sample');
}
```

主工程的 [AppBindings](../../lib/commons/bindings/app_bindings.dart) 声明存储工厂。[Global.init](../../lib/global.dart) 在恢复主题和语言前等待首次取用。启动完成后，页面直接调用 `Get.find<StorageService>()`。可选服务可把首次等待放在相应功能入口。

## 二、<span id="lifecycle">生命周期与异常</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 操作 | 行为 |
| --- | --- |
| `lazyPutAsync<T>` | 相同类型和标签沿用第一次声明。默认 `permanent` 和 `fenix` 均为 `false`。 |
| `isAsyncRegistered<T>` | 检查工厂或实例是否存在。只登记异步工厂时，原生 `Get.isRegistered<T>()` 仍为 `false`。 |
| `findAsync<T>` | 并发共享一次初始化。失败向调用者传递异常，下次可重试。缺少注册时抛出 `StateError`。也可取已由原生接口注册的对象。 |
| `Get.find<T>()` | 取用已注册的真实实例。异步构造期间它不会等待，请先完成首次 `await`。 |
| `Get.delete<T>()` | 按原生规则释放已就绪实例。`fenix: true` 保留异步工厂，下一次用 `findAsync` 重建。常驻实例与 `GetxService` 的强制删除规则沿用 GetX。 |
| `deleteAsync<T>` | 同时注销工厂和实例。常驻项需 `force: true`。已发出的 I/O 不会中断，迟到的结果被丢弃，原等待者收到 `StateError`。 |

同一类型需要同时存在多个实例时，注册、查找和释放都传相同的唯一 `tag`。页面自行管理的控制器应在退出时注销仍在初始化的任务。工厂内部打开资源后若抛错，需要自行清理已获取的资源。

## 三、<span id="check">文件与验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[公开扩展](./lib/jobs_getx.dart) 只依赖 GetX 与 [**Flutter**](https://flutter.dev/)。[普通清单](./pubspec.yaml)与[鸿蒙差异](./pubspec.ohos.yaml)共用同一份源码。从主工程根目录运行[回归用例](../../test/jobs_getx_async_test.dart)。

```shell
flutter test test/jobs_getx_async_test.dart test/storage_service_test.dart test/jobs_app_hosts_test.dart
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
