# <span id="前言">Flutter和原生Native的交互</span>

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

> 当前总行数：12（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

三个示例使用同一组 iOS 场景。可以从 Flutter 打开 UIKit 页面，从 UIKit 页面推入一个完整 Flutter 页面，也可以把 Flutter 界面嵌进 UIKit 页面的指定位置。请在 iOS 真机或模拟器中操作。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、目录内容 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [native_channel_demo.dart](<native_channel_demo.dart>) 组装三种原生通道教学页，并根据启动路由打开独立引擎中的承载页。
- [native_channel_surface.dart](<native_channel_surface.dart>) 绘制原生窗口中的 Flutter 页面或嵌入区域，并收发通道消息。
- [native_channel_transport.dart](<native_channel_transport.dart>) 统一三种 Flutter 平台通道的通信，区分主引擎和原生承载的独立引擎。
- [BasicMessageChannel](<BasicMessageChannel/README.md>) 双向发送消息并等待回复，使用 `StandardMessageCodec`。
- [EventChannel](<EventChannel/README.md>) 订阅 iOS 发来的连续事件，打开原生页面会用到配套方法通道。
- [MethodChannel](<MethodChannel/README.md>) 调用对方的具名方法，处理返回值或错误。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
