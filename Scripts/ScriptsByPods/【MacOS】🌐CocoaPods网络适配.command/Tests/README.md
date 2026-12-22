# <span id="前言">CocoaPods 网络适配测试</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、目录内容](#contents)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：9（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

验证下载回退、网络适配和工程配置接入。

## 一、<span id="contents">目录内容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [download_fallback_test.rb](./download_fallback_test.rb) · 下载失败后的回退
- [network_test.rb](./network_test.rb) · 网络配置与恢复
- [podfile_integration_test.rb](./podfile_integration_test.rb) · 在隔离目录验证 Podfile 的网络、归档、选源顺序和仅 iOS 启用的下载回退参数。默认验证 iOS，设置 `JOBS_PODFILE` 为 macOS Podfile 的路径可核对另一端。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
