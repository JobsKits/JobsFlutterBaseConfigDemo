# 应用核心设置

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

这里放整个应用共用的生命周期和导航设置。外层通过 `index.dart` 引入公共接口。

## 一、<span id="contents">文件与目录</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `AppLifecycleCtrl.dart` 观察应用前后台状态，`AppManager.dart` 管理状态和振动等公共能力。
- `AppNavigatorObserver.dart` 监听路由栈变化。`engagelab_app_badge.dart` 负责清理支持平台的应用角标。
- `app_config.dart` 保留旧示例使用的字样和日志帮助方法。启动配置的定义见 [values](../values/README.md)。
- `app_initializer.dart` 与 `app_settings_controller.dart` 为已有调用提供兼容导出，实际实现见 [services](../services/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
