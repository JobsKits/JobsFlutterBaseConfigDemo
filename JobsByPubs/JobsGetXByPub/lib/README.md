# [**GetX**](https://pub.dev/packages/get) 依赖扩展源码

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、文件与入口](#contents)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：7（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

这里维护可跨应用使用的依赖扩展。具体业务类型和启动顺序由消费方定义。

## 一、<span id="contents">文件与入口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[jobs_getx.dart](./jobs_getx.dart) 导出 `JobsGetXAsync`，负责异步工厂、并发等待、失败重试与注销。导入 `package:jobs_getx/jobs_getx.dart` 后按[示例](../README.md#usage)使用。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
