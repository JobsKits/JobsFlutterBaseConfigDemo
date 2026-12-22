# <span id="前言">JobsMobileDB 离线消息演示</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

## 🔥 前言

> 当前总行数：8（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

从首页「数据库 → 原生数据库 → JobsMobileDB」进入[演示页](./jobs_mobile_db.dart)。默认打开 A 的明文样例库。[应用清单](../../../../../../pubspec.yaml)通过相对路径引入[本地包](../../../../../../JobsByPubs/JobsMobileDBByPub/README.md)，页面调用[公开接口](../../../../../../JobsByPubs/JobsMobileDBByPub/lib/jobs_mobile_db.dart)。点「生成 1,000 条」「离线发送」，退出应用再打开，核对总数 1,001、待发 1、已发送 0。点「确认两次」，待发归零且已发送只有 1 条。翻到第二页检查首条编号 951，末页只剩一条。

## 一、<span id="账号隔离与平台验证">账号隔离与平台验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **账号和回滚**　切换 B 不显示 A 的历史消息。回滚会故意重复写入同一主键，失败后复查条数。重置须二次确认，仅清空当前账号样例。万条测试用单独的库，保留屏幕上的消息。
- **移动端**　[原生入口](../../../../../../JobsByPubs/JobsMobileDBByPub/lib/src/bridge_native.dart)用 [**Dart**](https://dart.dev) 独立执行单元调用 [**C**](https://www.open-std.org/jtc1/sc22/wg14/) 接口。[**iOS**](https://developer.apple.com/ios/) 链接本地静态框架，[**Android**](https://developer.android.com/) 按处理器架构加载动态库。样例保存在应用支持目录。退出页面后忽略迟到结果。
- **浏览器**　[网页入口](../../../../../../JobsByPubs/JobsMobileDBByPub/lib/src/bridge_web.dart)按需加载同源 [**WebAssembly**](https://webassembly.org/) 和 [**Worker**](https://developer.mozilla.org/en-US/docs/Web/API/Worker)，使用 [**OPFS**](https://developer.mozilla.org/en-US/docs/Web/API/File_System_API/Origin_private_file_system)。在支持 [**JSPI**](https://v8.dev/blog/jspi) 的浏览器上使用 HTTPS 或 localhost。清除此站点数据将丢失本地样例。

在项目根目录运行 `flutter test test/jobs_mobile_db_test.dart test/native_inventory_test.dart` 检查目录与按钮行为。迁移后的[构建记录](../../../../../../.项目相关报告/JobsMobileDB/Package.json)和[浏览器回读](../../../../../../.项目相关报告/JobsMobileDB/PackageBrowser.json)单列。原数据库操作记录、源码快照及校验清单见[验证目录](../../../../../../.项目相关报告/JobsMobileDB/)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
