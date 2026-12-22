# <span id="前言">iOS 工程脚本</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、依赖管理](#jobs-toc-heading-2)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：8（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

本目录与 [Runner 工作区](../Runner.xcworkspace/) 同级，保存 [**Xcode**](https://developer.apple.com/xcode/) Behaviors 通过工作区相对路径调用的脚本。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、依赖管理 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [ScriptsByPods](./ScriptsByPods/README.md) 提供 Pod Install 和 Pod Update 两个入口。换机时保留同名脚本包、可执行权限与相对目录。
- [Podfile](../Podfile) 仍从项目根的 [Scripts/ScriptsByPods](../../Scripts/ScriptsByPods/README.md) 加载网络适配与选源模块。移动项目时保留这两层目录。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
