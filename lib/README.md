# 应用源码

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

> 当前总行数：11（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

这里是主应用和教学示例的 Dart 源码。从 `main.dart` 顺着启动流程阅读，再按需要进入公共层或页面层。

## 一、<span id="contents">文件与目录</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `main.dart` 是主应用入口，也保留 iOS 启动独立 Flutter 引擎所用的入口。
- `app_bootstrap.dart` 显示加载与重试界面，调用 `global.dart` 初始化 GetX 服务。
- [global.dart](./global.dart) 调度 [AppBindings](./commons/bindings/app_bindings.dart)，等待首屏依赖，再恢复应用设置。
- `app.dart` 在服务就绪后装配 GetX 应用、全局加载提示和点击空白收键盘。
- [commons](./commons/README.md) 存放应用共用设置和资源。[pages](./pages/README.md) 存放业务页面和独立示例。[utils](./utils/README.md) 存放应用辅助代码及既有兼容工具。安全区、视口监听、路由观察、图片占位和通用扩展从 [JobsFlutterUtilsByPub](../JobsByPubs/JobsFlutterUtilsByPub/README.md) 导入。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
