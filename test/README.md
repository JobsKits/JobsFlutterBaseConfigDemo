# <span id="前言">Dart 单元与组件测试</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、目录内容](#contents)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：18（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

验证应用启动、主题、路由、目录、平台通道和各 Demo 的界面与操作。`test` 里的用例可在项目根目录执行 `flutter test`，也可执行 `flutter test test/state_management_demo_test.dart` 单独核对一个业务功能。

## 一、<span id="contents">目录内容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [app_bootstrap_test.dart](./app_bootstrap_test.dart) · 启动加载和失败重试
- [jobs_getx_async_test.dart](./jobs_getx_async_test.dart) · 异步懒加载、并发、标签、失败重试和注销
- [storage_service_test.dart](./storage_service_test.dart) · 注册与首屏预热、偏好恢复和并发启动
- [jobs_app_hosts_test.dart](./jobs_app_hosts_test.dart) · 双平台 GetX 应用宿主
- [demo_entry_coverage_test.dart](./demo_entry_coverage_test.dart) · Demo 独立入口
- [native_scroll_teaching_test.dart](./native_scroll_teaching_test.dart) · 原生滚动组件的子组、独立入口、横纵切换、定位、分页、吸附、嵌套与刷新
- [state_management_demo_test.dart](./state_management_demo_test.dart) · 点击计数、重置和路由
- [native_channel_demos_test.dart](./native_channel_demos_test.dart) · 三种消息通道示例
- [fixtures](./fixtures/README.md) · 回归数据
- [support](./support/README.md) · 共用测试工具
- [JobsMobileDB](./jobs_mobile_db_test.dart) · 入口唯一、发送和确认顺序、页面销毁后的异步回调
- [../integration_test/README.md](../integration_test/README.md) · 设备集成测试

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
