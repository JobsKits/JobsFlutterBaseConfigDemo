# <span id="前言">友盟统计与崩溃</span>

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

> 当前总行数：13（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

「友盟统计与崩溃」的示例源码和配套资源。标有独立运行命令的 Dart 文件可直接作为 Flutter 入口。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、目录内容 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [umeng_demo.dart](<umeng_demo.dart>) 通过已配置的友盟 SDK 查看统计和崩溃能力的初始化与事件入口。
- [umeng_demo_config.dart](<umeng_demo_config.dart>) 记录示例 SDK 的应用配置、渠道与事件标识。
- [umeng_demo_page.dart](<umeng_demo_page.dart>) 提供友盟授权、初始化、统计和异常演示的操作界面。
- [umeng_demo_sdk_client.dart](<umeng_demo_sdk_client.dart>) 定义统计和异常上报示例共用的 SDK 调用接口。
- [umeng_demo_sdk_native.dart](<umeng_demo_sdk_native.dart>) 接入原生端友盟插件，提供统计和异常上报能力。
- [umeng_demo_sdk_stub.dart](<umeng_demo_sdk_stub.dart>) 为缺少原生友盟插件的平台提供不可用状态。
- [umeng_demo_service.dart](<umeng_demo_service.dart>) 在用户同意后初始化友盟，记录事件，并面向示例展示调用结果。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
