# [**Flutter**](https://flutter.dev/) App 骨架资产盘点

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、范围与证据口径](#scope)
- [二、骨架资产总表](#asset-map)
  - [2026-11-30 Swift UIKit 首页与平台目录回归](#jobs-toc-heading-4)
- [三、启动、导航、菜单与搜索](#navigation-assets)
  - [3.1、启动与独占页面](#jobs-toc-heading-6)
  - [3.2、右上菜单与搜索契约](#jobs-toc-heading-7)
  - [3.3、侧栏呈现矩阵](#jobs-toc-heading-8)
- [四、目录折叠、拖放、置顶与记忆](#layout-assets)
  - [4.1、当前布局模型](#jobs-toc-heading-10)
  - [4.2、需要保留的验收缺口](#jobs-toc-heading-11)
- [五、首页悬浮控件](#floating-assets)
  - [5.1、世界时钟与浮钟手势（2026-12-13 更新）](#world-clock-contract)
- [六、设置、十语言、主题与持久化键](#settings-assets)
  - [6.1、设置资产](#jobs-toc-heading-15)
  - [6.2、实际键与默认值](#jobs-toc-heading-16)
  - [6.3、公共 Demo 主题与业务动作入口](#demo-actions)
- [七、三份刷新资产来源核查](#refresh-assets)
  - [7.1、现有封装与当前新增适配的差别](#jobs-toc-heading-19)
  - [7.2、当前自适应控件的边界](#jobs-toc-heading-20)
- [八、API 回退与生命周期边界](#api-lifecycle)
- [九、验证记录与后续对齐清单](#validation)
  - [9.1、已完成的限定验证](#jobs-toc-heading-23)
  - [9.2、依据盘点继续处理的顺序](#jobs-toc-heading-24)
  - [9.3、依赖拉取与平台构建](#pub-build-checks)
  - [9.4、控件风格与主题配色](#platform-rendering)
  - [9.5、目录、文字识别与应用跳转](#demo-entries)
  - [9.6、联系人、消息与列表交互](#contact-and-message-checks)
- [十、中英混排核心与源码状态](#mixed-script-source-20261117)
- [十一、教学目录和导航当前状态](#teaching-home-20261121)
- [十二、主入口收口](#single-app-startup-20261121)
- [十三、主入口与系统栏的运行行为](#live-system-bars-20261122)
- [十四、应用间跳转](#inter-app-launch-20261123)
- [十五、网络图片透明占位](#network-image-placeholder-20261124)
- [十六、iOS WebSocket 双向通信](#ios-websocket-demo-20261125)
- [十七、头像与认证复用](#avatar-auth-demo-20261128)
- [媒体九宫格与朋友圈](#media-grid-and-moments)
- [十八、Material 与 Cupertino 双向 UI 自适应](#adaptive-ui-20261209)
- [十九、GetX 平台宿主与 iOS 通道互通](#platform-getx-and-native-channels)
- [二十、公共目录与启动职责](#common-and-bootstrap-20261210)
- [二十一、Demo 共用装饰、文字样式与源码排版](#demo-decorations-and-dart-layout-20261211)
- [二十二、Flutter 工具本地包](#jobs-flutter-utils-20261211)
- [二十三、Demo Section 目录与 Builder 教学](#demo-sections-and-builder-20261212)
- [二十四、Flutter 原生滚动组件](#native-scrolling)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：364（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> 盘点对象是主应用骨架，不是功能 Demo 数量。基线核对日期：2026-11-15；本次增量更新：2026-11-16；已提交源码参照 `HEAD ecea172`，当前工作区保留本轮未提交改动。先查清已有资产、实际入口与缺口，再决定补齐范围。

## 一、<span id="scope">范围与证据口径</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

本文将“原有基线”“当前实现”与“待验项目”分开。**源码存在、专项测试通过、实际设备交互通过是三个不同状态**；原生工程的对照结论见[统一对照表](./App骨架对照与补齐清单.md)所链接的四份原生盘点，不能用本文替代原生验收。本文所述骨架调整复用既有依赖，未修改SDK、原生第三方源码，也不包含提交或推送。

当前实测环境为 Flutter `3.50.0`、[**Dart**](https://dart.dev) `3.14.0`，引擎提交 `371f77202a73e8dff57a8b3bff75bca55c090aee`；[**FVM**](https://fvm.app) 绑定 `stable`。这里记录当次实际环境，不代表以后同一频道仍解析到相同版本。

- `FL-S01` 至 `FL-S15` 是骨架资产编号；原十四项编号保留，追加公共 Demo 动作入口；按启动、导航、菜单／搜索、侧栏、目录组织、悬浮、设置、刷新、数据与生命周期分类，与原生报告按同义类别比较。
- “原有”指 `HEAD ecea172` 已存在的实现；“当前新增／调整”指本轮工作区改动，不能反写成任务开始前已经具备的资产。
- 路径以本文所在目录为基准；链接指向当前工作树。入口定位以文件和符号为准，避免后续增删行造成行号失效。
- 不统计 `lib/pages/demos/` 子页、旧教学页与硬件实验页的功能覆盖；必要时仅说明它们调用哪个公共骨架接口。
- 未启动新的索引、安装依赖或升级 SDK。利用已有代码索引、当前源码、已提交版本差异及实际测试结果核查。

## 二、<span id="asset-map">骨架资产总表</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 当前目录存在全部基础承载层；原三UIKit工程的同义矩阵和新增SwiftUI骨架仍需按操作逐项验收，不能以“有 Widget”判定等价。

| 编号 | 骨架资产 | 原有基线 | 当前新增／调整 | 主要证据 |
| --- | --- | --- | --- | --- |
| FL-S01 | 启动与开屏 | 启动准备加载态和失败重试，就绪后进入 2 秒开屏，支持跳过或开始探索 | 启动阶段释放自身设置对象。开屏在栈顶时首页浮钟隐藏、停计时且不可命中，真正返回首页后恢复 | [主入口](../lib/main.dart)、[启动状态](../lib/app_bootstrap.dart)、[DemoSplash](../lib/pages/demo_hub/demo_hub_app.dart)、[开屏门禁测试](../test/splash_floating_gate_test.dart) |
| FL-S02 | 应用容器与导航 | iOS `GetCupertinoApp`、Android `GetMaterialApp`、全局 GetX 设置、单导航栈、独立预览壳 | 首页 `visit()` 统一维护独占页面活动状态。主题导航为目录 → 主题列表 → 子示例，按原栈返回。 | [DemoHubApp](../lib/pages/demo_hub/demo_hub_app.dart)、[首页](../lib/pages/demo_hub/home_page.dart)、[主题列表](../lib/pages/demo_hub/demo_collections.dart) |
| FL-S03 | 右上菜单与搜索 | 首页常驻搜索框；右上角齿轮直接进设置；搜索在首页状态内切换 | 圆形省略号触发搜索、全部收缩展开及设置。搜索为独立路由，命中子示例名称、关键词或源码时显示对应主题。结果标题和分组名称随输入高亮可见的匹配文字。 | [首页与搜索页](../lib/pages/demo_hub/home_page.dart)、[关键词高亮](../JobsByPubs/JobsDemoFoundationByPub/lib/src/search_highlight.dart)、[公共空态](../JobsByPubs/JobsDemoFoundationByPub/lib/src/empty_state.dart) |
| FL-S04 | 左侧菜单 | 左上按钮、边缘拖动、半宽／全宽覆盖、遮罩／返回关闭 | 独立增加 `overlay / push`，平移完整首页；宽度仍可半宽／全宽 | [JobsSideMenu](../JobsByPubs/JobsDemoFoundationByPub/lib/src/side_menu.dart) |
| FL-S05 | 分组组织 | 按注册分组展示标题与条目；分组不可折叠或移动 | Jobs 封装控件单列。Flutter 专属 Demo 的组头显示组数，点组名进入二级列表，其余组头显示条目数。支持单组或全部折展，长按普通组头可拖动排序。首页卡片圆角 14、水平 10／垂直 8、组文字 17／13、行文字 17／12、最小行高 56。功能 Demo 提供八个主题入口，子列表按登记顺序从 1 编号。 | [首页](../lib/pages/demo_hub/home_page.dart)、[HomeLayout](../lib/pages/demo_hub/home_layout.dart)、[主题列表与验收](./Demo源码目录整理.md#demo-collections-20261121) |
| FL-S06 | 行排序与置顶 | 收藏星标，不含实际置顶或拖动落点 | 长按右箭头可在组内拖动，长按正文可将条目置顶到 `@pinned` 或取消置顶回原组。布局记忆和服务端排序中的子示例 ID 对应主题行并去重。 | [HomeLayout](../lib/pages/demo_hub/home_layout.dart)、[entryTile](../lib/pages/demo_hub/home_page.dart) |
| FL-S07 | 收藏／最近／历史 | 收藏、本地最近 30 项、搜索历史 20 项；本地存储与偏好 PUT | 已移除侧栏收藏入口与行菜单收藏项。最近使用始终展开，按最近 ID 排列，已记录的子示例通过对应主题进入；重复主题合并。 | [首页与搜索页](../lib/pages/demo_hub/home_page.dart) |
| FL-S08 | 首页悬浮层 | 主首页没有用户所述四种悬浮控件 | 浮钟默认在导航栏下方靠左，「按」在左下，旋转计时在右下，调试入口默认隐藏。四项都能全屏拖动吸边，折展后按新安全区重排。独占页面、开屏及后台暂停并隐藏 | [实现](../lib/pages/demo_hub/home_floating_controls.dart) · [折展与生命周期验收](#floating-assets) · [开屏门禁测试](../test/splash_floating_gate_test.dart) |
| FL-S09 | 全局设置 | 跟随系统／白天／黑夜；十语言；侧栏宽度；独立预览设置面板 | 首页进入设置，设置页顶栏保留返回和标题；点主题行依次循环跟随系统 → 白天 → 黑夜 → 跟随系统，立即显示并保存当前模式。同页提供侧栏呈现、布局记忆／重置、时钟显隐、控件样式；刷新触觉／声音两个独立开关均默认开，本地持久化并纳入首页偏好 PUT 快照 | [JobsDemoSettings](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_app.dart)、[首页设置与快照](../lib/pages/demo_hub/home_page.dart)、[三宿主设置回归](../test/jobs_app_hosts_test.dart) |
| FL-S10 | 刷新控件 | 主首页使用 Material `RefreshIndicator`；Foundation边缘协议与JobsRefreshByPub分页封装各自存在 | 两包现共用 `JobsEdgeRefreshController`：横纵／两端／reverse与RTL、两角色成功时间、互斥／无更多／重试；横向自然换行＋按可用高整体缩放，不省略完整时间。升级30＋兼容16共46项通过，真实SDK冷包两端ready、释放与原菜单限定实触通过；真机音震另验，详见[刷新合同](#refresh-assets) | [边缘模型与视图](../JobsByPubs/JobsDemoFoundationByPub/lib/jobs_edge_refresh.dart)、[适配器](../JobsByPubs/JobsDemoFoundationByPub/lib/src/adaptive_refresh.dart)、[分页包](../JobsByPubs/JobsRefreshByPub/lib/JobsRefresh.dart) |
| FL-S11 | 目录 API 与回退 | 随包目录立即显示；GET 排序、PUT 偏好；900ms 超时；失败保留本地 | 布局快照与新开关接偏好 PUT；重载有请求代次及布局修订保护 | [CatalogRepository](../lib/pages/demo_hub/catalog_repository.dart)、[首页](../lib/pages/demo_hub/home_page.dart) |
| FL-S12 | 资源与生命周期 | 开屏 Timer 取消；搜索／菜单控制器释放；公共包自有设置释放保护 | 悬浮时钟、动画、音频与摇动监听的前后台／页面活动治理；世界页仅前台当前路由计时，恢复立即校时 | [悬浮层](../lib/pages/demo_hub/home_floating_controls.dart)、[世界页](../lib/pages/demo_hub/world_clock_page.dart)、[公共壳](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_app.dart) |
| FL-S13 | 源码定位与启动 | 原分离入口与实现、源码中间目录和旧转发目录增加定位层级 | 主应用由 `lib/main.dart` 启动。主题及各子示例在 `lib/pages/demos/` 下以 `Demo@名字` 定位，登记的 sourcePath／entryPath 按真实文件同步，独立调试使用对应的 main 和原工程依赖。 | [主入口](../lib/main.dart)、[登记与源定位](../lib/pages/demo_hub/legacy_catalog.dart)、[统一目录与验证](./Demo源码目录整理.md#demo-collections-20261121) |
| FL-S14 | 世界时钟与首页标识 | 无世界时钟骨架页；Flutter 首页仅主标题 | 时间按钮短按打开标题居中的世界时钟、原地长按关闭、长按移动拖动；当前时区与全球代表地区、日期星期和12／24小时开关；首页副标题项目来源；详见下文 | [模型](../lib/pages/demo_hub/world_clock.dart)、[页面](../lib/pages/demo_hub/world_clock_page.dart)、[十语](../lib/pages/demo_hub/world_clock_strings.dart)；源码／全仓／构建通过，限定实际导航及开关已验 |
| FL-S15 | 公共Demo动作入口 | 各页自行创建AppBar或嵌套容器，主题入口不统一 | 每个 Demo 显示一组公共动作，风格、说明及明暗可直接操作，业务菜单保留回调和禁用状态。嵌套应用与独立入口共用设置 | [公共导航](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_app_bar.dart) · [全目录回归](../test/demo_toolbar_coverage_test.dart) · [当前验证范围](#demo-platform-preview) |

### <span id="jobs-toc-heading-4" data-jobs-toc="v2">2026-11-30 Swift UIKit 首页与平台目录回归</span><!-- jobs-toc:heading-end -->

本轮首页以 Swift UIKit 为基准。Swift 注册表核对 144 个一级入口，114 个有独立 Flutter 入口映射。首组五项按原顺序展示。原有 426 个注册 ID 全部保留，含 37 个专题子项。旧三组主目录有 244 项，另有 145 项从原示例库或搜索进入。当前 iOS 注册 432 项、主目录可见 395 项，Android 注册 431 项、主目录可见 394 项，两端均有 279 项收在「Flutter 专属 Demo」。数量来自 Dart 历次运行态目录对比，具体页面验收另记。[目录及排序](../lib/pages/demo_hub/swift_catalog.dart) · [路由零丢失回归](../test/swift_demo_directory_test.dart)

| 资产 | 入口与行为 | 默认值、持久化与生命周期 | 实现、差异与验证 |
| --- | --- | --- | --- |
| 首页导航与功能菜单 | 标题前显示 Jobs 图标。右上锚定菜单提供搜索 Demo、全部展开／收缩和设置。既有界面示例从左侧仍可进入。 | 菜单默认收起，点外侧、返回或执行操作后收起。菜单与首页同路由，浮层只在首页有效。 | [首页](../lib/pages/demo_hub/home_page.dart) · [导航控件](../lib/pages/demo_hub/home_navigation.dart) |
| 分组、入口和定位 | 仍复用原 Demo，按 Swift 分组及组内登记顺序显示，组头显示圈号。Swift 控制器名和 Flutter 原名称均可用于搜索。 | 首次默认展开首组。保留旧收藏、最近使用和稳定 ID，废旧组名在恢复时过滤。已有排序按现行分组归并。 | [目录映射](../lib/pages/demo_hub/swift_catalog.dart) · [主目录](../lib/pages/demo_hub/hub_catalog.dart) |
| 轮播图 Section（2026-12-06） | 首页展开「轮播图」，直接打开[广告轮播组件](../lib/pages/demos/Section@轮播图/Demo@广告轮播组件/JobsBannerCarousel.dart)、[JobsBannerCarousel 用法](../lib/pages/demos/Section@轮播图/Demo@轮播封装用法/JobsBannerCarousel_demo.dart)、[滑块图片轮播](../lib/pages/demos/Section@轮播图/Demo@滑块图片轮播/CarouselSliderDemo.dart)、[卡片图片轮播](../lib/pages/demos/Section@轮播图/Demo@卡片图片轮播/CardSwiperDemo.dart)、[下拉头像为轮播图](../lib/pages/demos/Section@轮播图/Demo@头像历史/头像历史.dart)和[跑马灯文字](../lib/pages/demos/Section@轮播图/Demo@跑马灯文字/跑马灯文字.dart)。 | 默认折叠。组顺序、折叠和置顶经原首页布局记忆恢复。沿用各 Demo 的稳定 ID、最近使用、运行入口及页面生命周期。 | Flutter 首页把分散的轮播示例合并为同一个 Section。[主目录](../lib/pages/demo_hub/hub_catalog.dart) · [首页布局](../lib/pages/demo_hub/home_page.dart)。目录、首页与头像轮播 27 项专项测试通过，覆盖六项同组、开合态重启恢复及本地图片示例进入。改动文件静态分析与 Web 构建通过。Chrome 中点按展开，实屏确认六项同组显示。 |
| 三个悬浮控件 | 左上当前时间可短按进入世界时钟、原地长按关闭、长按拖动吸边。左下「按」短按切首尾，长按播放导火索。右下旋转计数可点按暂停和恢复。 | 当前时间显隐沿用设置，菜单打开时保留三个控件。离开首页或进入后台暂停，返回按已有生命周期恢复。 | [悬浮层](../lib/pages/demo_hub/home_floating_controls.dart) |
| 应用多开／会话隔离 | 原入口 `session-isolation` 增加按账号计数、独立 WebView 草稿、确认后清空当前账号。 | A 初始显示。A、B、C 的原文本键保留，计数按账号持久化，Web 框架内草稿存于本次页面。 | [多会话隔离](../lib/pages/demos/Section@微应用与容器技术学习/Demo@多会话隔离/session_isolation_demo.dart) |
| JobsRemoteKits | 首页微应用组末项，拒绝、允许 30 秒、画布定位、收回与停止 | 默认未共享，文档隐藏或离开页面清除授权，仅会话内存 | [页面与资源](../lib/pages/demos/Section@微应用与容器技术学习/Demo@JobsRemoteKits远程协作/README.md) · [应用声明](../pubspec.yaml)。2026-12-20 独立副本完成分析、47 项测试和网页构建，Chrome 实测拒绝、操作、撤权与停止。整宿主 WebAssembly 预检受第三方旧导入影响。原生与真机另验 |
| 按端数据库 | iOS 显示 Swift Core Data 用户 CRUD 与 SQLite。Android 展示 sqflite 系统 SQLite。鸿蒙入口以 ArkTS relationalStore 提供同一 CRUD 页面。 | SQLite 文件及旧记录继续沿用。Core Data 与 ArkTS 各用独立演示文件，空表启动，保存后恢复。 | [Flutter 数据库页](../lib/pages/demos/Section@数据库/Section@原生数据库/Demo@原生数据库/原生数据库.dart) · [Swift Core Data](../ios/Runner/DemoCoreDataChannel.swift) · [鸿蒙宿主](../Scripts/Tools/HarmonyHost/README.md) |
| [JobsMobileDB](<../lib/pages/demos/Section@数据库/Section@原生数据库/Demo@跨端数据库JobsMobileDB/jobs_mobile_db.dart>) | 首页数据库，默认 A。经[依赖清单](../pubspec.yaml)调用[本地包](../JobsByPubs/JobsMobileDBByPub/README.md)。原生侧应用支持目录、浏览器站点存储分别隔离账号，启动无写入。进入页面读状态，异步操作后释放原生缓冲区，销毁页面忽略迟到响应。 | 生成、待发重启、重复确认、分页、回滚、切号与重置。万条另开库。2026-12-15 [本地包构建和回归](./JobsMobileDB/Package.json)覆盖双端调试构建、网页打包与 919 项通过、2 项跳过。[浏览器实测](./JobsMobileDB/PackageBrowser.json)通过。迁移后双端交互、真机及鸿蒙待验。迁移前[苹果模拟器](./JobsMobileDB/Flutter-iOS.tsv)、[安卓模拟器](./JobsMobileDB/Flutter-Android.tsv)及[浏览器](./JobsMobileDB/Web.json)通过，[原构建记录](./JobsMobileDB/Build.json)单列。 |
| Flutter 主动调用原生 | Swift 的 Flutter 入口映射到此页面，从跨平台框架组或搜索打开。原有 iOS 宿主开启第二个 Flutter 引擎的演示归入 Flutter 专属分组。同一 Flutter 页面调用该端原生入口，并显示平台、实现语言、文本变换和 UTF-8 长度。 | 初始示例文本仅为页内状态。iOS 调 Swift，Android 可分别调用 Kotlin／Java，鸿蒙宿主调用 ArkTS。 | [Flutter 调用页](../lib/pages/demos/Section@3rd集成@区分设备条件编译/Demo@Flutter调用原生代码/Flutter调用原生代码.dart) · [鸿蒙宿主](../Scripts/Tools/HarmonyHost/README.md) |
| 新增独立子 Demo | 增加 Swift 对照的项目符号对齐、文字旋转、Toast 与外部 URL。 | 页面内状态随销毁释放。测试过的实际平台见本节记录。 | [逐组条目](../lib/pages/demo_hub/swift_catalog.dart) · [原生功能盘点](../docs/native_feature_inventory.json) |

Flutter 3.50.1 的 iOS Simulator Debug 与 Android Debug APK 从隔离副本构建通过。iOS 27.2 模拟器实看标题图标、分组、菜单和同时显示的三个浮控，实测 Flutter 调用 Swift 返回大写文本，以及 Core Data 新增、重载回读和删除。Android API 37 模拟器确认数据库分组展示 SQLite，分别从 Flutter 调用 Kotlin 和 Java 并看到两次独立回执。首页专项 33 项通过，目录与原生盘点专项通过，数据库通道夹具通过新增、更新、查询及删除。鸿蒙使用 Flutter for OpenHarmony `3.41.10-ohos-1.0.0` 与 DevEco CLI 6.1.1.280／API 24 编译独立 ArkTS 验收宿主并生成 arm64 Debug 未签名 HAP，确认含实际 ArkTS 模块、Flutter bundle 与引擎。当前可用鸿蒙 SDK 的 Dart 3.11.5 低于主 App 的 Dart 3.14 下限，完整 Flutter 工程的鸿蒙打包及设备运行待验。

独立 Flutter 页面尚缺 30 项。数据库中 FMDB、Realm、WCDB、ObjectBox 的引擎入口，以及 Core Text、部分系统权限演示、网络库专用示例、直播和部分 UIKit 动效仍有独立差异。已有组合页的对应操作继续沿用，能力覆盖和目标平台见[原生功能盘点](../docs/native_feature_inventory.json)。

## 三、<span id="navigation-assets">启动、导航、菜单与搜索</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">3.1、启动与独占页面 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- `main()` 先等待 `JobsDemoSettings.init()`，再 `runApp`；设置读取在首帧之前完成。
- `DemoSplash` 默认 `2s`，`leave()` 用 `leaving` 防重复跳转，取消 Timer 后执行 `pushReplacement`；开屏销毁也取消 Timer。
- 首页通过 `visit()` 进入搜索、设置、世界时钟、开屏演示或功能页。先关菜单并暂停悬浮层，再在目标路由上下文构建页面。退出动效完成后在 `finally` 恢复首页活动状态。
- 首页额外观察当前 `ModalRoute`；开屏演示及其上方覆盖路由存在时也保持浮控非活动，不依赖固定延迟。新增门禁用例实际覆盖开屏结束／路由返回后的恢复；对应新包真实触控另列。
- 搜索结果进入功能页使用搜索页自己的 `BuildContext` 推入导航栈；返回先回搜索，取消搜索才回原首页筛选上下文。
- 当前容器未建立多 Tab／多导航栈，也未统一处理外部深链、账户登录拦截或全局恢复导航栈；不能从功能子页的演示推断这些已成为骨架能力。

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">3.2、右上菜单与搜索契约 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 项目 | 当前可核验行为 | 默认／限制 |
| --- | --- | --- |
| 首页右按钮 | `PopupMenuButton`，`CupertinoIcons.ellipsis_circle`，尺寸 32；菜单位置 `under` | 是本轮调整；形态和条目顺序仍需按原生截图验收 |
| 搜索入口 | 首页「更多」中的「搜索Demo」和「既有界面示例」共用 `_DemoSearchPage` | 默认搜索词为空。「搜索Demo」显示历史或空态，「既有界面示例」显示其可浏览的条目 |
| 搜索范围 | 译后标题、原始标题、组名、tags、源码路径的本地大小写无关包含匹配 | 搜索全部随包注册项，不受首页最近使用筛选限制；没有服务端检索 API |
| 匹配高亮 | 结果采用目录行的标题和既有标签副标题。标题和标签中的字面匹配均以白字显示。有效白天主题用深黄色 `#927000`，黑夜用灰色 `#616161` | 分组名称仍用于检索。配色随有效主题更新，跟随系统沿用全局设置。高亮由当前页面查询生成，退出释放搜索控制器，沿用原搜索历史存储 |
| 历史 | 输入提交或打开结果时写入；最近在前、去重、上限 20；逐行用带读屏名称的图标删除。清空需确认，左为清空、右为取消 | 空输入展示历史。确认后保存空列表，取消保留原历史 |
| 搜索空态 | 无历史和无结果均使用公共空态；占满可用宽度，图标／标题／说明／操作共用水平中心轴；无结果可清空搜索，取消返回原首页 | 键盘挤压或内容超出高度时可滚动；重新加载当前仅请求目录排序，搜索列表仍是传入的本地注册项 |
| 目录行操作 | 长按正文打开底部菜单，可置顶或取消置顶、查看源码位置、复制独立运行命令 | 宽窄屏共用同一菜单。轻点正文或右箭头进入 Demo |

Flutter 的 [搜索历史](../lib/pages/demos/Section@实用UI@Sys/Demo@搜索历史/搜索历史.dart)、[区号](../lib/pages/demos/Section@实用工具集/Demo@国家地区区号/国家地区区号.dart)、[对象数据存储](../lib/pages/demos/Section@Flutter专属Demo/Section@网络与存储/Demo@对象数据存储/对象数据存储.dart)、[图标字体](../lib/pages/demos/Section@阿里巴巴矢量图标库/Demo@图标字体实验/图标字体实验.dart)、[蓝牙实验室](../lib/pages/demos/Section@系统能力与硬件通信/Demo@蓝牙实验室/蓝牙实验室.dart)、[代码变更审阅](../lib/pages/demos/Section@Flutter专属Demo/Section@产品工作流/Demo@代码变更审阅/代码变更审阅.dart)和[独立分页示例](<../JobsByPubs/JobsRefreshByPub/example/上拉加载&下拉刷新/Refresh.dart>)的可见搜索结果也复用同一渲染逻辑。各入口沿用原有过滤、提交及页面状态。

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">3.3、侧栏呈现矩阵 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 宽度 | 覆盖 `overlay` | 平移 `push` |
| --- | --- | --- |
| 半开 | 原有：菜单覆盖首页，首页保持原位 | 本轮：完整首页右移，菜单右边缘与首页左边缘同坐标 |
| 全开 | 原有：菜单覆盖整个视口 | 本轮：菜单占满视口，完整首页移到视口右侧 |

半开宽度为可用宽度 `0.5`，默认半开／平移（依据原生资产核查收口）；公共组件允许 `widthFactor` 在 `.35` 至 `.95` 范围。动效沿用 `260ms` 与 `easeOutCubic`。左侧 `24px` 边缘激发，遮罩点击、左拖、关闭按钮及系统返回收起。展开时首页语义／焦点排除，关闭时菜单语义／焦点排除；`ClipRect` 限制平移绘制范围。

当前侧栏保留“全部功能／最近使用”两种目录入口，以及设置和开屏演示；收藏入口已移除。置顶状态仍由首页布局管理。

## 四、<span id="layout-assets">目录折叠、拖放、置顶与记忆</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">4.1、当前布局模型 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

`HomeLayout` 保存稳定 ID，分别持有 `groups / entries / pinned / collapsed`；原始注册分组关系仍由本地条目决定，不因为拖动改变功能归属。

首页视觉依据 Swift UIKit 的 `RootFoldTableCell.swift` 实际参数：列表外侧16，卡片再留水平10／垂直8，圆角14；组头最小64、主副字17／13，内行最小56、主副字17／12，箭头与行内分隔形成层级，明暗底色分别为 `#F2F2F7 / #191B20`。`402`逻辑像素测试视口中卡片 `x=26 / width=350` 已按真实Widget几何断言，展开／收起均保留；这项证据不等于其它设备或本轮最新App截图已验。

- 全部功能目录中，组头点击切换收缩；右上菜单按当前可见组是否存在展开项，切换“全部收缩／全部展开”。最近使用不参加组折叠。
- 长按普通组头可在外层 `ReorderableListView` 调整分组顺序。长按条目右箭头可在内层列表拖动排序，最近使用不支持手工排序。
- 所有分组共用 [entryTile](../lib/pages/demo_hub/home_page.dart)，行尾只显示右箭头。长按正文打开操作菜单。各组保留原有标题和副标题显示规则、条目 ID 和布局记忆。此前没有 Swift 映射的条目会额外显示图钉、更多按钮和拖动柄，现已移除这三个控件。
- 新置顶条目插入 `pinned[0]`，顶部组强制位于所有普通组之前，同时展开顶部组。取消置顶仅移出 `pinned`，回原分组已有顺序位置。
- 拖动只作用于当前可见集合；模型合并时保留未出现在当前筛选中的 ID 相对位置。当前 `reorder()` 已先对完整目标顺序去重并补足可见 ID，避免不完整旧偏好造成重复或丢项。
- 普通组不能越过固定顶部组。顶部组自身不可移动，组内条目可排序。
- 记忆默认开启。关闭后本次布局继续有效，但移除 `hub.layout.*` 本地键；重启不恢复这份自定义布局。首次与恢复默认只展开首组；记忆已保存 `collapsed=[]` 时保持全部展开。
- 最近使用独立为 `@recent` 列表，始终展开；按 `hub.recent` 的最近 ID 顺序显示，不按原分组拆开，不将置顶项提前，也不受服务端目录排序影响。最近列表中的置顶操作仍修改全部功能目录的布局，最近列表顺序保持按打开时间。
- 普通目录、搜索结果和最近列表共用 `open()`：稳定 ID 前插去重、最多 30 项并本地保存及 PUT；启动恢复忽略不再注册的 ID。打开功能后返回原目录或搜索来源；最近为空时使用公共完整空态与重新加载，重新加载请求目录，不制造浏览记录。

**2026-12-13 首页目录验收**　[首页 Widget 测试](../test/demo_hub_test.dart)按登记清单逐行核对第 19～23 组的箭头，验证长按正文、长按箭头拖动及排序记忆。iOS 27.0 模拟器依次展开这五组，抽查可见行。拖动结果来自 Widget 测试。主工程 881 项通过、2 项按原配置跳过，自适应 UI、Demo 基础组件和交互几何三个本地包共 172 项通过。

按各包原锁文件补齐本地缺失的依赖缓存，依赖清单和锁文件均未修改。全仓静态分析 0 错误、0 警告。

### <span id="jobs-toc-heading-11" data-jobs-toc="v2">4.2、需要保留的验收缺口 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- **跨组拖动没有实现。** 当前是普通组排序、同组条目排序、置顶组三套局部顺序；不能宣传为把任意功能拖进其它组。
- **长组跨屏拖动需实测。** 内层列表不可滚动，外层才持有滚动控制器；条目拖到屏幕边缘时是否能带动外层自动滚动，尚无实际手势验收证据。
- 最近使用当前不提供手工拖排，原先写回 `recent` 的拖动路径已移除；以最近打开顺序为唯一排序依据。

来源中性迁移：119个功能目录去掉“旧例·”前缀，68项来源桶条目按显式稳定ID分入已有六组（基础31、数据16、交互9、媒体9、网络2、原生1），新增蒸馏三组保留；所有189个相关功能ID不变。`HomeLayout.restore` 仅从旧偏好的 `groups`／`collapsed` 过滤废组键 `原有功能`，保留其它功能组顺序、展开状态、条目顺序及置顶；当前读取只归一化内存，下次原有 `saveLayout` 正常写回，不主动清空布局或最近使用。目录迁移伴随三份生成part按原字节移动，未改生成内容。

源码定位、首页登记与独立运行都使用 `lib/pages/demos` 下的实际实现。运行目标在对应中文功能目录中，入口头注给出项目相对命令，main 位于导入／part 指令之后。辅助文件随对应功能维护，独立运行复用工程 pubspec、资源、公共辅助库与主题动作。拖动手势的自由／水平／垂直模式共享实现。历次源码入口拆合和本轮归并核查见[统一目录与验证](./Demo源码目录整理.md#single-demo-directory)。
- 置顶后自动滚到顶部；取消置顶回原组并展开。长列表中实际滚动与落点仍需按目标设备复核。
- **记忆与服务端排序有明确边界。** 当前先读取本地偏好，再请求服务；成功响应替换 `layout.entries` 的行排序，失败保留本地。组顺序、置顶与折叠不由 `api/demos` 返回。需要验收“有服务”与“无服务”两种重启结果，不能只测离线记忆。
- `restore()` 已对 `groups / entries / pinned` 去重；模型回归覆盖重复旧偏好与不完整旧顺序，不把损坏数据渲染成重复条目。

## 五、<span id="floating-assets">首页悬浮控件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 以下四项均为当前工作区新增骨架，原首页基线没有这些控件；专项 Widget 测试不等于实体手机传感器、音频和触觉已验证。

| 控件 | 默认与操作 | 状态／资源 |
| --- | --- | --- |
| 悬浮时间 | 蓝底，按字体、语言和缩放测量，左右 16、上下 10 留白及 2 像素字形余量，受安全区限制。默认显示，每秒刷新。轻点打开世界时钟，长按拖动后吸边，原地长按松手直接关闭 | [浮钟手势](../lib/pages/demo_hub/home_floating_controls.dart) 与[首页设置](../lib/pages/demo_hub/home_page.dart) 共用 `hub.showClock`。取消手势不改偏好。关闭后重启仍隐藏，在「设置 → 悬浮时间按钮」重新开启 |
| 左下“按” | 紫色 `50×50`；短按宿主列表顶／底切换、播放声音与轻触觉；长按放大到 `1.18`，显示 `1.2s` 导火索环进度 | 本地 `assets/Sounds/spin.mp3`；释放／取消归零，长按不会兼触发短按 |
| 右下旋转计时 | 橙色 `50×50`；默认旋转与秒数计时；点击同时暂停／继续；长按提示 | `Stopwatch` 表达活动经过时间；减少动态效果时停止旋转；非首页／后台暂停 |
| Bug 入口 | `50×50`，默认隐藏；控制器或 `shake` 事件恢复；长按隐藏；点击调试面板或宿主回调 | `assets/Images/JobsDebugPanelButton.png`，原生既有 Ant Design 资源；拖动位置在本次组件存活期间保留 |

**iPhone Duo 折展与旋转**　[首页](../lib/pages/demo_hub/home_page.dart)取当前平台实际使用的导航栏首选高度。[悬浮层](../lib/pages/demo_hub/home_floating_controls.dart)在导航栏下方测量浮钟，默认留出 8 个按比例尺换算的逻辑像素。旋转计时默认距安全区右侧 10、底部 8，同样按比例尺换算。点击暂停或长按提示不会改变位置。用户主动拖动仍可到达整个安全区，吸边后按可移动范围内的相对位置重排，保留所选边和角。位置只在首页实例存活时保留。

**2026-12-22 自动验证**　[正式入口](../test/jobs_app_hosts_test.dart)以 iOS 宿主在同一首页模拟暂停旋转、窄窗、宽窗、左右安全区互换、竖向展开和收窄。[拖动回归](../test/home_floating_controls_test.dart)检查拖回右下角后再展开。两项测试均先复现旧偏差，修复后通过。连同[安全区与子页面](../test/iphone_duo_layout_test.dart)、[目录](../test/demo_hub_test.dart)、[开屏](../test/splash_floating_gate_test.dart)和[世界时钟](../test/world_clock_test.dart)，六组共 68 项分批通过。四个改动文件通过 `dart analyze`。

**模拟器构建与实屏**　沿用工程的[方向声明](../ios/Runner/Info.plist)和[启动时的方向设置](../lib/app_bootstrap.dart)。独立副本使用原 `pubspec.lock`、Flutter 3.50.3 和本机已有依赖，构建 arm64 iOS 27.3 模拟器 Debug 包通过。副本中 EngageLab 由 SwiftPM 解析，原工程依赖文件未改动。iPhone Duo 模拟器闭合、半折、展开、转向和恢复展开的截图均已逐张核对。五种状态下首页导航完整，浮钟位于导航栏下方，右下旋转计时与左下「按」均在安全区内。真机待验。

此前固定 `166×66` 是历史实现，不能继续作为当前 Flutter 时钟尺寸合同。用户已确认同一自适应要求同步到 OC 新旧／Swift UIKit／SwiftUI；各端实现与最终构建／实际界面分别回填，不从 Flutter 结论外推。仅尺寸调整不新增偏好键，拖动位置仍不跨启动保存；世界页格式选择的新键另见下文。

### 5.1、<span id="world-clock-contract">世界时钟与浮钟手势（2026-12-13 更新）</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 适用 Flutter、OC 两工程、Swift UIKit、SwiftUI；SwiftUI 核查缺首页悬浮时间后须补齐。需求状态为用户已确认，本次按先登记、再实现、再验收执行；以下保留需求合同，当前源码及验证状态另列。
- 首页悬浮时间默认显示，按实际文字、语言、字号和安全区测量并留内边距。短按进入「世界时钟」，返回原首页及原布局。长按拖动后释放吸边，不触发短按。原地长按松手直接关闭浮钟，无确认弹窗。[世界时钟页面](../lib/pages/demo_hub/world_clock_page.dart)的标题按页面中线居中，左侧保留返回按钮。
- 手指轻微抖动仍按原地长按处理。移动超过设备触摸阈值后只拖动，即使回到起点也不关闭。手势被取消时不发起隐藏。隐藏仅关闭浮钟，旋转计时、首尾跳转和调试按钮沿用各自的行为。摇动只恢复调试按钮。
- 当前设备时区单列置顶，显示系统提供的时区名称／标识、UTC 偏移、当地完整日期、星期和默认24小时制时分秒；12小时制由下述开关切换。其余时区以同一瞬间的有效 UTC 偏移分组，每个偏移选一处知名城市或地区代表，巴黎、纽约优先；包含30／45分钟偏移，不用24个整数时区代替全量实际偏移，不重复罗列 IANA 别名。
- 使用 IANA／系统时区规则随日期计算夏令时；偏移、日期、星期都按该地区当地时间计算。每秒读取当前绝对时间后转换，不累加秒数；跨午夜、夏令时和系统时区变化后重算。该页是设备时间的本地派生展示，不伪造远程授时成功。
- 仅页面可见且 App 在前台时计时；后台、被其它页面覆盖或退出后停止，恢复时立即刷新。十语言与三主题沿用骨架设置；窄屏与大字可滚动；异常／空数据沿用完整空态与重载。
- 这是骨架路由，不加入 Demo 注册列表、不增加条目数、不写 Demo 最近记录。首页主标题五端统一“功能实验室”；原生保留项目来源副标题，Flutter 补 `JobsFlutterBaseConfigDemo`。
- 追加确认：世界页用“12小时制”开关切换并立即刷新全部时区行，关为默认24小时，开为12小时并明确显示大写 AM／PM；午夜为12 AM、中午为12 PM。世界页单独持久化该选择，首页浮钟保持原24小时；切换保持当前页面及滚动位置，Flutter 同步发送骨架偏好 PUT，离线保留本地选择。
- 验收分别记录时区覆盖／去重、纽约和巴黎冬夏令时、30／45分钟、跨日期星期、短按导航／长按拖动互斥、前后台计时和返回恢复、十语三主题与安全区尺寸；构建通过不能替代实际界面验收。

当前实现：既有 `timezone` 全量IANA数据按同一瞬间重算全球偏移，范围−12至+14；稀有偏移使用当地实际地区，`Australia/Lord_Howe` 覆盖季节性+10:30。当前设备区通过 `DateTime.toLocal()` 展示系统区名及偏移，不将CST等缩写猜成唯一IANA标识。世界页普通路由前台可见才计时；藏文日期用本地公历字段／星期，九语使用Intl；异常完整空态可重载。`hub.worldClock12Hour` 与宿主PUT已接通，读取完成前用户已操作时不以迟到旧偏好覆盖选择。默认24小时，12小时统一大写AM／PM。

**2026-12-13 浮钟验收**　[首页](../test/demo_hub_test.dart)、[悬浮控件](../test/home_floating_controls_test.dart)、[世界时钟](../test/world_clock_test.dart)及[开屏](../test/splash_floating_gate_test.dart)共 44 项通过。标题测试带返回按钮，直接比较标题与导航栏的水平中点。轻微抖动、取消和拖回起点由 Widget 测试覆盖。全量测试 884 项通过、2 项按需截图测试跳过，静态分析 0 错误、0 警告、169 条提示。

iPhone 18 Pro 模拟器（iOS 27.0）使用本轮 Debug 构建，安装包内核摘要前缀为 `632b1ec5bc0d`。实测原地长按直接关闭，另外两个按钮保留。重启仍隐藏，设置开关为关。开启后回到首页，短按进入世界时钟，标题位于页面正中。真机及其他操作系统仍待实测。

四种控件都可在安全区域内全屏拖动，释放吸附距离最近的左／右／上／下边缘；时间按钮需先长按，另外三项沿用普通拖动。隐藏用保留状态方式，界面每秒刷新或短暂离开首页不会重建拖动位置；**拖动位置当前不写入永久偏好，重启会回初始位置**。

摇动监听单独使用 `shake.start / shake.stop`，不借用通用运动 Demo 的通道；串行派发避免快速切页时出现迟到的 start。当前 Widget 测试使用 mock 平台消息，真实 [**iOS**](https://developer.apple.com/ios/)／[**Android**](https://developer.android.com/) 加速度计、摇动阈值与音量设备仍需真机验收。

主设置已接入 `HomeFloatingController.showDebugEntry()`：点击“调试工具”恢复入口并返回首页，供无传感器的桌面／Web 与模拟器使用；摇动监听与通用 motion Demo 独立。

## 六、<span id="settings-assets">设置、十语言、主题与持久化键</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-15" data-jobs-toc="v2">6.1、设置资产 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- `AppSettingsController` 通过 GetX 响应 `JobsDemoSettings`，由 `JobsDemoScope` 把同一份设置传给现有页面和独立预览。根 App 销毁时注销控制器和设置监听。
- 主设置从首页右上菜单或侧栏进入，Material、Cupertino、GetX 三个宿主共用同一设置页。顶栏显示返回和标题，右侧为空。主题行显示当前模式，每次点击切到下一项，黑夜之后回到跟随系统，全程在当前页完成。默认跟随系统，已打开页面随设置刷新；开启跟随系统后响应设备外观变化。公共主题使用语义 `ColorScheme`，同时提供藏文字体回退资源。
- 十语为简体中文／繁体中文／藏文／英文／日文／法文／西班牙文／德文／俄文／韩文；默认简体中文。系统控件没有藏语本地化时使用英语回退，不等于系统控件已有完整藏文译本。
- 主设置页面嵌入 `JobsDemoSettingsPanel`；新增 `JobsControlStyleSettings` 统一提供“全局控件样式 → 下拉刷新 → Flutter 默认／Jobs 封装”。选项切换立即传播，并保存枚举名。
- 同一区域提供“刷新触觉／刷新声音”两个独立开关，均默认开启、立即生效；它们只控制公共刷新反馈，不改变请求是否执行，也不接管首页其它悬浮控件的音效。
- 首页新增文案在 `home_strings.dart`、悬浮文案在 `home_floating_strings.dart`、世界页文案与代表城市在 `world_clock_strings.dart`；公共刷新阶段、结果及时间记录在 Foundation `refresh_strings.dart`，由公共词库注册。每条均十列，术语译法仍需母语人员校对。
- 2026-11-24 [三宿主设置 Widget 测试](../test/jobs_app_hosts_test.dart)与[首页回归](../test/demo_hub_test.dart)合计 21 项通过。设置用例覆盖从首页进入、顶栏右侧无动作、三态单击循环、当前页保持打开、偏好键写入、跟随系统外观和返回首页。[启动测试](../test/app_startup_test.dart)另有 8 项通过，覆盖模拟偏好存储的恢复、旧键迁移和无效值回退，并经生产 `main()` 验证首页实际主题。Flutter 3.50.0 隔离 Web Release 构建通过，`main.dart.js` 的 SHA-256 为 `f93f04c85a4acabd1158a24fc08e784d8e6bea9fd662bc6f3be4eed1d0db6064`。Web 成品启动和交互、设备冷启动及实屏验证待补。

### <span id="jobs-toc-heading-16" data-jobs-toc="v2">6.2、实际键与默认值 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 存储键 | 内容／默认 | 写入与恢复 |
| --- | --- | --- |
| `jobs_demo_theme` | `ThemeMode` 索引；`system` | 公共设置本地保存与恢复 |
| `jobs_demo_locale` | 语言标签；`zh` | 公共设置本地保存与恢复；无效值回简体中文 |
| `jobs_demo_refresh_style` | `flutter / jobs`；`flutter` | 当前新增；非法枚举名回 `flutter` |
| `jobs_demo_refresh_haptics` | 公共刷新触觉；`true` | `JobsDemoSettings` 本地保存与恢复；首页快照转发 `refreshHaptics` PUT |
| `jobs_demo_refresh_sound` | 公共刷新声音；`true` | `JobsDemoSettings` 本地保存与恢复；首页快照转发 `refreshSound` PUT；关闭立即停止正在播放的提示音 |
| `jobs_refresh.<historyKey>.refresh / .load` | 上次成功刷新／加载的本地毫秒时间；首次无记录 | 各角色成功后独立写入；失败／取消／销毁后的迟到回调不推进。未传historyKey只保留当前实例记录；首页按 `demo-hub.<filter.name>` 隔离 |
| `hub.favorites` | 原有收藏 ID 列表；原默认空 | 当前收藏入口与动作已移除；遗留键不主动删除，也不再读取、写入或 PUT `favorites` |
| `hub.recent` | 最近 ID，最多 30；空 | 普通目录／搜索／最近列表打开功能统一前插去重，本地与 PUT；启动恢复忽略未注册 ID；顺序不受布局记忆开关影响 |
| `hub.history` | 查询词，最多 20；空 | 提交／打开结果时前插去重，本地与 PUT |
| `hub.fullMenu` | 全宽开关；`false` | 本地与 PUT |
| `hub.pushMenu` | 平移开关；`true` | 当前新增；本地与 PUT |
| `hub.showClock` | 时间按钮，默认 `true` | 长按关闭与设置开关使用同一布尔偏好，写入本地并发送 `showClock` PUT。临时离开首页不会改写偏好 |
| `hub.worldClock12Hour` | 世界时钟12小时制；`false`表示24小时 | 世界页本地保存，首页宿主转发 `worldClock12Hour` PUT；切换立即刷新，首页浮钟格式不变 |
| `hub.rememberLayout` | 布局记忆；`true` | 当前新增；本地与 PUT |
| `hub.layout.groups / entries / pinned / collapsed` | 四份布局；无偏好默认原注册顺序、无置顶、只展开首组；已存空collapsed表示全部展开 | 当前新增；记忆开启才本地保存，关闭移除；同时 PUT `layout` 快照 |

**设置写入：**首页监听统一 `JobsDemoSettings` 的主题、语言、刷新样式及刷新音震开关，按变化字段转发偏好 PUT；离线仍保留本地状态。成功时间是刷新组件自身的本地记录，不冒充服务器授时或偏好同步。公共设置面板可独立预览，服务转发由主应用宿主负责。

### 6.3、<span id="demo-actions">公共 Demo 主题与业务动作入口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以下为早期验收记录，当前入口见[平台风格与公共操作](#demo-platform-preview)。`JobsDemoAppBar / JobsDemoActions / JobsDemoActionHost` 在保留原导航配置的同时统一右上入口。没有业务动作时直接显示主题按钮；已有清空、重试、撤销、播放等动作时收进唯一菜单，主题项排首位，原有回调、禁用状态与泛型菜单值保持。标题和图标按当前实际明暗显示“切换到黑夜／切换到白天”，点击通过既有 `JobsDemoSettings.setThemeMode()` 保存；“跟随系统”仍由完整设置面板选择，不新增另一份主题偏好。

嵌套 MaterialApp／CupertinoApp／GetX 容器绑定同一设置；已有捕获壳或工厂工具栏时，内层把业务动作交给外壳而不再叠放按钮。注册随路由更新、销毁移除；同页弹出菜单暂时覆盖路由时保留已注册动作，避免菜单销毁后丢失回调。主目录push、兼容入口与实际源码头部main均复用这一公共层，第三方或所有权不明源码不直接迁改。

2026-11-16实际目录300个builder逐项进入并操作主题，验证每页唯一入口及实际Material工具栏／Cupertino页面brightness，1个测试用例内覆盖300项，140秒通过；另保留299个旧ID快照并核查唯一性／完整集合，新增OCR的业务识别不在此验收范围。公共API6项、源码main2项、首页几何1项及旧业务菜单80＋85项回归分别通过，不能合并宣称成同一全仓轮次。

## 七、<span id="refresh-assets">三份刷新资产来源核查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-19" data-jobs-toc="v2">7.1、现有封装与当前新增适配的差别 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 资产 | 原有内容与真实实现 | 当前状态 |
| --- | --- | --- |
| [JobsRefreshByPub／JobsRefresh.dart](../JobsByPubs/JobsRefreshByPub/lib/JobsRefresh.dart) | 既有导出分页控制器与列表；此前内部使用Material刷新 | 当前增加对Foundation的本地包依赖，仍保留分页入口，但复用同一边缘状态机、指示器、时间记录和反馈，不再维持互相独立的刷新实现 |
| [JobsRefreshLoadList](../JobsByPubs/JobsRefreshByPub/lib/src/jobs_refresh_load_list.dart) | 分页数据、触底加载、分隔、斑马纹、空态与尾部 | 当前经 `JobsAdaptiveRefresh` 接线；横纵、reverse、手动刷新／加载及触底加载共用互斥控制器；失败不提交页码或清空成功数据，销毁忽略迟到响应 |
| [Foundation／JobsEdgeRefresh](../JobsByPubs/JobsDemoFoundationByPub/lib/jobs_edge_refresh.dart) | 原有横／纵、首／尾边缘协议；阈值默认 `64` | 当前统一idle／pulling／ready／running／finishing，结果区分成功／失败／无更多；按实际AxisDirection处理reverse／RTL，提供分别成功时间、可重试与反馈事件 |
| [Foundation／JobsAdaptiveRefresh](../JobsByPubs/JobsDemoFoundationByPub/lib/src/adaptive_refresh.dart) | 全局默认Material／Jobs双球样式选择入口 | 当前接 `axis / onLoadMore / historyKey / controller / hasMore / reverseRoles / indicatorBuilder`；横向及反向角色使用边缘实现，普通纵向默认保留Material头部；两分支共用有界物理与状态模型 |
| [Foundation／JobsRefreshScrollPhysics](../JobsByPubs/JobsDemoFoundationByPub/lib/src/adaptive_refresh.dart) | `BouncingScrollPhysics` 的阻尼与弹簧回弹，最大越界120逻辑像素；配合始终可滚动，使短列表同样能跟手下拉 | 默认接入首页与普通刷新适配；专门教学页显式指定的物理保持自身语义。本批源码／验证状态见[限定验证](#validation) |

来源结论仍保留：旧 `JobsRefresh.dart` 只作为导出入口，不能以包名推断原先自带双球或七种动画。当前实现将原来分离的分页包接入Foundation；全局样式由Foundation负责，分页状态由JobsRefreshByPub负责，不复制来源不明的MJRefresh音频或其它资源。跨端参考、合同和本轮范围见[刷新交互与Demo公共入口资产盘点](./刷新交互与Demo公共入口资产盘点.md)。

### <span id="jobs-toc-heading-20" data-jobs-toc="v2">7.2、当前自适应控件的边界 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- API 保留 `JobsAdaptiveRefresh(onRefresh:, child:)` 并追加轴、加载、历史键、外借控制器及角色映射；默认纵向／leading刷新，trailing仅在提供加载回调时启用；没有scope仍按默认样式。借用controller不由控件dispose。
- 首页列表与公共适配器使用 `JobsRefreshScrollPhysics`，在两种刷新样式下都让列表随手势移动、逐渐增加阻尼，并将越界位移限制在最大120逻辑像素；松手后弹簧回到边界，短列表同样可下拉。Material 默认刷新圈和 Jobs 双球／阶段文案均保留。
- Jobs分支支持横向或纵向两端，由实际 `AxisDirection` 决定屏幕对应边，覆盖reverse与RTL；`reverseRoles`可互换刷新／加载角色。只接收当前轴、depth为0的通知，垂直嵌套横向列表不误触外层；阈值未满释放取消，阈值达到并松手才执行，刷新与加载互斥。
- 指示区分别显示“上次刷新／上次加载”成功时间，首次明确无记录；持久键与角色分离，失败不推进，错误可重试；无更多只阻止继续加载，成功刷新能重置分页状态。请求成功才提交页码和数据，过期或销毁后的响应不改界面。
- 执行时为内容保留纵向76／横向112逻辑像素的指示区，随字号测量、上限120；适配器及分页包完成态保留350ms，再以250ms收回。底层控制器默认完成停留为0，可由调用方配置。物理越界上限仍为120，不把指示区大小误当触发阈值。
- 横向达到阈值后的指示内容按实际已腾出宽度布局，不再在约84区固定112；状态与完整历史自然换行组成整体，以 `FittedBox.scaleDown` 按剩余高度收敛，不用横向ellipsis截掉时分秒。纵向保留原2／3行及Flexible语义，阈值以下仍逐渐揭示。8种真实有限拖动场景使用120高视口与28图标，在ready持有、继续300ms及release运行态逐字验证HH:mm:ss的selection box非空、本地高度不越界及变换后位于ClipRect内。最终真实SDK冷包在约87／79pt两端ready持有时已实看完整状态与时间；限定简中浅色模拟器场景，不外推全语言／RTL／设备矩阵。
- 有效手动开始、成功、失败各派发一次音震反馈，自动初载安静；两个全局开关独立控制，全部关闭时连替代 `onFeedback` sink也不派发。后台、被覆盖路由或销毁不播放且不补放，关闭声音立即stop；平台通道或音频设备失败不影响请求与视觉状态。
- 声音来自包内三份Jobs原创16-bit／22050Hz单声道WAV，分别为 `refresh_started.wav / refresh_succeeded.wav / refresh_failed.wav`；`AssetSource`配合包资源前缀、音量0.3，iOS为ambient并允许混音。当前缓存的Darwin音频插件不支持BytesSource，已使用受支持的本地资源URL，不沿用早期字节播放方案。WAV波形和真实触觉平台通道调用已有专项验证，模拟器不代表真机听感或手感通过。
- 复用 `GlobalKey` 子树在两种实现切换时保持列表状态与滚动位置；缩短动态效果时双球保持静态拉动进度。
- 当前主首页已经调用该适配。若其它页面继续直接调用 `RefreshIndicator` 或自有第三方组件，设置不会自动改变它们；专门教学某实现的示例也不能用全局替换破坏教学内容。
- 当前 `JobsRefreshByPub` 正向依赖Foundation，Foundation不依赖分页包；复用既有audioplayers依赖，未改第三方插件源码。其它教学页显式使用的专门控件仍保留自身教学语义。

2026-11-16用户确认的跟手合同取代此前“目录固定不动”的处理：旧 `AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics())` 策略标为 superseded。旧批连续下拉1200px的固定位置断言只保留历史来源，不能证明当前跟手、限幅或回弹已验收。后续音震／成功时间升级增加上表所列偏好和历史键，但不改变刷新样式默认值或布局记忆生命周期；分组头移除按钮后，重排仍由原拖动／记忆逻辑承担。

## 八、<span id="api-lifecycle">API 回退与生命周期边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 位置 | 已有／当前行为 | 限制或待验 |
| --- | --- | --- |
| 首屏目录 | 本地构造完整注册目录，当前先加载本地偏好再 GET `api/demos`；成功只排序认识的 ID | 不远程构造任意页面；服务成功不会删掉本地未返回条目 |
| 网络边界 | 基址来自 `DEMO_API_BASE`，默认 `http://localhost:8080/`；900ms 可配置超时；非 200／解析失败返回空结果 | 项目不包含该后台；手机 localhost 是手机自身，不能据本地预览宣称服务部署完成 |
| 偏好 PUT | `api/demo-preferences/{key}`，请求体 `{"value":...}`；离线保留本地效果，下次写仍请求 | 无服务偏好读取 API、无失败队列补发、无 PUT 结果合并；全局设置宿主转发见[存储表](#settings-assets) |
| 重载竞争 | 请求代次忽略旧 GET；布局修订改变时忽略发起于旧布局的响应 | 当前并非用户布局与服务排序的完整版本合并协议 |
| 路由离开 | `visit()` 关闭侧栏、暂停首页浮控；返回恢复 | 程序其它路径直接推路由是否也维护活动状态，需要继续排查实际入口 |
| 悬浮资源 | 非 resumed 或非活动首页时隐藏并停 Timer／Stopwatch／旋转／导火索／摇动；销毁取消监听与释放音频 | 不持久化控件位置；真实摇动、音频和触觉待设备验收 |
| 公共设置释放 | 自有设置被独立壳销毁后，迟到的 SharedPreferences 初始化不会通知已销毁对象 | 借用 settings 由调用方管理，主 App 当前不自行 dispose 外部传入对象 |

用户报告的 `Reported frame time is older than the last one; clamping` 属于本任务另一路排查。候选帧调度实验未取得有效 A/B 证据，已从生产源码与测试移除，仅以文本附件保留；主入口仍调用标准 `WidgetsFlutterBinding.ensureInitialized()`。完整来源、已证实机制与未验证结论见[专项排查](./Flutter-iOS帧时间错误排查.md)，不能宣称日志已解决。

## 九、<span id="validation">验证记录与后续对齐清单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-23" data-jobs-toc="v2">9.1、已完成的限定验证 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

下表按代码批次保留证据；2026-11-16各阶段分别记账，其它行保留各自当时范围，不自动覆盖当前滚动物理或源码入口。

**当前升级快照（2026-11-16）：**横向补丁前冻结主工程701＋Foundation25＝726项通过、1项既有skip、0失败（约188.1秒），分析0error／0warning／682info；300个builder在1case内全验。该阶段guarded OCR包构建通过（Pod187.3／Xcode230.8秒），A3前包4项功能通过但截图暴露84区固定112裁字；首宽度包构建通过（Pod11.9／Xcode129.1秒），实际1case／0失败／64.863秒仍在75pt trailing缺时间，保留失败。第二轮自然排字／整体缩放／无ellipsis经严格字形红→绿，刷新30＋旧组合6＋适配10＝46项通过、0失败，分析0error／0warning／8info。最终真实OCR SDK主包已冷编、核Kernel／源SHA／Rust符号bundle／三WAV并冻结，无热注入、不用guarded。该新包A3模拟器真实触点1case／0失败／62.438秒，约87pt leading与79pt trailing的ready状态、完整HH:mm:ss均实看通过，2刷新／2加载、原菜单清空回调及默认恢复通过；冷启留新包首页。726全仓、46定向及这1case分别记账，不外推全部语言／RTL／设备或真机音震；更早662项／51.5秒继续保留历史。

| 范围 | 证据 | 实际结论 |
| --- | --- | --- |
| 侧栏公共组件首批 | [side_menu_test.dart](../JobsByPubs/JobsDemoFoundationByPub/test/side_menu_test.dart) | 当批9项通过：原覆盖行为、边缘手势、短拖、遮罩／返回、禁用、半／全宽 push 边界连续与整页尺寸保持 |
| 全局刷新首批 | [adaptive_refresh_test.dart](../JobsByPubs/JobsDemoFoundationByPub/test/adaptive_refresh_test.dart) | 当批6项通过：设置跨实例恢复、非法值回退、实际实现切换且保留滚动、两种物理短列表、去重／顶部限定、十语完整性；不代替下述跟手刷新阶段与最终验证 |
| 既有相关回归 | `legacy_extra_combinations_test.dart`、`ui_parity_test.dart`、`ui_parity_details_test.dart`、`settings_initialization_lifecycle_test.dart` | 本轮一次 102 项通过；覆盖原横纵边缘请求、UI主题／大字适配、初始化释放等，不计为 102 项骨架独立功能 |
| 悬浮层首批专项 | [home_floating_controls_test.dart](../test/home_floating_controls_test.dart) | 当批代理报告6项通过：拖动吸边、时钟隐藏、长按吞短按、旋转／后台、Bug消息恢复、十语；旧时钟长按隐藏语义已由世界页需求替代；平台通道为mock，当前8项另列 |
| 静态检查 | 公共变更文件限定 `flutter analyze --no-pub --no-fatal-infos` | 检查时无 error／warning，保留 SDK 导入弃用 info；末次距离类型修复已重新编译运行公共 15 项测试 |
| 首页综合回归 | [demo_hub_test.dart](../test/demo_hub_test.dart) | 此前骨架批次全仓 556 项通过，包含独占搜索、置顶、真实组拖动、记忆开关重启、设置 PUT、布局损坏保护与悬浮层专项；公共包另有 15 项通过，共 571 项，不覆盖下述本批调整 |
| 搜索空态居中增量 | [demo_hub_test.dart](../test/demo_hub_test.dart) | 本批首页 8 项回归通过；其中几何断言覆盖 `402×874＋键盘320`、`874×402＋键盘180＋文字1.6倍` 两种布局下的无历史／无结果空态：宽度等于可用页面宽，图标／标题／说明／操作按钮与页面中心轴一致，高度不足可滚到重新加载；不外推为本批重新全跑全仓或实体画面验收 |
| 2026-11-24 搜索匹配高亮 | [目录](../test/demo_hub_test.dart)、[区号](../test/ui_parity_test.dart)、[文件审阅](../test/workflow_curated_test.dart) | 三组共 111 项通过，独立分页示例另验重叠命中。覆盖标题同词两处、中文分组、大小写、清空、已打开搜索页随手动和系统主题刷新、区号和文件路径。白字对深黄色和灰色的对比度分别为 4.63:1 和 6.19:1。定向分析无错误或警告。Web release JavaScript 构建通过，Chrome 在 `402×874` 视口实际搜索后，切换系统外观并核对两处命中的前景和背景像素。iOS 与 Android 真机交互待验。 |
| 2026-11-15最近使用／收藏移除／下拉边界旧批 | [demo_hub_test.dart](../test/demo_hub_test.dart)、[legacy_extra_combinations_test.dart](../test/legacy_extra_combinations_test.dart)、[adaptive_refresh_test.dart](../JobsByPubs/JobsDemoFoundationByPub/test/adaptive_refresh_test.dart) | 首页10项＋既有边缘组合6项、公共组件15项通过，共限定31项；连续下拉1200px断言当时iOS Material／Jobs目录固定不动，该物理策略已superseded；搜索打开后最近记录去重与重启、收藏入口／菜单项移除结果保留，不外推当前跟手或全仓重新验收 |
| 2026-11-15旧批 iOS 构建与启动 | 主入口 iOS Simulator debug | 构建通过（276.6秒），新版重新安装启动后已观察到首页；重连后AX确认侧栏无收藏、最近空态与重新加载、行菜单仅源码位置／复制运行命令。真实长下拉仍未验：多次输入返回 `noWindowsAvailable`，一次坐标动作返回成功但无法确认落到手机内容，不计为通过；不作为当前滚动物理的构建结果 |
| 2026-11-16跟手刷新与组头简化阶段 | 首页、公共刷新与其限定测试 | 首页10项＋既有边缘组合6项、公共组件19项，共35项通过；4文件限定分析无error／warning，8项info；iOS Simulator debug阶段构建通过（87.1秒）。组头无移动菜单、保留拖动；Material／Jobs列表跟手、最大120逻辑像素越界及松手回弹，拖动与惯性阶段均有限幅。当阶段尚未实触，后续补验见最终记录；随后追加功能语义与源码头部入口迁移，须另验最终包，不能沿用这35项或87.1秒阶段包。上方31项及276.6秒保留为旧物理策略历史批次 |
| 2026-11-16功能语义与源码头部迁移阶段 | 目录、catalog、实际main与兼容入口；[本轮验收记录](./验收记录/2026-11-16.json) | 源码与路径核查已落地，189 ID不变；300主／独立运行文件与175兼容入口分列，原main初始化语义、三份生成part保持。胶囊实际源码iOS目标构建49.0秒通过，安装启动后真实点击“7日内”使内容由1切到3；胶囊与拖动main专项2项通过。阶段中待补的全仓／整包已由下一行完成，不从胶囊实测外推其它独立目标全部实测 |
| 2026-11-16最终追加批次 | 全仓 `flutter test --no-pub`、`dart analyze lib test`、主入口iOS debug；[当前验收记录](./验收记录/2026-11-16.json) | 最终全仓662项通过、1项既有截图测试默认跳过；分析0error／0warning、619info；iOS Simulator debug构建51.5秒通过并重新安装启动。包含命名／源码头部入口、自适应浮钟、世界时钟与12h开关；悬浮专项8项含80布局组合，世界页6项覆盖DST／跨日星期／十语明暗大字／生命周期／格式记忆与滚动保留 |
| 最终包限定实际界面 | iPhone18Pro／iOS27.2，Device Hub AX与截图 | 首页“功能实验室＋来源副标题”、窄化浮钟实看；短按push世界页，本地区及跨日代表的UTC偏移／日期星期显示；开12h立即显示PM、返回重进保持开启、关闭恢复24h、返回保留首页与299项数量已验。随后原生触控验证补齐如下；完整语言主题画面与真机仍待验 |
| 最终包原生触控：浮钟与世界页 | 原应用未加探针，原生UI测试1项、0失败、14.506秒；[验收明细](./验收记录/2026-11-16.json) | 三次长按拖至右侧／底部／导航栏区域不误push；导航栏区域短按仍能打开世界页；12／24小时实际开关、返回位置与计时更新后位置保持，共7类有效动作；不把自动化断言数写成测试数 |
| 最终包原生触控：长拉与松手 | 同一默认Material样式，两次实际长拉持有／释放测试各1项、0失败，15.520秒与42.226秒；录像末帧逐张实看 | 自动断言对象为首个Demo行“侧滑菜单”的释放归位，未误称组头断言；录像显示收起组头在持有1.2秒时随列表下移约74逻辑像素，释放后归位，无原图大段空白。Jobs样式限幅／回弹由Widget覆盖，未另做实际触控 |
| 2026-11-16刷新升级专项 | [jobs_refresh_upgrade_test.dart](../test/jobs_refresh_upgrade_test.dart)、既有边缘组合及公共适配测试 | 新29项通过：横纵×reverse×RTL×两端共16实际手势组合、短列表／嵌套过滤／保留区／回弹、成功时间与持久化、失败重试／无更多／互斥／销毁、分页防竞争、反馈开关／后台、真实触觉平台通道调用、三WAV、十语明暗大字；既有6＋10项另轮通过。不把mock／sink或平台调用当作真实声音触觉验收 |
| 2026-11-16公共动作与当前目录 | [公共API测试](../JobsByPubs/JobsDemoFoundationByPub/test/demo_app_bar_test.dart)、[全目录测试](../test/demo_toolbar_coverage_test.dart)、[299ID基线](../test/fixtures/demo_toolbar_baseline_2026_11_16.json) | API6项通过，含原业务回调／禁用／泛型菜单、路由覆盖与返回、同页Popup动作存活、Cupertino及十语大字；最新目录300 builder在1case内逐项验证唯一入口、点击后的真实页面brightness与完整ID集合，140秒通过。OCR只验公共接线，识别能力归其owner盘点 |
| 2026-11-16首页与旧动作回归 | [首页卡片几何](../test/demo_home_cards_test.dart)、[源码main](../test/source_entry_test.dart)、现有业务测试 | 首页卡片1项与源码main2项通过；原业务菜单80＋85项分别通过，按实际“更多→业务动作”路径保留清空／重试／撤销等原断言；不等同于一轮全仓总数 |
| 2026-11-16开屏与浮钟生命周期 | [splash_floating_gate_test.dart](../test/splash_floating_gate_test.dart)、悬浮8项及世界页6项 | 新开屏路由门禁1项、原浮钟8项和世界页6项重新通过；覆盖开屏／覆盖路由隐藏与返回恢复。实际最新包开屏触控与完整设备矩阵待验 |
| 2026-11-16横向宽度补丁前冻结全仓 | 主工程 `flutter test --no-pub`、Foundation测试及 `dart analyze lib test` | 主工程701＋公共25＝726项通过、1项既有skip、0失败；主工程约188.1秒；分析0error／0warning／682info。包括当前目录300 builder的1case完整遍历；补丁后专项另列，OCR业务识别不因公共接线通过而视为完成 |
| 2026-11-16 A3前包实际功能 | 原生UI Runner，正常App真实触点，4case／0失败 | 首页卡片5.649秒、Jobs纵向拉动＋独占搜索21.157秒、横向两端＋唯一动作菜单34.577秒、偏好恢复9.296秒。横向ready约84区截图发现原固定112指示器裁字，虽功能断言通过，该帧视觉明确未过；不能把4项通过扩写为横向画面无问题 |
| 2026-11-16横向有限揭示宽回归 | [jobs_refresh_upgrade_test.dart](../test/jobs_refresh_upgrade_test.dart)，真实pointer分步拖动 | 补丁前复现112宽超出约79.14揭示区；首补丁后原29＋新增1case＝30项通过，两端×reverse×LTR／RTL8组合检查布局box在ClipRect内、结束归位；当轮分析0error／0warning／7info。只验box未能证明内部字形完整，后续120高真实场景已发现高度缺口，见下一轮 |
| 2026-11-16首个横向宽度包实触 | 冻结宽度包原生UI Runner，A3，1case／0失败／64.863秒 | 功能链通过，但实看leading约89pt ready完整、trailing约75pt只显示“上次加载／今天”，时分秒未绘制；明确不记视觉通过，继续保留两态真实帧及失败原因 |
| 2026-11-16横向完整字形回归 | 同一[升级测试](../test/jobs_refresh_upgrade_test.dart)，120高视口＋28图标，1case内8手势组合 | 先复现时间glyph bottom45.635超过Paragraph高35.5；自然排字后仍ellipsis时首时间glyph box为空，再改横向无ellipsis。最终逐字框／局部高／缩放后四边严格断言不放宽，30＋旧组合6＋适配10＝46项通过、0失败；分析0error／0warning／8info。真实SDK新包随后冷编及限定实际字形验收通过，见下两行 |
| 2026-11-16完整字形真实SDK冷包 | 官方 `--config-only` 10.5秒后，Xcode使用已缓存SourcePackages及jobs1；任务产物 `ios-height-true-sdk-cached-jobs1-build.log / flutter-height-final-package-proof.json` | BUILD SUCCEEDED并冻结 `flutter-final-height-true-sdk.app`。源App在 `build/ios/Debug-iphonesimulator/`；canonical `build/ios/iphonesimulator/`仍是宽度旧包，未用来验收。Kernel／责任源SHA已核且非热注入；Rust真实核心recognize／version符号、资源bundle在包，三WAV与既有解码证据一致；最低可用6.633GiB未触门禁 |
| 2026-11-16最终真实SDK新包限定实触 | A3，`HorizontalHeightTrueSDKFinal.xcresult`，1case／0失败／62.438秒 | 2刷新／2加载、释放归位及原菜单清空callback通过；约87pt leading／79pt trailing实际ready持有，分别实看“松开刷新／加载”与完整20:19:22／20:19:41，无卡片或高度裁字，未拿running帧替代。恢复Flutter默认样式／system主题／首组展开并冷启留新包首页。限简中浅色iPhone18Pro／iOS27.2模拟器，不代表全部RTL／语言／设备／真机矩阵 |

冷包构建失败历史保留：手动首轮漏传当前Flutter SDK所需 `-clonedSourcePackagesDirPath`，在远程SPM解析等待约15分钟后精确TERM、exit1；没有进入有效目标编译，不计成功。修正为工程缓存 `build/ios/SourcePackages` 后的jobs1冷编才是上述成功包，不能沿用canonical目录里的旧Kernel冒充当前产物。

原生触控的本机验收附件在任务产物目录 `adaptive-clock/flutter-physical/`：`clock-ui.log`、`pull-ui.log`、`pull-header-ui.log`、`pull-header-hold-full.mp4`，以及已实看的`pull-frame-42.3.png`／`pull-frame-43.3.png`。原始进程日志分场景保存，三份目标帧时间错误计数均为0；只证明这些有限动作没有复现，不能写成引擎问题已修复。用户清理模拟器后已按明确要求重建共享iPhone18Pro／iOS27.2，保留供后续使用。

设备交接补记：上段及早期完整触控属于旧609设备历史证据；该设备及沙盒随后被用户授权的其它任务清理。当前共享设备为新A3（`JobsDemoSharedFinal3`），本轮前包4case从新环境实际执行；旧偏好落盘、世界页和609截图不代表A3当前状态。当前目录为300，新增OCR只纳入公共骨架入口验证，其识别业务仍见独立OCR盘点。

搜索空态本批另完成公共组件15项回归（合计限定23项）、iOS Simulator debug构建（30.8秒），已安装到当前iPhone18Pro／iOS27.2模拟器并实看键盘上方无历史空态居中。限定分析无error／warning，保留2项SDK导入弃用info；不外推真机验收。结果追加到[验收记录](./验收记录/2026-11-15.json)的`searchEmptyAlignment`字段，先前全仓批次保留。

历史文档记录的 2026-11-14 全仓 545＋公共 5 项、Web／Android／iOS 构建属于**原有验收基线**，不自动覆盖本轮新增骨架。本轮主目标 iOS Simulator debug 与 Android debug APK 构建通过；iPhone18Pro／iOS27.2模拟器实测三项菜单、独占搜索／取消恢复、半屏平移连缝与全局刷新选择。实际输入关键词的UI工具未成功，匹配结果由Widget用例验证。半／全宽与刷新样式已恢复实测前偏好；最后返回首页动作遇Mac锁屏，未将该动作记为通过。真机摇动、音频／触觉、长组跨屏拖放与帧时间错误继续保留待验。

此前骨架批次限定结果见[验收记录](./验收记录/2026-11-15.json)：当批全仓静态分析无 error／warning，保留 819 项 info（主要为 SDK 导入弃用提示）；测试 556＋15 共 571 项通过。当批末次 UI 细化后重新构建 iOS 主入口；Android 构建包含原生独立 shake。2026-11-15最近使用、收藏移除和旧下拉边界另列限定31项回归、iOS构建与启动观察；2026-11-16组头简化与跟手刷新另计，实触结果见上方最终包记录，不沿用此前结果作为当前全批结论。

### <span id="jobs-toc-heading-24" data-jobs-toc="v2">9.2、依据盘点继续处理的顺序 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 对照三份原生资产，确定右上按钮／菜单项目、搜索页、侧栏联动、置顶和悬浮控件的实际共同合同。
- Foundation与分页包现已统一模型，后续仍按组件角色区分：继续验证真实音量／静音／触觉、横向两端与大字实际画面，不以29项专项或模拟器通道调用外推真机感受。
- 本轮已按盘点补齐设置服务写入、无传感器 Bug 手动恢复（设置点击后返回首页显示入口）和重复置顶偏好保护；最近使用本批收口为独立始终展开、只按打开时间排序，取消手工拖排，并移除收藏入口与动作。后续继续按统一对照表核查其它骨架资产。
- 在长组与真实触控中核对拖动自动滚屏、拖动最终落点、关闭记忆重启、服务恢复后的排序规则；置顶同时验收列表顶部位置与用户可见反馈。
- 运行最终整体分析／测试／目标平台编译，保留真实 iOS 触摸帧日志；实体摇动、声音与触觉按实际设备记录，未验证项保持明确状态。

本文作为盘点快照保留已有未提交实现和测试，不宣称全部补齐完成。

### 9.3、<span id="pub-build-checks">依赖拉取与平台构建</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**2026-12-21 · 全工程 Pub 依赖**

从工程根目录使用“拉取 Flutter Pub 依赖”，按 [主包声明](../pubspec.yaml) 及 [JobsByPubs](../JobsByPubs/) 各包原有的约束更新锁文件和包映射。主包、17 个子包和 2 个示例均已完成，1,015 条包根目录映射有效。13 份使用 `material_ui` 的配置都解析到 `1.14.0`。主包保留 `http 1.6.0` 覆盖。应用入口、运行时默认值和持久化行为无改动。

实际工程使用原分析规则，整仓 0 错误、0 警告、170 条提示。[九宫格入口](<../lib/pages/demos/Section@Flutter专属Demo/Section@基础功能与导航容器/Demo@九宫格/九宫格.dart>) 单文件分析通过。相同锁文件的隔离副本通过 14 项 Widget 测试，含调用该入口的 `main()` 并切换编辑模式、媒体网格及几何页面。未重新构建原生应用或启动模拟器。

**2026-12-19 · 一键配置与原生编译**　[iOS](../ios/Podfile) 和 [macOS](../macos/Podfile) 仅在 Flutter 安装插件时切换到各自的宿主目录，结束后恢复原工作目录。沿用工程的 Swift Package Manager 设置，避免从根目录运行 CocoaPods 时漏检 `Package.swift`。两个入口生成的锁文件在各自平台内一致，依赖版本不变，App 运行和持久化行为不变。

本机用 Flutter 3.50.3 验证了[根目录与平台目录两种安装方式](../ios/README.md)和[桌面端安装](../macos/README.md)。iOS 14 个、macOS 11 个插件不再重复登记。恢复项目的 Swift 包缓存链接后，iOS 模拟器和 macOS 的 Debug 构建均通过。按独立包锁文件补齐 Pub 缓存后，Dart 分析无错误和警告，3 个本地包共 172 项测试通过。未验收真机签名及完整的一键配置界面流程。

**2026-12-15 · [iOS 依赖管理](../ios/Scripts/ScriptsByPods/README.md)**　[**Xcode**](https://developer.apple.com/xcode/) 从 Runner 工作区相对路径启动 Pod Install 或 Pod Update。空回车跳过附加探测、源码归档回退及 Skills 同步，精确输入大写 `YES` 沿用[常规安装或更新流程](../ios/Podfile)。官方 CDN 的 HTTP/2 帧或流错误可在同一请求的原生重试中改用 HTTP/1.1。选择只作用于本次进程，日志独立写入系统临时目录，依赖及锁文件由 CocoaPods 管理。macOS 保留原流程。两项入口的目标定位、非 iOS 拒绝、伪终端确认与退出码、Skills 调用条件及两平台 Podfile 传参已隔离验证。实际菜单点击与完整依赖安装、更新待验。

**2026-12-15 · [按平台选择 Flutter SDK](../README.md#flutter-sdk-routing)**　[命令入口](../Scripts/Tools/flutter.rb/flutter.rb)与 [VS Code 任务](../.vscode/tasks.json)按设备完整 ID 或构建目标分派。三个常规调试项启动前检查官方 stable。鸿蒙按 CPF 正式标签和提交使用独立 FVM 缓存，环境仅作用于当前进程及子进程。缓存跨次复用，根配置与编辑器默认 SDK 保持 stable，App 不新增持久化项。

截至 2026-12-16，[JobsByPubs 的 17 个自建包与两个示例](../JobsByPubs/README.md#sdk-profiles)均有独立鸿蒙差异清单。普通版保留主工程与各包原约束。鸿蒙按工作树和提交隔离源码、宿主、锁文件与构建。每次从主工程刷新源码，缓存只存构建所需文件和本地配置。自建插件随专版登记 ArkTS 类，偏好、文件路径、选图和媒体插件按[来源清单](../Scripts/Tools/HarmonyHost/ohos_plugins.yaml)校验后加入依赖。新增依赖扩展的验收范围见[全局依赖](#getx-bindings-20261216)。

| 资产 | 普通版与鸿蒙的行为 | 生命周期、权限与状态 | 验证 |
| --- | --- | --- | --- |
| [终端与系统右键](./Demo源码目录整理.md#file-launchers) | 按设备和相对入口选择主工程或示例，保留同名设备的完整 ID | 选版只作用于当前运行。Finder 保留逐项体检 | 已安装 macOS 资源通过验签和依赖索引核对。Windows 仅脚本回归 |
| [原生实验室](../JobsByPubs/JobsPlatformLabByPub/README.md#ohos) | 鸿蒙接入传感器、蓝牙、录音、窗口隐私、剪贴板、链接、分享、PDF。选择 PDF 后直接用授权文档，取消保留原文档 | 绑定前台 Ability，功能动作触发权限。离开时释放文档、设备会话和事件订阅。未实现的 AR、RTMP、Unity、录像和系统专属操作明确报错 | HAP 已包含 `jobs_platform_lab/methods`、`pdf.open`、`system.share`。PDF 取消的通道测试通过。硬件待验 |
| 播放器与长按录制 | [播放器](<../lib/pages/demos/Section@直播项目相关/Demo@播放器实验室/播放器实验室.dart>)在鸿蒙走 video_player，原生视图仅供 iOS 与 Android。长按录像不在鸿蒙创建 AndroidView | 保留播放器退出释放和错误回退。未实现的原生录制不伪造文件 | 平台分派、播放器和录制定向回归通过。设备录播待验 |
| [离线文字识别](./Rust-OCR集成资产盘点.md#harmony-ocr) | Apple 沿用 Rust，鸿蒙通过同一协议调用系统 Core Vision Kit。使用各自样本，无置信度时不显示分数 | 默认预览，用户主动识别或取消。按真实引擎核验，系统不可用则报错 | 主工程 HAP 已核对 OCR 模块、引擎名和样本。识别效果待真机验收 |

**2026-12-15 限定验收**　官方 Flutter `3.50.3`、Dart `3.14.3` 与鸿蒙 `3.44.9+ohos-1.0.0`、Dart `3.12.2`。两版应用定向测试分别通过 57、60 项，含深浅色截图。普通版主工作树的已跟踪 hook 缓存报 SDK 哈希不符，恢复本次产生的缓存变化后，在同源独立目录按原锁验证。鸿蒙 15 包和 2 个示例全部通过 Pub 求解，5 个具备 Dart 测试的包共通过 179 项。分析主工程 `lib`、自建包与 4 个目标测试文件，0 错误、0 警告，145 条提示。主工程、刷新示例、启动器示例均生成 arm64 未签名 Debug HAP 并通过压缩完整性核验。与[原生通道独立宿主](../Scripts/Tools/HarmonyHost/README.md)分开验收。

**<span id="ohos-plugin-check">鸿蒙插件体检</span>**　Finder 已安装入口在主工程和两个示例的普通版、鸿蒙版均通过依赖索引检查。鸿蒙两个示例通过插件检查。主工程仍有 13 个第三方包缺少 `ohos` 声明，按原规则在设备运行前停止。清单中不含 `jobs_` 包。选图实现已注册，传递依赖的 Android 生命周期包仍会触发检查。未放宽检查，未做设备签名、真机运行或 IDE 调试。

| 用途 | 本次仍触发 Finder 检查的依赖 |
| --- | --- |
| 设备及媒体 | `flutter_plugin_android_lifecycle`、`vibration`、`camera`、`wakelock_plus`、`file_picker` |
| 网络及网页 | `webview_flutter`、`flutter_inappwebview`、`flutter_icmp_ping`、`connectivity_plus`、`url_launcher` |
| 存储、通知与统计 | `sqflite`、`flutter_local_notifications`、`umeng_common_sdk` |

### 9.4、<span id="platform-rendering">控件风格与主题配色</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**<span id="demo-platform-preview">2026-12-20 · 首页目录与 Demo 风格</span>**

| 入口 | 修改前盘点 | 当前行为、默认值与生命周期 |
| --- | --- | --- |
| [功能实验室](../lib/pages/demo_hub/home_page.dart) | Flutter 专属 Demo 下的 14 个子组与具体条目在首页混排 | [Jobs 封装控件](../lib/pages/demos/Section@Jobs封装控件/README.md)独立成组，含 43 个示例。Flutter 专属 Demo 默认列在最后，展开只显示 13 个组名。点组名进入二级列表，点具体示例才记入最近使用。[目录](../lib/pages/demo_hub/hub_catalog.dart)沿用原 ID 和布局偏好，保留搜索、置顶和排序。 |
| [公共导航](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_app_bar.dart) | 原有说明、明暗和业务菜单，缺少跨平台预览入口 | 右上手机图标打开共用底部面板。Android风格、iOS风格同组，勾选当前项。取消单独成组，点遮罩或返回也保留原选择。 |
| [风格设置](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_app.dart) | 控件跟随真实设备 | iOS 真机与模拟器默认 iOS，其余目标默认 Android，含 Android 模拟器、鸿蒙。选择由当前应用会话共享，不持久化，重启重新识别。导航、主题和[自适应控件](../JobsByPubs/JobsAdaptiveUIByPub/lib/src/platform.dart)响应切换。专门讲解某个控件的页面保留教学对象，权限和原生通道仍使用真实系统。 |

[首页回归](../test/demo_hub_test.dart)逐组进入并返回。[全目录回归](../test/demo_toolbar_coverage_test.dart)在 Linux 目标平台的 Widget 测试中逐一打开 468 个注册入口，点按说明、明暗和风格按钮，覆盖原有 299 个基线 ID。[独立启动](../test/adaptive_ui_demo_test.dart)和[小组件直达](../test/jobs_app_hosts_test.dart)覆盖 iOS／Android 平台模拟、反复切换、弹窗与输入状态。上述覆盖按入口统计，未逐项验收原生设备功能。

**本地验证**　Flutter 3.50.3、Dart 3.14.3，按[现有工作流](../.github/workflows/flutter-window-layout.yml)使用锁定依赖。24 个检查范围通过，整仓分析无错误或警告，另有 170 条提示。回归脚本用时 5 分 19 秒，966 项通过。默认跳过的 2 项截图测试单独启用后通过，自适应包另有 139 项通过。手机尺寸测试覆盖 393 和 320 逻辑像素宽度，检查当前项、取消、返回和长标题单行省略。原有 JobsRemoteKits 示例目录按[命名检查](../test/native_inventory_test.dart)补齐中文并更新资源路径。

**构建与启动**　使用本次工作区源码构建 1.0.0+1。Rust 1.95.0 编译 OCR 核心，Web 默认 JavaScript 包和 iOS 模拟器 Debug 包通过压缩校验。SHA-256 前 12 位依次为 `655865ac3f7f`、`55d1e1cb4fa1`。解压后安装至临时 iPhone 18 Pro 模拟器，核对可执行文件、调试库和 Dart 内核一致，启动进入功能实验室。系统 URL 打开停在 iOS 确认框，直达页的切换由 Widget 测试覆盖。

**验证边界**　本机 Xcode 和模拟器 SDK 为 27.3，工作流指定 Xcode 27.1。未推送、未触发远端运行，未验收 Android／鸿蒙设备。部分 iOS 插件仍需 CocoaPods。音频依赖的旧网页接口影响 WebAssembly 预检，默认 Web 构建通过。

2026-12-12 主题配色约定。首页浮动按钮继续从当前 Material 主题取得有效明暗，按压按钮和调试按钮的两套背景色归入 JobsDemoColors，与时钟按钮共用配色入口。 应用沿用原有主题选择与持久化。 样式和首页浮动控件两组 Flutter 组件测试共 12 项通过，包含手动主题、跟随系统和控件交互。

### 9.5、<span id="demo-entries">目录、文字识别与应用跳转</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-11-16后续功能批次：目录聚合追加18项精选至299个入口，保留既有分组默认顺序，仍共用本文的搜索／最近／设置骨架。功能、公共几何包、播放器增量与673项测试／Web和iOS构建验证归[四库蒸馏资产盘点](./四库功能与UI蒸馏盘点.md)，不将子页数量并入本文骨架资产数，也不扩写本批原生交互验收。

2026-11-16 Rust OCR 独立增量：共享核心插件位于 `JobsByPubs/JobsRustOCRByPub`，目录新增“离线文字识别”后当前为300入口；仍复用同一搜索、最近、源码定位、十语与三主题骨架。新增能力与 SDK／实际推理／设备验证分别记录在 [Rust OCR 集成资产盘点](./Rust-OCR集成资产盘点.md)，上面的299项冻结证据不自动覆盖新增能力。

2026-11-20 目录增量覆盖 FL-S02、FL-S06、FL-S09 与 FL-S13。Demo 使用目标路由上下文构建，退出动画结束后恢复首页浮层。条目正文和右箭头均可打开详情。各屏宽下的置顶和排序手势见[当前布局模型](#layout-assets)。尺寸和字号共用视口比例尺，白天和黑夜配色由公共函数按实际主题解析，跟随系统沿用原设置及持久化键。编号、公共入口及验证范围见[当前 Demo 盘点](./Demo源码目录整理.md#numbered-scaled-demos)。

2026-11-21 新增八个主题列表入口。首页和搜索先打开列表，再由整行进入子示例。主题及子示例的源码统一按 `Demo@名字` 定位。当前结构与本批验证见[主题列表资产盘点](./Demo源码目录整理.md#demo-collections-20261121)。

2026-11-23 应用间跳转增量覆盖 FL-S02、FL-S05 与 FL-S13。基线已有单个 Flutter App 内的原生宿主往返，以及桌面组件使用的 `jobsflutter:///widget` 入口。新增独立的 iOS 跨 App 跳转 Demo，见[应用间跳转](#inter-app-launch-20261123)。

### 9.6、<span id="contact-and-message-checks">联系人、消息与列表交互</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-11-28「原生能力对齐」新增[联系人字母索引](../JobsByPubs/JobsContactIndexByPub/README.md)。可用字母响应轻点、拖动与读屏，当前字母放大 1.15 倍，列表滚动后更新。状态仅留当前页面。[头像历史](../JobsByPubs/JobsProfileInteractionsByPub/README.md)接收宿主的视频下载、进度与取消回调，播放默认静音，Demo 用随包样片模拟第一次加载和再次命中。Flutter 3.50.1 静态分析及三个 Widget 用例通过，原生视频的物理听感另验。

移动端构建回归保留两个 Demo 的独立 Dart 入口。Android 编译 SDK 满足通知依赖的 API 37 要求。现有录像测试固定使用 `camera_platform_interface 2.12.0`，由宿主 Gradle 为 CameraX 1.6.0 的相机插件补齐 Java 编译类路径。[AndroidX 编译故障记录](https://issuetracker.google.com/issues/543937345)

2026-11-28 使用 Flutter 3.50.1 从当前源码完成 iOS Simulator Debug 和 Android Debug APK 构建。两个 Demo 分别通过独立入口构建 Flutter bundle。85 项相关回归通过，随后完整 `flutter test` 复跑为 754 项通过、2 项按现有条件跳过。

2026-11-29 联系人索引巡检更新。「原生能力对齐 → 联系人字母索引」及独立 `main()` 共用 [ContactIndexDemo](../lib/pages/demos/Section@实用UI@Sys/Demo@联系人字母索引/联系人字母索引.dart)。列表与右侧 A–Z/# 索引位于导航栏下方安全区内，索引竖直居中并适应可用高度，默认选中 A 并随滚动更新。圆形头像显示姓名首个完整字符，支持组合 Emoji、汉字和数字。点按头像或整行共用提示与可选的 `onContactTap` 回调。提示、滚动与索引状态均随页面释放，无持久化。索引和字符提取归 [JobsContactIndexByPub](../JobsByPubs/JobsContactIndexByPub/lib/jobs_contact_index.dart)。专项用例和目录回归共 17 项通过。Flutter 3.50.0 iOS Simulator Debug 独立入口构建通过，iPhone 17 Pro／iOS 27.2 实屏核对明暗主题下 A、#、安全区和圆形头像。

同日验证包含联系人索引、头像轮播和目录的最新组合回归共 21 项通过。真实 `lib/main.dart` iOS Simulator Debug 应用构建并启动到首页。搜索历史测试覆盖图标删除、左右按钮位置、取消保留和确认持久化。

「消息」分为一般站内信消息和进阶系统消息页面。一般站内信沿用聊天记录、已读、回复和刷新，放在较小的弹层。进阶样本在独立弹层使用本地 [JobsAdvancedListByPub](../JobsByPubs/JobsAdvancedListByPub/README.md)，支持列表、网格、自定义单元格、编辑多选、确认删除、可覆盖的可滚动左滑菜单和可关闭的长按置顶／删除。普通消息沿用本地持久化，进阶样本与选中状态随弹层释放。专项 3 项覆盖了删除两键位置、一键取消、默认左滑、置顶、弹层和网格。 [入口源码](../lib/pages/demos/Section@一些常见功能模块页面/Demo@聊天与站内信/聊天与站内信.dart) · [专项测试](../test/advanced_message_list_test.dart)

消息变更通过定向 Dart 分析、3 项组件测试和 iOS Simulator Debug 构建。构建产物已在 iOS 27.2 模拟器启动到首页。

联系人头像沿用原生工程的 10 色盘。姓名规范化后以 UTF-8 计算 FNV-1a，白色字形在浅色和深色主题保持一致，空姓名使用最后一色。不写入持久化。Dart VM 和 Chrome 分别通过 3 项联系人测试，覆盖中英文、组合 Emoji、数字、规范等价字符、带点 I、希腊词尾 Sigma、空名称和点按行为，定向 Dart 分析通过。

「横纵刷新与加载组合」的动画插件默认折叠，标题显示当前样式。展开可选择原有 7 种动效，两个轴的刷新和追加共用样式，并分别管理请求和条目。选择保留在本次页面，页面释放时取消对应控制器与客户端。6 项相关测试通过，覆盖展开与折叠、Lottie 在两个轴上的反馈、拖动触发以及十语和手机窗口。[Demo](../lib/pages/demos/Section@实用工具集/Demo@横纵刷新与加载组合/横纵刷新与加载组合.dart)

「首页联动子页面」保留顶部标签、左栏与右侧活动卡片，左栏以主题主色和对应前景色区分选中项，活动文字按可用宽度换行。「联动分类菜单」保留三种布局宽度、滚动定位和空分类回调，目录和搜索行统一隐藏其副标题，控制器搜索标签与页内说明继续使用。左右列表采用语义配色，图标让出文字空间。选择与本地读写沿用既有流程。[首页联动子页面](../lib/pages/demos/Section@一些常见功能模块页面/Demo@首页联动子页面/SwitchSubPagesDemo.dart) · [联动分类菜单](../lib/pages/demos/Section@一些常见功能模块页面/Demo@联动分类菜单/联动分类菜单.dart)

联动专项和既有控件回归共 19 项通过，覆盖 320pt 窄屏、1.7 倍字号、浅色与深色对比和滚动联动。主入口 `lib/main.dart` 的 Flutter bundle 构建通过。

## 十、<span id="mixed-script-source-20261117">中英混排核心与源码状态</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

当前[iOS 随仓源码](<../JobsByPubs/JobsRustOCRByPub/ios/JobsRustOCR/Source/JobsOCR>)和[MacOS 随仓源码](<../JobsByPubs/JobsRustOCRByPub/macos/JobsRustOCR/Source/JobsOCR>)已同步本机验收通过的中英混排路由，包含 `pipeline.rs`、`runtime.rs`、`lib.rs`、`routing.rs`、独立 E2E 测试和 `MixedScript` 夹具。核心常规测试 30 项、显式 E2E 1 项覆盖 8 张真实夹具（其中 4 张精确逐行控制）通过；范围与证据见[共享核心回归记录](<../../../JobsProds/JobsOCR/.项目相关报告/混排回归/README.md>)。

本状态确认核心本机回归及随仓源码一致；本宿主尚未使用此次新核心重编、运行，原有 35 行样本／界面／Workflow 记录仍限原批次。使用新核心前先运行[SDK 本地构建入口](<../JobsByPubs/JobsRustOCRByPub/ios/JobsRustOCR/Scripts/BuildRustOCR.command>)，源码输入哈希变化会使旧库缓存失效；保留本地构建方式，不分发自建 `.a`。显式 E2E 需指定本机 ORT 与随 SDK 的模型目录。

## 十一、<span id="teaching-home-20261121">教学目录和导航当前状态</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-11-21 初验时，FL-S05 的普通目录显示 Flutter 原生控件、Jobs 封装控件及功能 Demo，初始三个组均合上，当时浮钟居底部中央。当前首页浮钟默认靠左，位于[导航栏下方](#floating-assets)。折叠、拖排、置顶、最近及搜索沿用现有数据键和稳定 ID，历史界面用法又可从「更多」浏览。Demo 右上直接切换全局主题，旁边的问号打开说明页。入口、默认值、运行成品及当前验证见[三组教学资产](./Demo源码目录整理.md#teaching-catalog-20261121)。

原生控件组新增 `CustomPaint / CustomPainter`。目录和搜索使用稳定 ID `native-widget-custom-paint`，页面与独立入口共用画布和中文说明。[Demo 源码](../lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CustomPaint自定义绘制/custom_paint_demo.dart)

## 十二、<span id="single-app-startup-20261121">主入口收口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

主应用由带中文说明的 `lib/main.dart` 启动。绑定先于平台调用，框架错误与根 isolate 未捕获异步错误按现有处理配置上报。完整 IANA 时区、宿主支持的方向、iOS Ping 注册、主题语言偏好、Demo 词条和日期数据在首屏前准备。iOS 与 Android 还准备 SQLite 演示文件并归还连接，失败时记录日志后继续进入目录。新版偏好有效时优先，旧格式走一次迁移，最后执行一次 `runApp`。[唯一主应用入口资产表](./Demo源码目录整理.md#single-app-main-20261121)

唯一主入口先挂载 `AppBootstrap`。偏好、系统栏和方向请求准备完毕后，启动无状态 `JobsApp`。iOS 与 Android 各自使用对应的 GetX 宿主，共用功能目录和持久化设置。根部 `GestureDetector` 点击空白时收键盘，应用壳负责监听器注册和释放，Debug 输出应用状态及命名路由进出。EngageLab 在支持的宿主上冷启动和从后台恢复时清零系统桌面图标的通知数字。旧开屏流程可通过功能组独立演示，系统能力实验室按需执行回环 Ping。[主入口](../lib/main.dart) [启动状态](../lib/app_bootstrap.dart) [应用壳](../lib/pages/demo_hub/demo_hub_app.dart) [桌面角标封装](../lib/commons/core/engagelab_app_badge.dart)

## 十三、<span id="live-system-bars-20261122">主入口与系统栏的运行行为</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

主入口恢复主题后提交系统栏样式，开屏和首页使用相应底色。公共构造器显式传入八个参数。主应用与独立运行宿主默认关闭状态栏对比度保护并开启导航栏对比度保护，功能组的系统栏 Demo 可在白底、黑底方案里临时分别切换两项。选择应用默认或退出 Demo 后采用宿主设置。

根构建器使用当前窗口比例尺和主题配置 EasyLoading，并挂载全局提示层。功能组的加载提示复用该层，独立运行时创建自己的提示层。系统能力实验室提供默认关闭的常亮开关，退后台或离开示例恢复原状态。[入口、默认值、生命周期和验收范围](./Demo源码目录整理.md#runtime-capabilities-20261122)

## 十四、<span id="inter-app-launch-20261123">应用间跳转</span>

「功能实验室 → 功能 Demo → 应用间跳转」列出 Swift、SwiftUI 和 OC。使用宿主主题与语言，默认在 iOS 三行可用，失败后在页面内提示。无额外持久化，后台恢复后可继续使用原页面。其他平台显示不支持。 [页面](<../lib/pages/demos/Section@系统能力与硬件通信/Demo@应用间跳转/应用间跳转.dart>) [目录](../lib/pages/demo_hub/hub_catalog.dart)

iOS 登记 `jobsflutterdemo://launch`。原桌面组件使用的 `jobsflutter:///widget` 使用原路由，新的跨应用地址走原生 Scene 回调。 [Info.plist](../ios/Runner/Info.plist) [AppDelegate](../ios/Runner/AppDelegate.swift)

Dart 主入口和 Demo 定向分析无诊断，iOS arm64 模拟器构建通过。实测从普通目录与搜索进入，可分别唤起 Swift、SwiftUI、OC，且 OC 新旧、Swift 及 SwiftUI 均可唤起 Flutter。原桌面组件入口的依赖和路由登记已核对。

## 十五、<span id="network-image-placeholder-20261124">网络图片透明占位</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

工程网络图片的透明占位使用 [**transparent_image**](https://pub.dev/packages/transparent_image) 的 `kTransparentImage`，依赖锁定为 `2.0.1`。公共入口用首帧状态控制占位，保留加载进度回调和调用方设置的布局、色彩及语义。透明占位只驻留内存，不增加持久化配置。

| 入口 | 默认行为和失败回退 | 生命周期和持久化 | 源码 |
| --- | --- | --- | --- |
| 通用网图、按钮图标、富文本插图和 JSON 列表头像 | 首帧前透明占位。通用网图失败用随包花图，富文本用原问号，头像继续显示本地底图 | 首帧解码结束移除占位。采用现有 Flutter 图像缓存和控件生命周期 | [占位](../JobsByPubs/JobsFlutterUtilsByPub/lib/src/jobs_image_placeholder.dart) · [公共入口](../lib/pages/demo_hub/legacy_launch.dart) · [按钮](../lib/utils/JobsBtnImageSpec.dart) · [富文本](../lib/pages/demos/Section@富文本／普通文本处理/Demo@段落富文本与交互/attributed_text_view.dart) · [头像](../lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@不可变模型与JSON解析/built_value.dart) |
| 原生图片淡入加载 | `FadeInImage.memoryNetwork` 透明占位，目标图淡入 500 毫秒，原错误图标回退。示例使用 Flutter 官方样图 | 首帧后开始过渡，沿用 Flutter 图像缓存 | [淡入教学](<../lib/pages/demos/Section@Flutter专属Demo/Section@媒体与设备/Demo@原生图片淡入加载/FadeInImageDemo(系统原生).dart>) |
| 广告轮播、网络图片缓存及文件图片缓存 | 加载控件使用透明底，保持原占位控件或进度，沿用各入口的错误控件 | 沿用缓存管理器、磁盘缓存和现有缓存键。文件缓存继续从下载后的文件绘制 | [广告轮播](../lib/pages/demos/Section@轮播图/Demo@广告轮播组件/JobsBannerCarousel.dart) · [组件缓存](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@网络图片缓存组件/CachedNetworkImageDemo.dart) · [文件缓存](../lib/pages/demos/Section@Flutter专属Demo/Section@媒体与设备/Demo@文件图片缓存/FileImageCacheDemo.dart) |

组件源码和依赖已更新。`DecorationImage` 背景 DSL、内置本地资源和 Iconfont 教学的随包底图继续按原有入口显示。图片与目录回归共 18 项通过，其中 3 项覆盖网络图首帧、原有随包回退和淡入教学配置。定向分析 0 错误、0 警告，公共旧入口有 4 条原有格式提示。使用 Flutter 3.50.0 从含空格的改名副本构建 Web 成品通过。浏览器和移动设备的真实网图、弱网与磁盘缓存交互待实测。[图片加载回归](../test/network_image_loading_test.dart)

## 十六、<span id="ios-websocket-demo-20261125">iOS WebSocket 双向通信</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

「功能实验室 → 网络与存储 → 双向网络通信」与独立运行共用 `WebSocketLabDemo`。iOS 固定显示并连接 `ws://192.168.1.15:8765`，握手成功且消息非空白时启用发送，通过同一连接写入消息与接收终端消息。连接状态、输入框、按钮与日志沿用宿主生效主题。初始消息为 `Jobs Flutter`，地址、正文、连接与日志均不写入磁盘，结束、失败或离页时清理会话。其他平台沿用可编辑的 `ws://localhost:18080/ws` 与本地回显。 [入口](../lib/pages/demo_hub/data_parity_catalog.dart) · [实现](../lib/pages/demos/Section@Pods集成@网络请求适用示例/Demo@双向网络通信/双向网络通信.dart) · [联调指引](../docs/功能实验室.md)

Runner 已声明本地网络用途。客户端使用 Dart 原生 socket，沿用工程的 ATS 配置。定向分析无诊断，Runner plist 校验通过。Mac 回环上用同版本 `web_socket_channel` 验证了握手、中文双向收发和服务端断开。iOS 页面实触、真机局域网互发与系统权限弹窗待验。 [Runner 配置](../ios/Runner/Info.plist) · [Flutter 网络策略说明](https://docs.flutter.dev/release/breaking-changes/network-policy-ios-android)

2026-12-01 新增实际界面专项。自动巡检使用设备临时回环端口，点击现有页面连接、收发后断开，保留步骤、结果和三张截图；正常运行初始地址和持久化行为沿用上表。macOS Debug/Profile 和 Release 为沙盒 App 声明出站网络权限。本机 macOS 巡检已通过，iOS／Android 设备运行待验。[巡检脚本与命令](../docs/功能实验室.md#websocket-inspection) · [测试源码](../integration_test/websocket_inspection_test.dart)

## 十七、<span id="avatar-auth-demo-20261128">头像与认证复用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 入口 | 行为与状态 | 验收 |
| --- | --- | --- |
| 轮播图 → 下拉头像为轮播图 | 导航栏下方是当前头像。点按从底部滑出[相册和照相菜单](../JobsByPubs/JobsMediaSourceSheetByPub/README.md)，取消红底白字并独立分组。相册可选图片或视频，照相使用系统相机。下拉限高并反馈一次，含视频关闭自动翻页，上推收起。播放器默认静音，右上角切换，下载、初始化、缓冲在中央显示旋转指示。媒体会话内保留，离页或切后台停止。 | [Demo](../lib/pages/demos/Section@轮播图/Demo@头像历史/头像历史.dart)、[轮播组件](../JobsByPubs/JobsProfileInteractionsByPub/README.md)、[专项回归](../test/avatar_history_interaction_test.dart)。专项 3 项通过，iOS Simulator Debug 独立入口成功启动，实屏核对导航与头像。真机拍照、相册取图和声音待验。 |
| 目录 → 双风格认证 | 两种卡片共享登录、注册、找回、行内验证、密码显示、聚焦清除和历史建议。Demo 账号与密码留在页面，保留本地验证码路径。 | UI 专项 79 项通过。实体设备音画与触感待实测。 |

[本地包](../JobsByPubs/JobsProfileInteractionsByPub/README.md)

## <span id="media-grid-and-moments">媒体九宫格与朋友圈</span>

| 入口 | 默认与操作 | 生命周期与来源 |
| --- | --- | --- |
| 功能实验室 → 基础功能与导航容器 → 九宫格 | 默认编辑，绑定最多九个资源。末尾加号使用相册／照相面板，重排、拖删与补位动画由独立模块承接。关掉编辑后点按或长按可浏览混合媒体 | 示例与选择仅在页面内存中存在，恢复示例重置清单。选入的临时文件交给系统选择器管理。[页面](../lib/pages/demos/Section@Flutter专属Demo/Section@基础功能与导航容器/Demo@九宫格/九宫格.dart) · [模块](../JobsByPubs/JobsMediaGridByPub/README.md) |
| 功能实验室 → 原生能力对齐 → 朋友圈浏览 | 复用三列只读模式、黑底分页、图片缩放和默认静音视频。正文按实际宽度折叠并附「显示」，横排操作条点外或滚动关闭，评论通过软键盘输入 | 保留原 Demo 数据服务与本地缓存，互动按原记录保存，展开及操作条状态随页面释放。示例视频引用既有开屏资源。[页面](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@朋友圈浏览/朋友圈浏览.dart) |

Flutter 新增源码静态分析通过，iOS 模拟器 App 与 Android Debug APK 编译成功，均确认开屏视频和封面进入应用包。四项 Widget 测试覆盖九项上限及添加尾格、长按拖动换位与删除、只读长按阅览及横向翻页和纵向关闭、朋友圈点外关闭菜单及发送评论。相机拍摄、实际音视频播放和触感反馈待设备核验。

## 十八、<span id="adaptive-ui-20261209">Material 与 Cupertino 双向 UI 自适应</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 资产 | 入口、默认与生命周期 | 实现 |
| --- | --- | --- |
| 本地包 | 组件实例接无参数 `.ui`，按原生 iOS 或 Android 选择风格。Web、桌面保留源风格。App、页面与控件在各自入口选择样式。 | [公开 API](../JobsByPubs/JobsAdaptiveUIByPub/lib/jobs_adaptive_ui.dart) · [映射与变体边界](../JobsByPubs/JobsAdaptiveUIByPub/README.md#coverage) |
| 功能实验室 | Flutter 专属 Demo → 基础与布局 → 双向 UI 自适应。稳定 ID 为 `adaptive-ui`。默认选 Material 源控件，通知关闭、音量居中、文本与日期为空。切换源码写法保留同一份页面状态。离页释放文本控制器，示例数据仅在会话内存保存。主题与语言读取工程已有的设置。 | [注册位置](../lib/pages/demo_hub/extra_catalog.dart) · [页面与独立 main](../lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@双向UI自适应/双向UI自适应.dart) · [入口回归](../test/adaptive_ui_demo_test.dart) |

2026-12-11 核对锁定的 `material_ui 1.11.1` 和 `cupertino_ui 1.1.7` 所有 249 个公开、有公开构造器的具体 Widget 类。Material 137/190 类与 Cupertino 57/59 类可调用 `.ui`，共 194 类。其余 55 类见审计清单，包含主题、父组件配置、菜单键盘绑定和兼容桥接。SDK 原有 App 壳与官方拆分包的 App 壳均可直接调用 `.ui`。页面控件按官方拆分包的类型适配。

本次增加菜单锚点、搜索、下拉与表单、提示、日期与计时、滚动重排、分页表格与导航子组件。已接入的类型保留相应状态和回调。部分构造变体用源内核提供行为，应用目标平台外观。自定义选择遮罩及绑定私有控制器等配置按实现记录保留源行为。 [包内覆盖说明](../JobsByPubs/JobsAdaptiveUIByPub/README.md#coverage) · [逐类审计](../JobsByPubs/JobsAdaptiveUIByPub/tool/README.md)

本批公共包静态分析、公开组件审计及 139 项 Widget 测试通过。主工程演示、目录及宿主专项 31 项通过。组件审计覆盖锁定版本的公开类型，变体测试覆盖具体交互。

2026-12-09 首版公共包 70 项 Widget 测试通过，主工程目录、新演示及三种宿主共 14 项通过。演示测试覆盖两端切换源码风格后保留通知、文本与所选日期，以及弹窗提交。核对 `JobsProds` Flutter 依赖后未发现本包的直接消费方。

2026-12-09 独立 Demo 在 iPhone 18 Pro（iOS 27.2）模拟器构建、安装并启动，实屏核对了浅色、深色和输入占位。Android ARM64 Debug APK 在 Android 37 模拟器安装启动，切换到 Cupertino 源控件后仍显示 Material 控件，开关和草稿保留，弹窗可以打开并确认关闭。

2026-12-11 最新独立 Demo 在干净的 iPhone 18 Pro／iOS 27.2 模拟器构建、安装并启动，实屏验证 Material 源控件渲染为 Cupertino 风格。Android ARM64 Debug APK 在 Android 37 模拟器安装并启动。切换到 Cupertino 源控件后显示 Material 风格，保留已打开的开关和草稿，并能确认关闭弹窗。两端证据来自独立 Demo 模拟器。

## 十九、<span id="platform-getx-and-native-channels">GetX 平台宿主与 iOS 通道互通</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 资产 | 入口、默认与持久化 | 生命周期和实现 |
| --- | --- | --- |
| 主 App | `flutter run`。iOS 与 Android 分别挂载 Cupertino 和 Material 的 GetX 容器，Web、桌面沿用 Material。设置默认跟随系统外观，语言及各项偏好继续用原键名保存。 | 单根导航器、GetX 命名路由、全局控制器与 EasyLoading。销毁时移除监听及控制器。首页、设置、搜索导航栏跟随设备。 [主容器](../lib/pages/demo_hub/demo_hub_app.dart) · [控制器](../lib/commons/services/app_settings_controller.dart) |
| `.ui` 公共包 | SDK 的 MaterialApp/CupertinoApp 与 GetX 的 GetMaterialApp/GetCupertinoApp 均支持。iOS 和 Android 真机及模拟器共用 Flutter 的平台判定。 | SDK App 的 Navigator/Router 模式分别映射。GetX 适配保留路由、绑定及回调，只挂载一个实际 App 壳。页面和控件在自己的适配入口选择外观。 [公开 API](../JobsByPubs/JobsAdaptiveUIByPub/lib/jobs_adaptive_ui.dart) · [包内说明](../JobsByPubs/JobsAdaptiveUIByPub/README.md) |
| 状态管理 | 首页「状态管理」分组包含 GetX、同题计数、Provider、Riverpod 和 BLoC。分组可折叠并沿用现有布局记忆。 | 教学状态随页面释放，框架示例使用原稳定 ID 与独立入口。 [目录](../lib/pages/demo_hub/hub_catalog.dart) |
| Flutter和原生Native的交互 | 首页分组含 BasicMessageChannel、EventChannel 和 MethodChannel。每页有 UIKit 整页、UIKit 推 Flutter 整页、UIKit 内嵌 Flutter 三种操作。输入默认为 `Hello from Flutter`，输入、回执和事件保留在当前页面。非 iOS 平台显示可运行条件。场景文案使用简体中文或英文。 | UIKit 负责原生导航和子控制器嵌入，每个 Flutter 宿主使用独立引擎及 messenger，退出后释放。EventChannel 接收原生推送，配套 MethodChannel 负责导航和命令。 [Flutter 实现](../lib/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/native_channel_demo.dart) · [UIKit 实现](../ios/Runner/JobsNativeCallBridge/JobsNativeChannelBridge.swift) |

- 2026-12-10 GetX 宿主批次的自适应公共包 112 项测试通过。独立 Demo 的四种宿主写法分别验证 iOS、Android 宿主及弹窗、日期、输入等交互，共 16 次测试执行通过。 [包内测试](../JobsByPubs/JobsAdaptiveUIByPub/test) · [独立 Demo 测试](../test/adaptive_ui_demo_test.dart)
- 主工程全量测试通过 813 项，2 项既有截图测试按条件跳过。静态分析为 0 个 error 和 0 个 warning。Widget 测试验证同一个 GetX 导航器下的命名路由、主题与语言切换、搜索输入、本地打包资源及所有目录入口的 `main()`。 [宿主测试](../test/jobs_app_hosts_test.dart) · [入口和资源测试](./Demo源码目录整理.md#demo-main-and-common-20261210)
- iPhone 17 Pro／iOS 27.2 由 Xcode 验证 Debug 模拟器 App。XCUITest 分别进入三类通道并完成全部 9 个流程，核对整页推入、UIKit 与 Flutter 同屏、原生发数据和 Flutter 回传。 [通道 Widget 测试](../test/native_channel_demos_test.dart)
- Android API 37 模拟器安装并启动 ARM64 Debug APK。从首页「更多」搜索 GetX，进入「GetX依赖绑定启动」，点击加号后计数从 0 变为 1。

## 二十、<span id="common-and-bootstrap-20261210">公共目录与启动职责</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 资产 | 入口、默认与持久化 | 生命周期与源码 |
| --- | --- | --- |
| 启动状态 | 主入口判断承载原生通道的初始路由。常规主应用先显示加载，失败时显示本地化的重试按钮。配置与依赖准备后挂载原 GetX 宿主和开屏，默认 2 秒。 | 同时只执行一次初始化，离开时释放当前或迟到的设置对象。加载与失败界面共用启动前的系统主题。 [主入口](../lib/main.dart) · [启动状态](../lib/app_bootstrap.dart) · [根组件](../lib/app.dart) |
| <span id="getx-bindings-20261216">GetX 全局依赖</span> | [AppBindings](../lib/commons/bindings/app_bindings.dart) 集中注册存储和设置控制器。[Global.init](../lib/global.dart) 等待存储就绪，设置恢复与旧 `SpUtil` 共用同一 SharedPreferences。保留主题、语言、刷新等原有键和默认值。 | 存储常驻进程，页面直接 `Get.find<StorageService>()`。[宿主](../lib/pages/demo_hub/demo_hub_app.dart)挂载时绑定设置，换绑复用控制器，退出移除监听。独立教学示例的局部注册不变。 |
| [异步懒加载](../JobsByPubs/JobsGetXByPub/lib/jobs_getx.dart) | `Get.lazyPutAsync<T>()` 按类型和标签登记，首次 `await Get.findAsync<T>()` 执行，成功后可以同步查找。默认非常驻、不重建，不写磁盘。 | 并发共享任务，失败可重试。`fenix` 保留重建工厂，`deleteAsync` 连同工厂注销。重置或注销期间的迟到结果不再写回。原有服务分散注册与独立等待逻辑已合并。 |
| 样式 | `context.appColors` 提供成功、失败、警告、危险的文字与底色，自动跟随有效明暗。首页菜单和组标题从同一色板读取。 | 主容器应用 `AppTheme`，字体、圆角、间距、比例尺和纯视觉装饰按职责导出。专项核验全部语义色在两种模式的对比度，状态前景与底色最低 6.77:1。 [样式入口](../lib/commons/style/index.dart) · [样式测试](../test/app_style_test.dart) |
| 公共导出与页面 | `lib/commons/index.dart` 汇总 `bindings`、`core`、`i18n`、`services`、`style` 和 `values`。`values` 统一提供应用配置和资源对象。目录首页、搜索、设置、开屏与世界时钟位于 `lib/pages/demo_hub/`。 | 每个独立示例从 `lib/pages/demos/` 下的实际 `main()` 启动。Shader、播放器和嵌入网页按迁移后路径打包。 [公共层说明](../lib/commons/README.md) · [目录说明](../lib/pages/demo_hub/README.md) · [示例](../lib/pages/demos/README.md) |
| 编辑器依赖 | 使用项目 FVM SDK 和锁定版本。重新解析本地包使 `jobs_adaptive_ui` 的映射可被 Dart 分析器识别。 | 修复前有 40 条同源编译诊断，刷新解析后该组错误消失。锁文件逐字节一致。 |

- 2026-12-16 主工程在同源独立目录使用 Flutter 3.50.3、Dart 3.14.3 和原锁定的 GetX 4.7.3。改动文件定向分析无问题，主工程 `lib`、`test` 与扩展包源码合计 0 错误、0 警告、138 条提示。`lib/main.dart` 的 Debug bundle 构建通过。15 份测试共通过 94 项，含[异步扩展](../test/jobs_getx_async_test.dart)的 11 项、[存储预热与重试](../test/storage_service_test.dart)、[宿主换绑和释放](../test/jobs_app_hosts_test.dart)及启动、路由回归。[工具栏回归](../test/demo_toolbar_coverage_test.dart)遍历 463 个已登记入口，保留 299 个基线 ID。未做整包安装和设备冷启动。
- 2026-12-16 新包在 CPF-Flutter 3.44.9+ohos-1.0.0、Dart 3.12.2 与 GetX 4.7.3 的独立环境中完成鸿蒙差异清单解析，分析无问题，11 项测试全部通过。全仓清单检查遇到原有 [jobs_mobile_db](../JobsByPubs/JobsMobileDBByPub/pubspec.ohos.yaml) 缺少 `ohos` 插件声明，未通过。未构建 HAP。检查 JobsProds 及嵌套客户端的依赖清单、锁文件、包映射与导入，未找到新包的其他消费方。

- 整体复制、改名后离线锁定解析成功。全量测试通过 821 项，2 项既有测试按条件跳过。保留 437 个注册 Demo。原工作区以及改名副本的静态分析均为 0 error、0 warning。 [启动测试](../test/app_bootstrap_test.dart) · [存储测试](../test/storage_service_test.dart) · [已有启动回归](../test/app_startup_test.dart)
- iOS 27.2 Simulator Debug 和 Android API 37 ARM64 Debug 构建、安装及冷启动通过。两端均进入功能实验室。Android 实点「更多」后打开搜索页。启动失败、连续点重试和迟到设置对象的释放由 Widget 测试验证。

- 本次目录迁移验证覆盖完整静态分析、821 项通过的 Flutter 测试（2 项按原条件跳过）、iOS Simulator 与 Android Debug 构建及安装启动。注册路径的回归断言校验 `lib/pages/demos/` 下的真实文件和 `main()`。 [目录验证](../test/native_inventory_test.dart) · [Dart 源码目录](../lib/README.md)

- 2026-12-11 使用项目 FVM SDK 核对 893 个自维护 Dart 文件，707 个完成源码排版调整。多参数构造和调用逐项提行，导入区连续排列。正式 `lib/main.dart` 的 Debug Flutter bundle 构建通过，Dart 静态分析 0 错误、0 警告，主工程 76 项专项测试和自适应包 139 项测试通过。 [安全模型解码示例](../lib/pages/demos/Section@其他/Demo@安全模型解码/安全模型解码.dart) · [格式化配置](../analysis_options.yaml)

## 二十一、<span id="demo-decorations-and-dart-layout-20261211">Demo 共用装饰、文字样式与源码排版</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 资产 | 入口与行为 | 实现位置 |
| --- | --- | --- |
| Demo 共用装饰 | 59 个 Demo 源文件中的 71 处 `BoxDecoration` 调用接入 `DemoDecorations`，共 17 个方法（含内部阴影方法）及 1 个共用常量。`layoutGuide`、`networkError`、`popupSurface` 分别用于布局参考线、网络失败提示和弹层，`rounded`、`circle` 提供基础形状。工厂按页面当前的主题色、状态和尺寸比例值构建装饰。 | [装饰源码](../lib/pages/demos/demo_decorations.dart) · [Demo 目录说明](../lib/pages/demos/README.md) |
| Dart 文件组织 | 用语法树核对 896 个自维护 Dart 文件，前移 448 个实际顶层 `main()`。结构指令后写文件自述和适用的独立运行命令，随后是已有入口和其他声明。Dart `Map`、命名实参、命名 Record 字段和内嵌 JSON 的键值逐组换行。核对的 24 段内嵌 JSON 运行时内容逐字节一致，其中 23 段调整了源码排版。 | [主应用入口](../lib/main.dart) · [安全模型解码示例](../lib/pages/demos/Section@其他/Demo@安全模型解码/安全模型解码.dart) · [格式化配置](../analysis_options.yaml) |
| 全局文字样式 | 应用 `lib/` 内 350 处 `TextStyle` 调用迁移到 `AppTextStyles`，首页标题、悬浮时钟等具名样式沿用既有语义与主题颜色。可复用包沿自身主题与导出入口。 | [应用文字样式](../lib/commons/style/app_text_styles.dart) · [悬浮时钟](../lib/pages/demo_hub/home_floating_controls.dart) |
| 视口比例尺 | 应用从当前视图取得 `JobsDemoScale`，按用途换算自定义宽高、内外边距、圆角、图标、自绘尺寸和字号。表格保留设计基准值并在构建时换算。Foundation 与分页包复用现有比例尺，涵盖设置与空态、刷新提示、分页页脚、默认横向条目宽度以及图标、滚动文字和绘制细节。调用方显式传入的逻辑尺寸直接使用，系统约束、刷新触发距离、动画时间、物理像素与协议值保持原有单位。 | [尺寸入口](../lib/commons/style/app_sizes.dart) · [基础比例尺](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_scale.dart) · [分页实现](../JobsByPubs/JobsRefreshByPub/lib/src/jobs_refresh_load_list.dart) |

主应用、目录中的 Demo 和各自独立运行的入口沿用既有启动路径、路由与默认偏好。装饰、字体和尺寸随页面构建或视口变化计算，继续使用现有主题、语言和刷新设置及其持久化。改动使用既有包 API 和依赖。

- 样式和装饰专项覆盖首页标题、悬浮时钟、主题和绘制尺寸。Foundation 25 项及主工程刷新与几何 39 项通过，Foundation 与 Refresh 的包内分析均为 0 错误、0 警告。双向适配包 139 项 Widget 测试为同日较早批次已验结果。 [样式测试](../test/app_style_test.dart) · [装饰测试](../test/demo_decorations_test.dart) · [刷新测试](../test/jobs_refresh_upgrade_test.dart) · [Foundation 测试](../JobsByPubs/JobsDemoFoundationByPub/test)
- 主工程 824 项 Flutter 测试通过，2 项按现有配置跳过，均为需指定环境变量的截图采集。Dart 静态分析 0 错误、0 警告，保留 169 条 info 级提示。正式 `lib/main.dart` 的 Debug Flutter bundle 构建成功并生成 `kernel_blob.bin`。源码顺序、键值换行与紧凑导入复核覆盖 896 个自维护 Dart 文件。
- 可复用包继续独立消费。联系人索引的 App 调用已传入比例换算后的宽度。媒体网格、媒体来源弹层、头像和认证等独立包的内部默认值仍由各包提供。

## 二十二、<span id="jobs-flutter-utils-20261211">Flutter 工具本地包</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

十个工具实现从应用的 `lib/utils` 迁到 `JobsByPubs/JobsFlutterUtilsByPub`。主工程以相对 `path` 声明依赖，主页面、独立 Demo 和测试通过 `package:jobs_flutter_utils/jobs_flutter_utils.dart` 导入。检查了 JobsProds 的 Flutter 源码、包声明和锁文件，未找到使用旧实现的产品工程。[接入说明](../JobsByPubs/JobsFlutterUtilsByPub/README.md) · [公开入口](../JobsByPubs/JobsFlutterUtilsByPub/lib/jobs_flutter_utils.dart)

| 能力 | 行为、默认值与生命周期 |
| --- | --- |
| 页面安全区与图片占位 | `JobsSmartSafeArea` 默认处理四边，并从当前 `MediaQuery` 读未消费的内边距。`JobsSafeArea` 沿用 Scaffold 的键盘避让。首帧前的图片透明占位随首帧显示移除。 |
| 视口与导航观察 | 窗口监听从所在页面取得 `FlutterView` 并返回取消函数。主应用只在 Debug 挂载导航观察器，由现有导航宿主拥有实例。 |
| 值扩展与 Widget 操作 | 日期格式、数值截断、字符串转换、列表转行列及变换沿用已有行为。这些工具不持久化状态。 |

主题样式、Demo 专用扩展和带应用提示的历史工具仍归应用维护。[应用工具目录](../lib/utils/README.md)

- 已用一个改名且路径含空格的独立 Flutter 宿主离线解析新包，两个公开 API 用例验证值扩展、Widget 变换与组合、图片回调和路由观察器。主工程 Debug bundle 已构建，Dart 静态分析 0 错误、0 警告。安全区、视口监听和图片加载的 14 项专项测试通过。[安全区与视口用例](../test/iphone_duo_layout_test.dart) · [图片加载用例](../test/network_image_loading_test.dart)
- 主工程全量测试 824 项通过，2 项截图采集按现有配置跳过。目录回归覆盖 437 个已登记 Demo。[目录回归](../test/demo_toolbar_coverage_test.dart)

## 二十三、<span id="demo-sections-and-builder-20261212">Demo Section 目录与 Builder 教学</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 资产 | 入口、默认值与持久化 | 行为和实现 |
| --- | --- | --- |
| Section 目录 | 主应用首页保留已有分组顺序和已有布局偏好，Builder 教学加入顶层分组并默认折叠。 | 405 个原有 Demo 目录搬入对应 Section，跨组复用指向同一实现。搜索、最近使用和复制运行命令基于新的实际路径。 [分组目录](../lib/pages/demos/README.md) |
| Builder 教学 | 首页展开「Builder教学」后选择任一项。25 页均可使用各自的 `main()` 独立运行。 | Flutter 组件、GetX 组件和常见回调分别通过最小操作展示。样例状态随页面开启及退出建立和释放，变化留在当前演示会话。 [独立运行与教学次序](../lib/pages/demos/Section@Builder教学/README.md) |
| 依赖解析 | VS Code 与终端沿用 FVM 的项目 SDK。工作区使用现有锁定版本。 | 修复缺失的主工程 Pub 缓存和本地包的锁定 lint／UI 依赖。主工程严格解析锁文件成功，工作区静态分析为 0 错误、0 警告。 |

- 主工程 Debug bundle 构建成功。875 项测试通过，2 项按原条件跳过。目录测试覆盖首页展开分组、打开 Builder 页面并触发面板，50 项教学测试覆盖主要交互与全部 25 个独立入口。现有 437 个目录入口保留，合计 462 项。 [首页回归](../test/demo_hub_test.dart) · [入口覆盖](../test/demo_entry_coverage_test.dart) · [教学测试](../test/builder_teaching_test.dart)
- 检查 Flutter 资源声明、源码 URI、跨仓原生功能对照与 VS Code 运行路径。766 份 Markdown 目录通过本地转换验证。原生平台整包及模拟器启动属于后续独立验收范围。

## 二十四、<span id="native-scrolling">Flutter 原生滚动组件</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

「功能实验室 → Flutter 专属 Demo → 原生滚动组件」共 8 个独立页面。每页有 `main()`、问号说明和主题切换。首页长按条目可查看源码或复制命令。[按场景查看源码](../lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/README.md) · [目录登记](../lib/pages/demo_hub/native_scroll_teaching_catalog.dart)

| 入口 | 默认值和操作 | 状态与生命周期 |
| --- | --- | --- |
| [SingleChildScrollView](../lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@SingleChildScrollView单子组件滚动/single_child_scroll_view_demo.dart) | 默认纵向 Column，初始偏移为 0。切换横向 Row 回起点。拖动看偏移和滚动条，点起点立即返回，点终点平滑滚到底。问号可查看两种写法。 | 视图与滚动条共用 ScrollController，离页释放。偏移和方向不写入磁盘。 |
| ListView、GridView、PageView、RefreshIndicator | 列表 24 行、网格 36 格三列，分页从 A 开始，短列表从 A/B/C 下拉切换到 D/E/F。 | 从原生控件组迁入，四个 ID 沿用。增加本地条目让长屏也能滚动。分页控制器随页面释放，异步刷新在返回前检查 mounted。 |
| ListWheelScrollView | 00 到 59，初始选中 30。松手后居中，可按索引回到 30。 | 当前索引只在页面内保存，离页释放 FixedExtentScrollController。 |
| CustomScrollView、NestedScrollView | 前者将六格网格与 40 行列表放在同一视口。后者先显示 A，内层列表上滑时先收起共享页头，切换到 B 再返回观察原位置。 | 两个标签用 PageStorageKey 区分本路由内的滚动位置，控制器由组件树管理。保留「基础与布局」原有组合示例。 |

[目录恢复](../lib/pages/demo_hub/hub_catalog.dart)和[首页](../lib/pages/demo_hub/home_page.dart)兼容本地及服务端旧排序。置顶、最近使用、折叠与主题沿用既有偏好。可搜索组件名或 `UIScrollView`。鸿蒙适配补丁的 ListView 与 GridView 路径同步更新。

2026-12-19 使用项目 Flutter 3.50.3 在中文、空格路径副本完成主工程 Debug bundle 和 Web release 构建，主工程 926 项测试通过，互动和 OCR 两项可选截图测试按原条件跳过。另用真实字体渲染查看滚动页面。改动范围静态分析和 `git apply --check flutter.ohos.patch` 通过。[首页与搜索](../test/demo_hub_test.dart) · [8 个独立入口与交互](../test/native_scroll_teaching_test.dart) · [全目录说明和主题](../test/demo_toolbar_coverage_test.dart)。未进行手机、模拟器或鸿蒙整包运行验收。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
