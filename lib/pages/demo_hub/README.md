# 功能实验室目录与导航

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

> 当前总行数：15（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

这里存放功能实验室本身的页面和支撑代码。一个文件适合放在这里，如果它负责让用户浏览、搜索、打开或管理多个 Demo，或支撑整个目录的界面。

## 一、<span id="contents">文件与目录</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `demo_hub_app.dart` 装配 GetX 宿主、路由和生命周期。挂载、更新与退出时由 [AppBindings](../../commons/bindings/app_bindings.dart) 绑定或释放全局设置。首页、菜单、设置、布局首选项及世界时钟由同目录文件提供。
- [首页](./home_page.dart) 的 [Jobs 封装控件](../demos/Section@Jobs封装控件/README.md) 直接列出示例。[Flutter 专属 Demo](../demos/Section@Flutter专属Demo/README.md) 只列组名，点开后在二级列表中操作示例。轻点正文或箭头进入 Demo，长按正文打开操作菜单，长按箭头可在组内排序。最近使用按打开时间排列。
- [首页浮钟](./home_floating_controls.dart) 短按打开[世界时钟](./world_clock_page.dart)，页面标题居中。原地长按松手直接关闭，长按拖动后吸边。首页设置中的「悬浮时间按钮」可恢复显示。
- `catalog_repository.dart`、`demo_collections.dart` 和各 `*_catalog.dart` 登记示例入口、分组与搜索数据。目录自己的翻译放在 `*_strings.dart`。
- [离线授权练习](../demos/Section@微应用与容器技术学习/Demo@JobsRemoteKits远程协作/README.md)由 `data_parity_catalog.dart` 注册，使用 `jobs-remote-kits` 标识。
- [原生滚动教学目录](./native_scroll_teaching_catalog.dart)将 [8 个示例](../demos/Section@Flutter专属Demo/Section@原生滚动组件/README.md)归入「Flutter 专属 Demo」下的同一个子组。搜索 `UIScrollView` 可以定位到 `SingleChildScrollView`。
- `legacy_launch.dart`、`*_support.dart` 与 `micro_*.dart` 存放由本目录维护的兼容运行环境、容器或嵌入网页支持。
- 新增独立示例时，把 `main()`、页面实现、测试相关说明和示例专属资源放在 [demos](../demos/README.md) 对应文件夹，在这里登记入口。
- 跨页面共用的主题、配置与服务放在 [commons](../../commons/README.md)。iOS 原生宿主代码维护在 [iOS 工程](../../../ios/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>

