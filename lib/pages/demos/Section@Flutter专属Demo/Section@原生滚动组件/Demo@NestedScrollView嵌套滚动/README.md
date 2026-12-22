# NestedScrollView 嵌套滚动

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、观察内外层协作](#jobs-toc-heading-2)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：8（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[独立入口与页面源码](./nested_scroll_view_demo.dart) 演示 A、B 两个标签如何共用一个折叠页头，分别记录各自的阅读位置。文件头附工程根目录下的运行命令。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、观察内外层协作 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

1、在 A 列表向上拖，观察外层页头先收起，标签栏留在上方。继续拖动，内层列表接着滚动。每个列表设置 `primary: true`，接入 `NestedScrollView` 提供的控制器。

2、记下 A 顶部可见的行号。切到 B 滚动几行，再切回 A 核对位置。两页用不同的 `PageStorageKey` 区分偏移量，退出 Demo 后不保存到磁盘。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
