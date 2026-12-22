# CustomScrollView 组合滚动

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、观察滚动与布局](#jobs-toc-heading-2)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：8（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[独立入口与页面源码](./custom_scroll_view_demo.dart) 演示如何让普通标题、网格和列表沿同一条纵轴滚动。文件头附工程根目录下的运行命令。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、观察滚动与布局 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

1、从 G1 向上拖。标题和六个格子一起滚走，接着可以连续浏览 L1 到 L40。反向拖回顶部，网格重新出现。

2、对照 `slivers` 的顺序。两个标题用 `SliverToBoxAdapter` 包住普通 `ListTile`，网格用 `SliverGrid.builder` 排成三列，列表用 `SliverList.builder` 按需构建行。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
