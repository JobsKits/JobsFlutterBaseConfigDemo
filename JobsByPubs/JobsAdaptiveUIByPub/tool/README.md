# <span id="前言">JobsAdaptiveUIByPub/tool</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、目录内容](#jobs-toc-heading-2)
- [二、复核覆盖范围](#jobs-toc-heading-3)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：10（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

放适配包维护工具。控件清点脚本读取导出符号并整理 `.ui` 覆盖情况。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、目录内容 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [`widget_inventory.dart`](./widget_inventory.dart) · 统计并整理 Flutter 控件与现有适配扩展的覆盖情况
- [`widget_inventory_exceptions.json`](./widget_inventory_exceptions.json) · 记录由主题、属性作用域、菜单快捷键绑定和兼容桥接承担的类

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、复核覆盖范围 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在包根目录运行 `flutter pub get --enforce-lockfile` 后，使用 `dart run tool/widget_inventory.dart` 生成逐类清单。结果中的 `direct` 是公开扩展直接接收的类型，`inherited` 是通过父类扩展接入的类型，`noGetter` 是当前没有公开 `.ui` 的类型。`dart run tool/widget_inventory.dart --verify` 会检查最后一组，新增未审计类或过期例外会返回非零退出码。

主题与属性作用域继续向对应控件提供上下文配置。菜单快捷键标签依赖其所属菜单的键盘处理。兼容桥接负责两代 Flutter 组件间的继承环境。字段转换与兼容变体由[实现说明](../README.md#coverage)和[测试](../test/)覆盖。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
