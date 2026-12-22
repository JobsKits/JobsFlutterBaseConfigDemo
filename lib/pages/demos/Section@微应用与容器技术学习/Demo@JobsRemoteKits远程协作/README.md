# JobsRemoteKits 离线授权与坐标练习

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、独立运行](#jobs-toc-heading-2)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：11（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

在首页「微应用与容器技术学习」进入 JobsRemoteKits。先在只看状态点击桌面，验证输入被拦截。申请控制后可拒绝或允许 30 秒。允许时点击画布核对坐标，收回后再次点击应被拦截。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、独立运行 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在工程根目录执行以下命令。

```sh
flutter run -d chrome -t 'lib/pages/demos/Section@微应用与容器技术学习/Demo@JobsRemoteKits远程协作/jobs_remote_kits.dart'
flutter test test/swift_demo_directory_test.dart test/data_parity_test.dart
```

[入口](./jobs_remote_kits.dart)加载应用内的[单文件资源](./index.html)，由[浏览器沙箱](./browser.dart)或[原生 WebView](./native.dart)运行。不支持 WebView 的平台显示提示。更新时使用 JobsRemoteKits 生成的 `Demo/Embedded/index.html`，按原文件字节核对。仅在简体中文练习桌面操作，不申请录屏及系统控制权限。

[**Flutter**](https://flutter.dev/) 网页构建采用默认 JavaScript 模式。宿主依赖的旧网页接口影响宿主自身的 WebAssembly 预检，内嵌核心可独立运行。移动端原生容器和真机另验。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
