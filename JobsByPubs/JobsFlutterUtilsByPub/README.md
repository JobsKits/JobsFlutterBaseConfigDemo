# <span id="前言">JobsFlutterUtilsByPub</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、接入](#usage)
- [二、能力与生命周期](#contents)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：16（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

本地 Flutter 包，提供基础值扩展、视口与路由观察、安全区、Widget 组装和图片透明占位。

## 一、<span id="usage">接入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

将包放到消费工程的 `JobsByPubs` 下，按实际位置声明相对路径。

```yaml
dependencies:
  jobs_flutter_utils:
    path: ./JobsByPubs/JobsFlutterUtilsByPub
```

```dart
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart'
    show DateTimeFormatExt, JobsSmartSafeArea;
```

## 二、<span id="contents">能力与生命周期</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 基础值扩展处理日期格式、数值截断及字符串转换。Widget 扩展负责列表转行列和旋转、平移、缩放。
- `JobsSafeArea` 和 `JobsSmartSafeArea` 根据当前 `MediaQuery` 处理系统边缘留白，支持嵌套。`jobsImageFrameBuilder` 在图片首帧到来前提供透明占位。
- `JobsScreenListener(context)` 返回取消监听的函数，由调用方在页面释放时调用。`GlobalRouteObserver` 由宿主创建并挂载于 Navigator。
- 公开入口在 [lib](./lib/README.md)。实现依赖由 [pubspec.yaml](./pubspec.yaml) 声明。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
