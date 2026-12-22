# 主题与样式

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、文件与目录](#contents)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：11（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

这里封装可复用的视觉规则。业务页用 `context.appColors.warning.foreground` 一类固定写法读取语义色，主题层负责匹配当前的白天或黑夜配色。

## 一、<span id="contents">文件与目录</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `app_theme.dart` 组装明暗主题。`app_colors.dart` 提供成功、失败、警告、危险等语义色。
- `app_fonts.dart` 定义字体。`app_radii.dart` 定义圆角。`app_sizes.dart` 定义间距、标准尺寸和缩放入口。
- `app_decorations.dart` 封装在多个页面复用的背景、描边、圆角组合，例如 `AppDecorations.status(context.appColors.error)`。单个页面专用的布局和视觉处理放在该页面。
- [`app_text_styles.dart`](./app_text_styles.dart) 提供常用字重、字体及文字样式。需要字号的页面通过 `AppSizes.scaleOf(context)` 读取当前窗口比例。
- `index.dart` 统一导出以上样式接口。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
