# 通知图标来源

## 🔥 <span id="前言">前言</span>

> 当前总行数：4（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

通知 small icon 使用 [Google Material Icons notifications](https://github.com/google/material-design-icons/blob/master/src/social/notifications/materialicons/24px.svg)，Apache 2.0 许可见同目录 LICENSE。先检索 iconfont，未取得可追溯且适配 Android small icon 的明确资源后，使用官方源。

## 一、<span id="assets">资源格式与平台适配</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

SVG 保留官方路径；Android VectorDrawable 使用相同 pathData，由系统渲染为通知所需的单色前景。运行时只引用本地 ic_jobs_notification，不加载网络图片。App备用图标另从既有 Swift 工程的四个 JobsAlternateIcon 资源原样复用。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
