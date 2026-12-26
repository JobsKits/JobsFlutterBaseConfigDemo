# <span id="前言">jobs_refresh_load</span>

## 🔥 前言

> 当前总行数：113（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**分页刷新与加载**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_refresh_load/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

让刷新和追加请求互斥，失败后保留已加载内容和当前页码。

**适用环境**　`jobs_refresh_load 0.0.1` · `Dart >=3.3.0 <4.0.0 · Flutter >=3.19.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[jobs_demo_foundation](../JobsDemoFoundationByPub/官网/index.html)、[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_refresh_load:
    path: JobsByPubs/JobsRefreshByPub
```

**调用示例**　在 State 中持有控制器，交给 JobsRefreshLoadList，在 dispose 中释放。示例第二页返回空列表。

```dart
import 'package:jobs_refresh_load/jobs_refresh_load.dart';

final controller = JobsRefreshLoadController<String>(
  pageSize: 2,
  fetchPage: (page, size) async {
    return page == 1 ? ['第一项', '第二项'] : <String>[];
  },
);
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_refresh_load"]
  P --> A["JobsRefreshLoadController"]
  A --> B["按页请求数据"]
  P -.-> D["jobs_demo_foundation · material_ui"]
```

**关键流程图**

```mermaid
flowchart LR
  A["滚动触及边缘"] --> B["JobsRefreshLoadController"] --> C["按页请求数据"] --> D["追加或结束加载"]
```

**数据库与版本**　传入 historyKey 时由基础包通过 shared_preferences 分别记录刷新和加载时间，列表数据由宿主管理，不独立建业务库。

**工程评分 · 接入就绪度 100/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | lib/jobs_refresh_load.dart 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsRefreshByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 2 项，失败 0，跳过 0。分页失败后重试及销毁后忽略延迟响应，仅计直接调用控制器的用例。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。点击刷新再加载，按页请求本地数据，追加第二页结果并结束加载。 |
<!-- /component-guide -->

一个使用本仓公共基础包的[**Flutter**](https://flutter.dev/)分页组件，提供：

- `JobsRefreshLoadController<T>`：分页刷新 / 加载更多控制器
- `JobsRefreshLoadList<T>`：全局默认／Jobs样式、横纵刷新和加载、空态、首屏loading、footer、分隔符和主题斑马纹

## 安装 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

本包随工程以本地 `path` 依赖使用，`publish_to: none` 与同类公共包一致；开源源码不依赖发布到 pub.dev。

### 本地 path 依赖 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在你的宿主项目 `pubspec.yaml` 里添加：

```yaml
dependencies:
  jobs_refresh_load:
    path: ./JobsByPubs/JobsRefreshByPub
```

然后执行：

```bash
flutter pub get
```

## 使用 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`scrollDirection`默认纵向，横向传`Axis.horizontal`，支持`reverse`；横向条目默认宽220，可调`horizontalItemExtent`。默认达到边缘后继续拖动并松手加载，`autoLoadMore: true`可恢复距离尾部200像素的自动预取；自动预取不响音／触觉。刷新与加载共用互斥状态，失败不改变页码或原数据，重试仍请求同一页，销毁后不通知。

控制器可传`historyKey`独立保存上次刷新／加载时间，首次无记录、失败不推进；键和反馈机制复用[Foundation](../JobsDemoFoundationByPub/README.md)。`lastRefreshedAt`、`lastLoadedAt`、`error`及`edgeController`可供宿主观察。空列表保留完整空态／重载，普通footer始终提示状态和上次加载时间；无更多由返回条数与`pageSize`确定，刷新成功可重新启用加载。

```dart
import 'package:flutter/material.dart';
import 'package:jobs_refresh_load/jobs_refresh_load.dart';

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() {
    return _DemoPageState();
  }
}

class _DemoPageState extends State<DemoPage> {
  late final JobsRefreshLoadController<String> controller;

  @override
  void initState() {
    super.initState();
    controller = JobsRefreshLoadController<String>(
      historyKey: 'example-products',
      pageSize: 20,
      fetchPage: (page, pageSize) async {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (page > 3) {
          return <String>[];
        }
        return List.generate(
          pageSize,
          (index) {
            return 'item ${(page - 1) * pageSize + index + 1}';
          },
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('jobs_refresh_load demo')),
      body: JobsRefreshLoadList<String>(
        controller: controller,
        scrollDirection: Axis.vertical,
        zebra: true,
        itemBuilder: (context, item, index) {
          return ListTile(title: Text(item));
        },
        separatorBuilder: (_, __) {
          return const Divider(height: 1);
        },
      ),
    );
  }
}
```

## 发布到 pub 前建议 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

1. 把 `homepage / repository / issue_tracker` 改成你的真实地址
2. 补 LICENSE
3. 跑一遍：
   ```bash
   flutter analyze
   flutter test
   dart pub publish --dry-run
   ```

目录说明见 [example/](./example/README.md)、[lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
