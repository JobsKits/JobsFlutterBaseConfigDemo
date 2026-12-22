# 应用全局依赖

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、新增依赖时如何选择](#contents)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：10（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[app_bindings.dart](./app_bindings.dart) 统一声明主应用的 [**GetX**](https://pub.dev/packages/get) 依赖。[index.dart](./index.dart) 同时导出[异步懒加载扩展](../../../JobsByPubs/JobsGetXByPub/README.md)。公共入口为 [commons/index.dart](../index.dart)。

## 一、<span id="contents">新增依赖时如何选择</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 启动必需的异步服务在 `registerServices()` 声明，在 [Global.init](../../global.dart) 等待。页面用 `Get.find<StorageService>()` 读取已就绪的服务。
- 需要时才打开的服务只在 `registerServices()` 声明，首次使用 `await Get.findAsync<T>()`。同步构造用 `Get.lazyPut<T>`，取用时直接 `Get.find<T>()`。
- 应用设置随[宿主](../../pages/demo_hub/demo_hub_app.dart)挂载、换绑和释放。页面用 `Get.find<AppSettingsController>()` 或 `GetBuilder` 取用。
- 独立教学示例和多实例页面的局部控制器留在各自的作用域，避免同时打开的页面共享一份状态。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
