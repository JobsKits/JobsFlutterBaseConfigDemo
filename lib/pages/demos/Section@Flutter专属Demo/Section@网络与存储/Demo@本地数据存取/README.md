# <span id="前言">本地数据存取</span>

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

「本地数据存取」的示例源码和配套资源。标有独立运行命令的 Dart 文件可直接作为 Flutter 入口。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、目录内容 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [app_json_serializable.dart](<app_json_serializable.dart>) 约定可交给本地缓存保存的对象如何转换成 JSON 字段。
- [locale_notifier.dart](<locale_notifier.dart>) 维护当前语言设置，并通知依赖该设置的界面重建。
- [sp_util.dart](<sp_util.dart>) 封装 SharedPreferences 对数值、列表和 JSON 对象的本地读写。
- [Storage.dart](<Storage.dart>) 定义并封装用户资料的本地存取。
- [StorageHelperDemo.dart](<StorageHelperDemo.dart>) 写入和读取本地样例，观察键值存储如何在不同访问时机恢复数据。
- [user_info.dart](<user_info.dart>) 定义「本地数据存取」使用的 UserInfo 数据字段及 JSON 转换。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
