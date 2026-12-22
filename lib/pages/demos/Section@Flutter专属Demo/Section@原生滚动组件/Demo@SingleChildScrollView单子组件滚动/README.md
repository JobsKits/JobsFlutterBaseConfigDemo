# SingleChildScrollView 单子组件滚动

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、一个 child 如何排列多个组件](#jobs-toc-heading-2)
- [二、控制滚动位置](#jobs-toc-heading-3)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：18（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

打开[独立入口](./single_child_scroll_view_demo.dart)，先上下拖动卡片，再点「横向 · Row」左右拖动。顶部示例随方向变化，右上角问号可查看两种写法。底部 `offset` 对应 `UIScrollView.contentOffset` 在当前滚动轴上的分量，单位是逻辑像素。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、一个 child 如何排列多个组件 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

把同一组 `items` 交给 `Column` 或 `Row`。默认纵向滚动，横向时同步改变滚动轴和子项排列方向。

```dart
SingleChildScrollView(
  child: Column(children: items),
)
```

```dart
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(children: items),
)
```

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、控制滚动位置 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 外层 `Flexible` 给视口有限高度。内部 `Column` 沿滚动方向可以自由长高，直接在其中使用 `Expanded` 会缺少可分配的有限高度。
- `Scrollbar` 和滚动视图共用一个 `ScrollController`。拖动时 `ListenableBuilder` 只更新偏移读数。
- 切换方向或点「起点」调用 `jumpTo(0)`。点「终点」时读取布局后的 `maxScrollExtent`，再用 `animateTo` 平滑滚动。退出时释放控制器。
- 这个写法会一次创建所有卡片。数据量大时参考 [ListView.builder](../../../Section@Builder教学/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
