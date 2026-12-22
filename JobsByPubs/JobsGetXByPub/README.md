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

> 当前总行数：27（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

在注册中心声明一次异步工厂，第一次取用才开始初始化。适用于需要异步打开的存储或其他服务。同步构造的依赖继续用原生 `Get.put` 或 `Get.lazyPut`。

## 一、<span id="usage">声明和取用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

主工程通过[本地路径](../../pubspec.yaml)引用包。其他项目可把包放进自己的 `JobsByPubs`，在 `dependencies` 中声明 `jobs_getx` 的相对路径和 `get: ^4.7.3`。以下示例用内存中的字符串演示首次取用、同步查找和注销。

```dart
import 'package:get/get.dart';
import 'package:jobs_getx/jobs_getx.dart';

Future<void> example() async {
  Get.lazyPutAsync<String>(() async => '已就绪', tag: 'sample');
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
