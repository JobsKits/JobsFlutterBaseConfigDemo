# Flutter 原生滚动组件

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、按场景选组件](#jobs-toc-heading-2)
- [二、独立运行](#jobs-toc-heading-3)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：20（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

从「功能实验室 → Flutter 专属 Demo → 原生滚动组件」进入。熟悉 iOS `UIScrollView` 的话，先打开 [SingleChildScrollView](./Demo@SingleChildScrollView单子组件滚动/README.md) 对照内容、视口和偏移量。滚动后点右上手机按钮，切换风格时滚动条外观随之变化，当前位置保留。也可以在首页搜索 `UIScrollView`。每个示例都有独立的 `main()` 和中文说明，数据来自本地。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、按场景选组件 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 使用场景 | 示例源码 | 操作 |
| --- | --- | --- |
| [单子组件滚动](./Demo@SingleChildScrollView单子组件滚动/README.md) | [SingleChildScrollView](./Demo@SingleChildScrollView单子组件滚动/single_child_scroll_view_demo.dart) | 切换 Column 和 Row，查看示例写法、滚动条和偏移量，试用起点与终点。 |
| [线性滚动列表](./Demo@ListView线性滚动列表/README.md) | [ListView](./Demo@ListView线性滚动列表/list_view_demo.dart) | 上下滚动 24 行，观察固定行高和内边距。 |
| [网格滚动列表](./Demo@GridView网格滚动列表/README.md) | [GridView](./Demo@GridView网格滚动列表/grid_view_demo.dart) | 滚动 36 个数字格，观察固定三列与宽高比。 |
| [整页滑动](./Demo@PageView整页滑动/README.md) | [PageView](./Demo@PageView整页滑动/page_view_demo.dart) | 横向滑动三个页面，查看整页吸附和页码回调。 |
| [滚轮选择](./Demo@ListWheelScrollView滚轮选择/README.md) | [ListWheelScrollView](./Demo@ListWheelScrollView滚轮选择/list_wheel_scroll_view_demo.dart) | 上下拨动后松手，再点「回到 30」按索引定位。 |
| [组合滚动](./Demo@CustomScrollView组合滚动/README.md) | [CustomScrollView](./Demo@CustomScrollView组合滚动/custom_scroll_view_demo.dart) | 从六格网格拖到四十行列表，观察不同 Sliver 如何共用一个视口。 |
| [嵌套滚动](./Demo@NestedScrollView嵌套滚动/README.md) | [NestedScrollView](./Demo@NestedScrollView嵌套滚动/nested_scroll_view_demo.dart) | 收起共享页头，切换 A、B 列表，观察各自的阅读位置。 |
| [原生下拉刷新](./Demo@RefreshIndicator原生下拉刷新/README.md) | [RefreshIndicator](./Demo@RefreshIndicator原生下拉刷新/refresh_indicator_demo.dart) | 从短列表顶部下拉，等本地数据在两组字母间切换。 |

`RefreshIndicator` 包在滚动视图外层，负责响应下拉手势。其他页面分别演示如何组织和滚动内容。需要按索引创建长列表时，另见 [Builder 教学](../../Section@Builder教学/README.md)。

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、独立运行 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在工程根目录执行下列命令。其他页面的运行命令写在各自源码头部，首页长按条目也能复制。

```shell
flutter run -t 'lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@SingleChildScrollView单子组件滚动/single_child_scroll_view_demo.dart'
flutter test test/native_scroll_teaching_test.dart
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
