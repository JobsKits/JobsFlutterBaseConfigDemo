# Builder 教学

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、上下文、布局与局部状态](#jobs-toc-heading-2)
- [二、监听、异步与动画](#jobs-toc-heading-3)
- [三、GetX 构建与依赖](#jobs-toc-heading-4)
- [四、按需构建列表与页面](#jobs-toc-heading-5)
- [五、独立运行](#jobs-toc-heading-6)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：44（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

用可独立运行的小例子学习 [**Flutter**](https://flutter.dev/) 和 [**GetX**](https://pub.dev/packages/get) 的 Builder。每页只展示相关 API 与观察结果，源码的中文注释说明回调何时执行、收到哪些参数。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、上下文、布局与局部状态 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 示例入口 | 运行时看什么 |
| --- | --- |
| [Builder](./Demo@Builder/Builder.dart) | 从子组件的位置找到当前页面的 Scaffold，再打开底部面板。 |
| [StatefulBuilder](./Demo@StatefulBuilder/StatefulBuilder.dart) | 在对话框里维护一个计数值，观察局部刷新。 |
| [LayoutBuilder](./Demo@LayoutBuilder/LayoutBuilder.dart) | 读取父组件给正文的宽度，按可用空间切换布局。 |
| [SliverLayoutBuilder](./Demo@SliverLayoutBuilder/SliverLayoutBuilder.dart) | 在自定义滚动区读取 Sliver 的尺寸与滚动约束。 |
| [OrientationBuilder](./Demo@OrientationBuilder/OrientationBuilder.dart) | 比较局部容器宽高，观察布局方向与屏幕方向可以不同。 |
| [DeviceOrientationBuilder](./Demo@DeviceOrientationBuilder/DeviceOrientationBuilder.dart) | 查看当前视图的横竖方向。 |

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、监听、异步与动画 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 示例入口 | 运行时看什么 |
| --- | --- |
| [ListenableBuilder](./Demo@ListenableBuilder/ListenableBuilder.dart) | 监听文本控制器，输入时更新字数。 |
| [ValueListenableBuilder](./Demo@ValueListenableBuilder/ValueListenableBuilder.dart) | 监听 ValueNotifier 的计数，直接从构建回调接收新值。 |
| [FutureBuilder](./Demo@FutureBuilder/FutureBuilder.dart) | 模拟一次异步读取，分别观察等待、完成和失败。 |
| [StreamBuilder](./Demo@StreamBuilder/StreamBuilder.dart) | 发送多次事件并持续展示最新一项。 |
| [AnimatedBuilder](./Demo@AnimatedBuilder/AnimatedBuilder.dart) | 监听 AnimationController，每帧用当前进度旋转同一个子组件。 |
| [TweenAnimationBuilder](./Demo@TweenAnimationBuilder/TweenAnimationBuilder.dart) | 改变目标比例，观察从当前画面平滑过渡到新比例。 |
| [RepeatingAnimationBuilder](./Demo@RepeatingAnimationBuilder/RepeatingAnimationBuilder.dart) | 播放或暂停一段来回循环的缩放动画。 |
| [DualTransitionBuilder](./Demo@DualTransitionBuilder/DualTransitionBuilder.dart) | 为同一个组件设置不同的进入与退出动画。 |

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">三、GetX 构建与依赖 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 示例入口 | 运行时看什么 |
| --- | --- |
| [GetBuilder](./Demo@GetBuilder/GetBuilder.dart) | 修改控制器的普通字段，再用 update 通知订阅者。 |
| [MixinBuilder](./Demo@MixinBuilder/MixinBuilder.dart) | 在同一块界面同时读取普通字段和 Rx 值。 |
| [ValueBuilder](./Demo@ValueBuilder/ValueBuilder.dart) | 用 ValueBuilder 保存局部布尔值并更新开关。 |
| [SimpleBuilder](./Demo@SimpleBuilder/SimpleBuilder.dart) | 体验 GetX 接收 BuildContext 的低层构建入口。 |
| [BindingsBuilder](./Demo@BindingsBuilder/BindingsBuilder.dart) | 先登记一个工厂，观察首次查找依赖时才创建实例。 |
| [GetX](./Demo@GetX/GetX.dart) | 从 GetX 回调取得控制器，读取其中的 Rx 值。 |
| [Obx](./Demo@Obx/Obx.dart) | 已有响应值时，用 Obx 在局部读取并显示。 |
| [ObxValue](./Demo@ObxValue/ObxValue.dart) | 把已有的 RxBool 传给 ObxValue，用回调收到的对象读写状态。 |
| [StateMixinObx](./Demo@StateMixinObx/StateMixinObx.dart) | 用 controller.obx 按加载、成功、空内容和失败状态构建。 |

## <span id="jobs-toc-heading-5" data-jobs-toc="v2">四、按需构建列表与页面 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 示例入口 | 运行时看什么 |
| --- | --- |
| [ListView.builder](./Demo@ListView.builder/ListView.builder.dart) | 滚动按需构建的列表，查看 itemBuilder 的索引用法。 |
| [PageRouteBuilder](./Demo@PageRouteBuilder/PageRouteBuilder.dart) | 分开定义目标页内容和路由过渡动画。 |

## <span id="jobs-toc-heading-6" data-jobs-toc="v2">五、独立运行 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

每项都有自己的 `main()`，可以从主应用首页的「Builder 教学」进入，也可以在工程根目录运行源码。下方以 `FutureBuilder` 为例，其它命令写在各示例文件头。

```shell
flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@FutureBuilder/FutureBuilder.dart'
```

- `Builder`、`FutureBuilder` 等是组件。点按操作时，先看谁持有数据，再找相应的构建回调。
- `ListView.builder` 是构造函数，`itemBuilder` 是传给它的函数。类型别名 `WidgetBuilder` 描述类似函数的参数和返回值。
- `BindingsBuilder` 执行依赖登记，业务页面通过查找取得实例。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
