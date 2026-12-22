# ListWheelScrollView 滚轮选择

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、观察吸附与定位](#jobs-toc-heading-2)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：8（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[独立入口与页面源码](./list_wheel_scroll_view_demo.dart) 用 00 到 59 演示定高滚轮。初始居中项为 30，顶部显示当前索引。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、观察吸附与定位 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

1、上下拨动数字。每项高度由 `itemExtent` 决定，`onSelectedItemChanged` 把经过中心的索引传回页面。

2、松手时，`FixedExtentScrollPhysics` 让数字停在中心。点击「回到 30」，`FixedExtentScrollController.animateToItem` 直接按索引定位。退出时释放控制器，再次进入从 30 开始。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
