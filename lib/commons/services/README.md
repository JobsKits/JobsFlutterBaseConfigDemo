# 应用公共服务

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、文件与目录](#contents)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：10（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

这里放初始化、设置和本地偏好等需要跨页面共用的服务，由应用启动流程按依赖顺序准备。

## 一、<span id="contents">文件与目录</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `storage_service.dart` 提供本地偏好实例。注册统一由 [AppBindings](../bindings/app_bindings.dart) 负责，启动就绪后可用 `Get.find<StorageService>()` 取用。
- `app_initializer.dart` 读取上次保存的主题和语言。
- `app_settings_controller.dart` 向 GetX 页面提供变更通知和设置方法。
- `index.dart` 是调用入口。[legacy](./legacy/README.md) 留存旧接口。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
