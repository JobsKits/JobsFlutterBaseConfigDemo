# JobsContactIndex

## 🔥 <span id="前言">前言</span>

> 当前总行数：7（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

`JobsContactIndex` 接收分组顺序、可跳转分组和当前选中分组。`alphabet` 预设 A–Z 和 #。索引在可用区域内竖直居中，每项最多 16 逻辑像素，窗口较矮时等比分配空间。手指点按、连续拖动和辅助功能激活通过回调交给页面滚动。当前字母以 1.15 倍显示，离开该分组后恢复原大小。

## 一、<span id="usage">联系人头像与示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`jobsContactAvatarGlyph(name)` 提取去除首尾空白后的第一个完整字符，保留汉字、数字和组合 Emoji，空名称显示 #。

`jobsContactAvatarBackground(name)` 将规范化后的姓名按 UTF-8 计算 FNV-1a，匹配原生工程同一套 10 色盘。空姓名使用最后一色，字形使用白色。

基础工程的「原生能力对齐 → 联系人字母索引」展示列表与索引双向定位，以及圆形头像。点按头像和整行均显示联系人名称，并可通过 `ContactIndexDemo.onContactTap` 接入后续操作。[Demo](../../lib/pages/demos/Section@实用UI@Sys/Demo@联系人字母索引/联系人字母索引.dart)

目录说明见 [lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
