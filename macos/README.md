# <span id="前言">macOS 桌面宿主</span>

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

> 当前总行数：13（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

保存桌面窗口、权限文件和工程构建配置。

## 一、<span id="contents">目录内容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [Runner](./Runner/README.md) · 应用窗口和宿主源码
- [RunnerTests](./RunnerTests/README.md) · 原生测试
- [Flutter](./Flutter/README.md) · Flutter 构建配置
- [Runner.xcodeproj](./Runner.xcodeproj/README.md) · 工程和共享 Scheme
- [Runner.xcworkspace](./Runner.xcworkspace/README.md) · 工作区
- [Podfile](./Podfile) · 原生依赖声明

**排查模块重复定义**。一键配置从工程根目录执行 `pod install --project-directory=macos`。[Podfile](./Podfile) 在 `macos/` 内调用 Flutter 的插件安装方法，让它按正确的相对路径识别 `Package.swift`。启用 Swift Package Manager 时，已由它接管的插件不再作为 Pod 安装。使用相同的依赖源和锁定版本时，在 `macos/` 执行 `pod install` 应生成相同的 [Podfile.lock](./Podfile.lock)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
