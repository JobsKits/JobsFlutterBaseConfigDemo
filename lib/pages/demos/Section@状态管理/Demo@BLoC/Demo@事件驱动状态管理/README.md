# <span id="前言">事件驱动状态管理</span>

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

> 当前总行数：10（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

「事件驱动状态管理」的示例源码和配套资源。标有独立运行命令的 Dart 文件可直接作为 Flutter 入口。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、目录内容 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [BLoC.dart](<BLoC.dart>) 向 BLoC 发送计数事件，观察事件处理产生的新状态及其渲染。
- [CounterBloc.dart](<CounterBloc.dart>) 接收计数事件并发出更新后的计数状态。
- [CounterEvent.dart](<CounterEvent.dart>) 定义「事件驱动状态管理」中交给状态控制器处理的事件。
- [CounterState.dart](<CounterState.dart>) 定义「事件驱动状态管理」页面可展示的状态及其数据。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
