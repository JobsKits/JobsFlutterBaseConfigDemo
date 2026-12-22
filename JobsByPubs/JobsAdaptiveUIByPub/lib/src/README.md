# <span id="前言">JobsAdaptiveUIByPub/lib/src</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、目录内容](#jobs-toc-heading-2)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：46（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

维护按平台切换应用壳、页面路由及控件样式的内部实现。需要公开使用的能力由上一层的包入口统一导出。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、目录内容 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [`app_ui.dart`](./app_ui.dart) · 为 UI 包的 App 壳和页面路由提供跨平台适配，并共用主题映射
- [`autocomplete_ui.dart`](./autocomplete_ui.dart) · 把自动补全输入和候选项列表适配到 iOS 控件
- [`badge_chip_ui.dart`](./badge_chip_ui.dart) · 为徽标和不同用途的标签按钮提供 iOS 样式
- [`collection_ui.dart`](./collection_ui.dart) · 适配列表项、列表区域、卡片和滚动条
- [`control_buttons.dart`](./control_buttons.dart) · 适配文字、图标、浮动按钮和其他常见按钮
- [`control_list_tiles.dart`](./control_list_tiles.dart) · 适配带开关、复选框和单选框的整行选项
- [`control_selection.dart`](./control_selection.dart) · 适配复选框、单选框和分段选择控件
- [`control_text_fields.dart`](./control_text_fields.dart) · 适配两套 UI 的文本输入框及其常见设置
- [`control_ui.dart`](./control_ui.dart) · 组织基础控件扩展，并实现开关、滑块和进度指示适配
- [`cupertino_date_modes.dart`](./cupertino_date_modes.dart) · 在 Material 页面提供 iOS 日期选择器的日期与时间选项
- [`dialog_ui.dart`](./dialog_ui.dart) · 适配警告框、普通对话框、操作菜单及其中的按钮
- [`disclosure_ui.dart`](./disclosure_ui.dart) · 适配可展开列表项和长按上下文菜单
- [`dropdown_input_ui.dart`](./dropdown_input_ui.dart) · 适配下拉选项、输入控制与表单校验
- [`form_ui.dart`](./form_ui.dart) · 适配文本表单、搜索框和表单分组
- [`get_app_ui.dart`](./get_app_ui.dart) · 为 GetX 应用壳选择平台样式，并沿用其路由和依赖管理
- [`information_ui.dart`](./information_ui.dart) · 适配关于、许可证、账号栏和常见导航图标
- [`input_surface_ui.dart`](./input_surface_ui.dart) · 适配搜索栏、搜索建议界面和搜索控制器
- [`interaction_ui.dart`](./interaction_ui.dart) · 适配文本选择、触摸反馈、提示和承载控件的界面
- [`menu_ui.dart`](./menu_ui.dart) · 适配菜单栏、子菜单、分隔线和选择型菜单项
- [`modal_feedback_notices.dart`](./modal_feedback_notices.dart) · 在 iOS 风格界面适配短提示、操作按钮和横幅
- [`modal_feedback_routes.dart`](./modal_feedback_routes.dart) · 适配对话框和底部弹层的路由，并保留关闭时的返回值
- [`modal_feedback_ui.dart`](./modal_feedback_ui.dart) · 组织弹窗与反馈扩展，并提供对话框和弹层的适配
- [`navigation_parts_ui.dart`](./navigation_parts_ui.dart) · 适配导航目的地、可滚动页签和伸缩导航栏的子组件
- [`navigation_tabs_ui.dart`](./navigation_tabs_ui.dart) · 适配底部导航栏、顶部标签和各标签页的独立导航
- [`navigation_ui.dart`](./navigation_ui.dart) · 适配页面容器、导航栏、抽屉和侧边导航
- [`panel_ui.dart`](./panel_ui.dart) · 适配可展开面板和分组内容区域
- [`picker_ui.dart`](./picker_ui.dart) · 适配年、日、日期范围、时间和倒计时选择器
- [`platform.dart`](./platform.dart) · 按目标平台选择 UI 风格，允许预览时用 `withJobsUiPlatform` 局部指定平台
- [`presentation_ui.dart`](./presentation_ui.dart) · 适配主题、分隔线、头像、返回按钮和常见外观控件
- [`range_slider_ui.dart`](./range_slider_ui.dart) · 用 iOS 风格实现可调起点和终点的区间滑块
- [`refresh_ui.dart`](./refresh_ui.dart) · 适配 Material 与 Cupertino 的下拉刷新，并保留滚动内容
- [`scroll_interaction_ui.dart`](./scroll_interaction_ui.dart) · 适配轮播、可拖动排序列表和网格项
- [`sdk_app_ui.dart`](./sdk_app_ui.dart) · 为 Flutter SDK 的 MaterialApp 和 CupertinoApp 提供双向适配
- [`selection_surface_ui.dart`](./selection_surface_ui.dart) · 适配滚轮选择器、下拉按钮和弹出选项菜单
- [`slot_ui.dart`](./slot_ui.dart) · 为下拉选项、弹出菜单项和分隔线保留父控件需要的类型
- [`stepper_ui.dart`](./stepper_ui.dart) · 为分步骤表单提供 iOS 风格及上一步和下一步操作
- [`structural_ui.dart`](./structural_ui.dart) · 适配选择遮罩、输入装饰、局部主题和消息显示作用域
- [`table_ui.dart`](./table_ui.dart) · 适配数据表、排序和分页表格的显示与交互
- [`text_selection_ui.dart`](./text_selection_ui.dart) · 适配文字选择菜单、拼写检查操作和放大镜
- [`transition_ui.dart`](./transition_ui.dart) · 适配页面切换动画、键盘焦点提示和文字放大镜

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
