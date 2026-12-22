# Demo 源码目录整理

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、迁移盘点](#inventory)
- [二、行为与验证合同](#behavior)
- [三、本批验证](#validation)
- [四、独立文件启动入口](#file-launchers)
- [五、编号、尺寸与主题配色](#numbered-scaled-demos)
  - [5.1、本批验证](#numbered-scaled-validation)
- [六、统一 Demo 目录](#single-demo-directory)
  - [6.1、归并验证](#single-demo-validation)
- [七、三组教学与公共说明](#teaching-catalog-20261121)
- [八、唯一主应用入口与配套源码归位](#single-app-main-20261121)
- [九、主题列表与 Demo 目录命名](#demo-collections-20261121)
- [十、启动能力的运行时迁移](#runtime-capabilities-20261122)
- [十一、依赖兼容与回归](#demo-dependency-compatibility-20261127)
- [十二、独立 Demo 与公共资源](#demo-main-and-common-20261210)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：157（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

2026-11-16，按用户要求移除 `lib/demos` 下的 `入口.dart` 和 `源码/` 中间层，独立启动函数与实现源码放在一起。只调整目录、入口和引用，功能 ID、默认值、持久化键及页面生命周期保持原有合同。

## 一、<span id="inventory">迁移盘点</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 范围 | 迁移前 | 目标 |
| --- | --- | --- |
| 纯转发入口 | 175 份 `入口.dart`，仅导出实现并委托 main | 已删除；登记和导入直接指向真实实现 |
| 含实现的入口 | 46 份 `入口.dart`，自身包含实际页面和 main | 已按功能目录名称命名，例如 `朋友圈浏览/朋友圈浏览.dart` |
| 源码目录 | 175 个 `源码/`，共 263 个文件 | 已上移一层并移除空目录；三份生成 part 文件内容字节保持 |
| 重名检查 | 上移目标无已存在文件、无重复目标 | 已完成309文件无覆盖迁移 |
| 兼容与依赖 | 旧 `lib/JobsDemoTools` 转发、跨功能导入、part、目录登记、测试和文档 | 已更新587文件；相对URI按迁移前后文件位置重新计算，不保留已删除入口的占位文件 |

## 二、<span id="behavior">行为与验证合同</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- 首页 `sourcePath`、`entryPath` 指向真实实现；实现头注提供可复制的项目相对运行命令，main 放在导入和 part 指令之后。
- 辅助文件不新增 main；纵向分页等有独立配置的实现保留自己的启动与页面构造。
- 三主题、十语、服务端请求与本地回退、空态和页面资源继续复用原实现，不借目录调整改业务。
- 源码修改前已盘点并保存原文快照；迁移、全量引用及AST核对、主工程测试已完成，构建状态按下表单独登记。历史验证不能代替本批结果。

## 三、<span id="validation">本批验证</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 验证 | 结果与边界 |
| --- | --- |
| 工具链 | FVM `stable` 实际为 Flutter3.50.0／Dart3.14.0；未升级SDK或业务依赖 |
| 路径与登记 | `lib/demos` 下 `入口.dart`、`源码/` 均为零；全部项目内Dart import／export／part目标存在，189个legacy ID及序列与快照一致 |
| 源码语义 | 当前302个含main源码均以main作为指令区之后首个声明；该数量包含OCR验收源码，不等于首页功能数。309份迁移实现的AST正文声明保持，仅一处“选择入口.dart”说明改为“选择本文件”；三份生成part的SHA256逐字节一致 |
| 测试 | 目录阶段704项通过、1项截图测试跳过；合入本批OCR交互后的最终主工程 `flutter test --no-pub` 为710项通过、2项显式截图测试跳过（4分22秒）。300个目录builder共用动作入口回归通过，299个前批基线ID保持 |
| 静态分析 | JobsRefreshByPub沿同类本地包补`publish_to: none`后，全工程0 error、0 warning、700兼容info；`flutter analyze --no-pub --no-fatal-infos`退出0，不屏蔽warning或error |
| Web | JavaScript release构建通过，36.0秒；未启用Wasm，SDK试探Wasm时提示旧web库不兼容，不作为Wasm构建通过 |
| iOS | OCR源码SDK与交互合入后，官方FVM主入口Simulator Debug无签名构建通过，Xcode394.4秒，实际使用官方SPM缓存；823份Dart源码及核心归档构建前后SHA一致。随后同一新包从首页进入OCR，真实识别35行／367ms，浅深、整页滚动及全文复制实际通过；本机相机后置镜头不可用提示关闭后原图／结果保留，物理拍照待真机；不扩展为300项设备业务验收 |

本批没有暂存、提交、推送或改写Git历史。旧 `docs/旧功能源码迁移.json` 的历史target／entry／hash与 `.项目相关报告/验收记录/` JSON保留，只更新当前指针；原始构建／交互证据不由目录迁移重新命名。

最终构建、分析、710项测试、823份源码指纹与新Kernel哈希见[本批最终验证清单](./验收记录/2026-11-16-Flutter目录与OCR交互最终验证/manifest.json)；原始日志同目录保存。源码／构建通过、生产界面实看和真实模型推理分别记账。

2026-11-17的[当前生产OCR实屏摘要](./验收记录/2026-11-17-Flutter生产OCR实屏/summary.json)及[资产盘点第五节](./Rust-OCR集成资产盘点.md#production-ui)补充同一新包的有限UI与真实样本验证；构建阶段的历史清单保留原时点状态。

## 四、<span id="file-launchers">独立文件启动入口</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

**2026-12-15 双 SDK 更新**　[平台选版入口](../Scripts/Tools/flutter.rb/README.md)由 `frun`、Finder 和 Windows 运行器共享。主工程及 JobsByPubs 下两个独立示例同时核对包名和专版标记。普通版使用原目录，鸿蒙使用持久化的专版工作目录，按同一相对路径刷新源码。刷新示例直接选择 `Refresh.dart` 或 `JobsRefreshLoad.dart`。命令行将含 `&` 的目标转导出，避免 Hvigor 截断路径。主入口与普通版锁保持原样。

本机终端已同步，9 项 31 条断言通过，实际设备选择器可打开和取消。Finder 独立、聚合及已安装入口共 72 项回归通过，包签名与扩展登记有效。Windows 脚本 1,062 条断言通过，未安装或操作 Windows 桌面。主工程与示例均有真实 HAP，真机及[主工程插件拦截](./Flutter-App骨架资产盘点.md#ohos-plugin-check)单独记录。

2026-11-17确认：每个Demo的实际实现源码应可独立启动；支持终端 `frun` 等待手动输入／拖入文件，以及右键 `.dart` 从终端运行。各方式均以所属工程为构建上下文、所选源码为 `-t` 目标，不改写主入口，不新建临时Flutter工程。

| 资产 | 入口与行为 | 默认／持久化／生命周期 | 实现与验证状态 |
| --- | --- | --- | --- |
| 目录Demo | 9个catalog共300个注册项，300唯一ID；`sourcePath`与`entryPath`同指真实含main实现 | 沿用每个Demo原主题、十语、数据与设备合同；没有新增偏好键 | 本轮AST静态核查全部存在且有顶层main，解析错误0；没有修改Demo源码，不将此核查等同300项设备实跑 |
| Dart源码范围 | `lib/demos`共412个Dart：302个顶层main、110个辅助文件 | 另两个main为OCR验收入口与长按录制独立目标；helper／part／生成文件不作为可运行入口 | 全部302个main均为导入／part指令后首个声明；计数依据与逐文件结果见[审计清单](./验收记录/2026-11-17-Demo独立启动/audit.json) |
| 终端命令 | `frun`无参等待路径；带参直接选定；`--dry-run`只读解析；`--`后透传Flutter参数 | 路径向上定位最近pubspec；优先工程FVM；SDK先准备，实际Flutter直连终端执行一次；退出目标后继续等待 | [终端环境工程](<../../../JobsGenesis/JobsConfigOS/【MacOS】🌍JobsMacEnvVarConfigs/README.md>)源码及本机新增命令已部署，源码cmp一致、新登录shell可发现；300入口只读通过、110个helper全部拒绝，实际启动结果见下文 |
| 系统右键 | 含main的单个`.dart`显示“从终端运行 Flutter Demo”；项目目录保留原项目运行 | 所选target贯穿菜单、宿主、运行器及后台会话标识，避免相同工程不同Demo误重连 | [双端菜单工程](<../../../JobsGenesis/OS@Extension/README.md>)源码已接入、隔离验证按[菜单资产表](<../../../JobsGenesis/OS@Extension/.项目相关报告/Flutter-Demo独立运行资产盘点.md>)记录；本机菜单安装态未更新，真实Finder／Windows菜单待更新后验收 |

使用方法见[终端与右键运行独立源码](../docs/功能实验室.md#standalone-file-run)。本节仅记录启动入口，不改变前面目录迁移的历史验证结论。

本轮终端实测：新终端从`/tmp`执行已安装`frun`，先等待路径，提交带引号的实际源码后直接启动项目FVM；胶囊Demo Web Debug编译16.8秒，HTTP200，单键`h`响应完整帮助、单键`q`使Flutter退出0并重新进入等待状态，再`q`回车结束命令0。修正了SDK包装经管道运行造成键盘控制失效的问题，最终实际业务直接连接TTY。未连接浏览器，不记UI或热重载业务验收。现有`test/source_entry_test.dart`两项通过；没有修改Demo源码，没有执行全量构建／全量测试。证据为[全部入口只读结果](./验收记录/2026-11-17-Demo独立启动/frun-all-entry-dry-run.json)、[helper拒绝结果](./验收记录/2026-11-17-Demo独立启动/frun-helper-rejection.json)、[真实运行摘要](./验收记录/2026-11-17-Demo独立启动/frun-real-run.json)及同目录日志。

## 五、<span id="numbered-scaled-demos">编号、尺寸与主题配色</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

2026-11-20，将 `lib/demos` 的 302 个一级目录按原目录名排序并加上三位前缀。现有 Demo 的稳定 ID、显示名和分组继续用于运行时查找、最近使用、搜索与持久化。编号用于源码定位，例如折叠头与混合列表位于 `156-折叠头与混合列表`。

| 资产 | 入口、行为与默认值 | 实现位置与核查 |
| --- | --- | --- |
| 源码与独立运行 | 目录登记的 `entryPath`、源码头注、兼容导出和验收工具指向编号路径。独立入口依旧用所属工程依赖启动 | [功能实验室](../docs/功能实验室.md#standalone-file-run)；302 个一级目录编号核对无重复，3 份生成 Dart part 与变更前逐字节一致。历史机器验收附件保留原时点 |
| 比例尺 | 视口短边以 393 逻辑像素为基准，系数 0.8 至 1.12。布局和显式文本使用同一因子，系统无障碍字号在 Flutter 排版时继续生效。数据量、时长、比例与教学输入保留各自语义 | [JobsDemoScale](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_scale.dart)、[公共主题](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_app.dart)；独立入口从 393 切换到 320 的按钮几何和默认正文字号已通过 Widget 回归 |
| 主题配色 | 白天／黑夜各有配色。命名函数读取当前页面生效的主题，跟随系统按当前设备外观选取其一，偏好继续用原有存储键 | [JobsDemoColors](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_colors.dart)；26 组代表性文字和背景配色明暗对比度为 5.15:1 至 16.07:1，实际设备视觉巡检另行记录 |
| 列表导航 | 普通、置顶、最近和搜索进入已注册 Demo。目标页面用自己的路由上下文构建，返回动画结束后恢复首页浮层。宽窄屏均可长按目录行正文置顶或取消置顶，行尾只显示进入箭头。 | [DemoHome](../lib/pages/demo_hub/home_page.dart)、[窄屏导航回归](../test/demo_hub_test.dart)；覆盖 320×700 行中央、右箭头、置顶、最近使用、返回与去重 |
| 导入 | 清理重复、无用和可收窄的导入。Material 与 Cupertino 页面迁至独立 UI 包，GetX 和 `extended_tabs` 所需 SDK 类型从兼容层提供 | [公共应用壳](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_app.dart)、[Get Runner](../JobsByPubs/JobsRunnersByPub/lib/src/jobs_get_runner.dart)、[Flutter 迁移指南](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui) |

### 5.1、<span id="numbered-scaled-validation">本批验证</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- 在带中文和空格的新路径，用原锁文件离线解析依赖。主工程与 Foundation、InteractiveGeometry 共 744 项测试通过，2 项显式跳过。覆盖 300 个注册 Demo 的构建和公共主题入口，以及验证码结果、时钟吸边、窄屏日历及独立源码启动。
- Flutter 3.50.0 静态分析为 0 error、0 warning，冗余导入诊断为 0。旧 SDK 类型兼容入口仍有 info 级弃用诊断。
- `JobsRefreshByPub` 自带的两份独立刷新示例也迁至现代 UI 导入，复用主题和比例尺。子工程离线锁定解析、静态分析和两条独立 Widget 冒烟通过。
- Web JavaScript release 成品位于本机 `build/demo-hub-web`，包含 Web 渲染资源。Chrome 320×700 实际打开目录、点击「侧滑菜单」进入并从黑夜切到白天。普通浏览器条件下两种画面可读，完全阻断外部 HTTPS 后，Web 中文回退字形出现方框。iOS、Android 及硬件功能需在对应设备验收。
- 从无关工作目录对编号后的「胶囊按钮切页」和「折叠头与混合列表」执行 `frun --dry-run`，均解析到工程 SDK 与实际入口。

## 六、<span id="single-demo-directory">统一 Demo 目录</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-11-20，主应用 Demo 统一归入 [lib/pages/demos](../lib/pages/demos/)，当时采用三位编号。每个功能就近维护实际运行入口、辅助代码、专用资源与教学资料。当前命名及主题子目录见[主题集合](#demo-collections-20261121)。

| 资产 | 入口、行为与默认值 | 代码位置与验证状态 |
| --- | --- | --- |
| Demo 源码和运行入口 | 当时共 307 个一级功能目录，包含 5 个新增的教学资料目录。首页按已注册功能构建页面，源码定位与复制命令指向实际文件。独立启动使用源码中的 main，首页顺序、稳定 ID、主题语言偏好及页面生命周期沿用原定义。 | 已移除旧树的 260 个转发文件及 3 个字节相同的生成文件，57 个旧树独有文件已归位。友盟独立调试目标为 [umeng_demo.dart](../lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@友盟统计与崩溃/umeng_demo.dart)。 |
| 教学资料与专属资源 | Markdown、样例数据和归档跟随对应功能。片段着色器、PWA 页面与清单／Service Worker、富文本表格 JSON 及图文混排分享图标从各功能目录加载。 | 见 [GLSL](../lib/pages/demos/Section@Flutter专属Demo/Section@交互与阅读/Demo@片段着色器实验室/assets/jobs_visual_effects.frag)、[PWA HTML](../lib/pages/demos/Section@微应用与容器技术学习/Demo@PWA离线容器/assets/micro_lab/index.html)、[表格数据](../lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@HTML富文本表格/assets/bonus_rich_text_data.json)、[分享图标](../lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@图文混排与样式/assets/share_icon.png)。 |
| 跨功能公共依赖 | 安全区、视口监听、路由观察、图片占位和通用扩展由独立包提供。应用辅助代码及网络兼容工具归应用源码，公共素材通过原有资产配置加载。 | [JobsFlutterUtilsByPub](../JobsByPubs/JobsFlutterUtilsByPub/README.md) · [应用工具目录](../lib/utils/README.md) · [pubspec.yaml](../pubspec.yaml) |
| 目录及运行说明 | VS Code 直接运行选中的实际 Demo 源码，友盟专用调试配置同步。 | [编辑器与注册入口](../docs/功能实验室.md#editor-and-new-demo)、[旧功能盘点](../docs/旧功能入口盘点.json)、[源码迁移清单](../docs/旧功能源码迁移.json)。历史清单的旧路径和指纹记录原时点，当前字段指向归并后路径。 |

### 6.1、<span id="single-demo-validation">归并验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 在含中文和空格的工程副本中，使用原锁文件离线解析依赖成功。全工程静态分析为 0 error、0 warning、200 info。672 处目录登记路径及 23 个 CI 分析目标均可定位，4 份相关生成 part 与迁移前逐字节一致。
- 主工程 711 项测试通过，2 项显式跳过。公共入口测试逐一构建 300 个注册 Demo，并核对 299 个既有 ID。
- 主应用和 PWA 独立入口均通过 Web JavaScript release 构建。Chrome 实测首页点击进入 Demo 与主题切换。PWA 独立入口的中文路径 HTML 与清单可加载，保存及读取便笺可用，Service Worker 接管页面。
- 从 `/tmp` 对友盟实际实现执行 `frun --dry-run`，已解析到该工程和 FVM SDK。iOS、Android 及设备 SDK 的运行由各专项实测覆盖。
- 本机 Web 构建位于 `build/demo-hub-single-demo-web/`，可用 `python3 -m http.server 8765 --directory build/demo-hub-single-demo-web` 启动本地预览。

## 七、<span id="teaching-catalog-20261121">三组教学与公共说明</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-12-20，[Jobs 封装控件](../lib/pages/demos/Section@Jobs封装控件/README.md)从 Flutter 子组移到同级目录，43 个示例的注册、导入与独立运行命令同步更新。其余 13 组保留在 [Flutter 专属 Demo](../lib/pages/demos/Section@Flutter专属Demo/README.md) 下，首页只展示组名。既有布局和二级列表按[目录测试](../test/swift_demo_directory_test.dart)核对。下文早期数量仅对应当时的验收。

当前目录中，ListView、GridView、PageView 和 RefreshIndicator 沿用原 ID，随 SingleChildScrollView、ListWheelScrollView、CustomScrollView、NestedScrollView 归入「Flutter 专属 Demo → 原生滚动组件」。[独立入口](../lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/README.md) · [默认值、生命周期及验证](./Flutter-App骨架资产盘点.md#native-scrolling)。下列数量是对应日期的历史记录。

2026-11-21 三组教学初验时，主目录默认依次显示 Flutter 原生控件、Jobs 封装控件和功能 Demo，共 259 项。原有 152 个控件用法及界面组合可在「更多 → 既有界面示例」、搜索及已保存的置顶／最近中继续打开。当时目录总登记 411 项。源码统一含中文说明和顶层 `main()`，目录、搜索与独立运行复用实际页面。

| 资产 | 入口、行为与默认值 | 持久化、生命周期与差异 |
| --- | --- | --- |
| Flutter 原生控件 | [原生控件注册](../lib/pages/demo_hub/native_widget_teaching_catalog.dart)含 66 个控件，三位编号 310–375。每项以一个直接构造器为主，使用本地数据，参数逐项中文备注。 | 页面内状态随路由释放。与当前 SDK 核对 872 个命名参数，标注采用构造器的必选、可选及弃用参数。覆盖范围按目录内列出的构造器计。 |
| Jobs 封装控件 | [共用封装注册](../lib/pages/demo_hub/wrapped_widget_teaching_catalog.dart)、[既有封装注册](../lib/pages/demo_hub/legacy_widget_teaching_catalog.dart)和[本地图标图片示例](../lib/pages/demos/Section@Jobs封装控件/Demo@图标图片封装用法/JobsIconfontImage_demo.dart)合计 44 项。按控件暴露构造参数，使用固定本地样例、随包图片或本地模拟响应。 | 交互状态按示例作用域管理。网络及平台容器仍可通过功能或既有示例入口查看。倒计时、拖动与分段容器、浮层、表单、轮盘和复制气泡的生命周期与主题修正由相关示例复测。 |
| 功能 Demo | [主目录注册](../lib/pages/demo_hub/hub_catalog.dart)含 149 项。置于功能组首项的[状态管理](../lib/pages/demos/Section@状态管理/Demo@状态管理/state_management_demo.dart)用相同的本地计数任务比较 `setState`、`ValueNotifier`、`StreamBuilder`、GetX、Provider、Riverpod、BLoC 和 Cubit。 | 八种计数初始为零，各自增加和归零，离开页面释放，重新进入复位。现有网络、存储及设备功能沿用各自连接和回退行为。 |
| 布局与历史 | 首次显示三个合上的组头，可单独展开、拖动分组或条目，支持置顶、最近和搜索。首开时浮钟位于下方中央，组头保持可点击。 | 继续使用 `hub.layout.*`、`hub.recent` 等已有存储键。旧分组顺序迁移为三组默认顺序，条目顺序、置顶及最近按稳定 ID 保留。 |
| 主题、比例尺与说明 | [公共导航](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_app_bar.dart)最右键切全局明暗，左邻问号进入可滚动的独立说明路线，业务菜单位于两键左侧。说明取自对应入口源码导入后定义的文字。布局和字号共用 [JobsDemoScale](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_scale.dart)。 | `jobs_demo_theme` 继续保存当前模式，设置可选跟随系统。说明页跟随有效配色，关闭后返回原页面并保留其状态。主工程与独立入口共享主题实现。Web 包内 [中日韩字体](../JobsByPubs/JobsDemoFoundationByPub/assets/fonts/README.md#web-cjk)作为本地回退。 |

2026-11-22 新增 `CustomPaint / CustomPainter`，原生教学组增至 67 项。目录、搜索和独立源码打开同一页。正文与问号分别解释 `CustomPaint` 如何安排尺寸及绘制顺序，`CustomPainter` 如何实现 `paint()` 和控制重绘。初始为背景层、显示 `child`、进度 72%，全部使用本地数据。切换绘制层观察遮挡，移除 `child` 后由 `size` 提供期望尺寸，滑块改变 `repaint` 通知。状态仅在当前页面内保存，随页面释放，配色随全局主题刷新。[自定义绘制源码](../lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CustomPaint自定义绘制/custom_paint_demo.dart)

本次自绘专项和全目录工具栏回归均通过。像素测试核对背景、前景、滑块重绘和子组件尺寸，目录回归打开 423 个登记入口。Web 主应用与独立源码分别构建至 `build/custom-paint-hub-web/` 和 `build/custom-paint-demo-web/`。Chrome 实际搜索并进入主应用的示例，独立成品复制到中文路径后验证绘制层、滑块、尺寸、主题及说明页。[像素测试](../test/custom_paint_teaching_demo_test.dart)

从项目根运行独立源码或打开已构建的本地 Web 主应用：

```shell
flutter run -t 'lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Center居中/center_demo.dart'
python3 -m http.server 8765 --directory build/demo-teaching-web
```

Web 主应用成品在 `build/demo-teaching-web/`，`Center` 独立成品在 `build/demo-teaching-center-web/`。两个成品均采用 JavaScript release 和本地渲染资源，可以分别用本地 HTTP 服务访问。业务状态走各示例自身的本地数据或既有功能接口，字体来源和许可随包保留。

- 源码核查：411 个登记 ID 唯一，均指向含说明与独立 `main()` 的真实文件。另有两个验收入口，合计 413 个独立 Dart 入口，一级目录编号无重号。项目静态分析为 0 错误、0 警告和 193 条提示。
- 实际回归：主工程 717 项通过、2 项既有截图用例跳过，Foundation 25 项通过。[目录工具栏验收](../test/demo_toolbar_coverage_test.dart)在一个用例内逐项打开 411 个注册页面，核对两键次序、说明文字相同、说明返回和主题变化，保留 299 个验收基线 ID。状态示例的计数与释放、表单提交、轮盘和复制气泡另有交互测试。
- Web 实测：Chrome 本地打开三个分组并进入 `Center`、`JobsButton`、状态管理，实际直切全局明暗、推入说明并返回。独立 `Center` 成品重复验证同一流程。阻断字体 CDN 后复看三组标题及中文说明，字形正常。iOS、Android 成品与其设备能力仍需对应平台实测。

## 八、<span id="single-app-main-20261121">唯一主应用入口与配套源码归位</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

从工程根运行 `flutter run`，进入唯一主应用 `lib/main.dart`。该批保留三组目录，新增一项启动教学，当时可见 260 项，另有既有界面示例 152 项可浏览。

| 资产 | 当前入口与行为 | 默认值、持久化与生命周期 |
| --- | --- | --- |
| 应用启动 | 主入口逐段注释 Flutter 绑定初始化、完整 IANA 时区、方向请求、平台能力、偏好与语言资源、SQLite 准备和系统栏配置，最后调用一次 `runApp`。原生第二 FlutterEngine 继续从同一文件读取 `jobsNativeBridgeEntry`。[主入口](../lib/main.dart) [时区初始化](../lib/pages/demo_hub/world_clock.dart) | 绑定先于平台调用。完整 IANA 数据启动时加载一次，独立世界时钟沿用同一幂等初始化。等待空方向列表的请求完成，由系统与宿主声明决定支持的横竖屏。主开屏默认 2 秒，可跳过，结束后替换为首页。 |
| 主 App 宿主 | 方向请求完成后，唯一入口挂载 `JobsApp`。iOS 使用 `GetCupertinoApp` 与 `CupertinoPageRoute`，Android 使用 `GetMaterialApp` 与 `MaterialPageRoute`。三种手动启动配置为历史记录。[主入口](../lib/main.dart) [宿主组装](../lib/pages/demo_hub/demo_hub_app.dart) [VS Code 启动项](../.vscode/launch.json) | 平台由 Flutter 在运行时判断，设置键与其存储方式沿用原工程。所有容器写法通过独立的双向 UI 自适应 Demo 对照。 |
| 错误与生命周期 | 框架沿用现有 `FlutterError` 报告器。根 isolate 的未捕获异步错误在没有既有回调时接入同一报告器。应用壳观察前后台状态，Debug 输出状态名。[主入口](../lib/main.dart) [应用壳](../lib/pages/demo_hub/demo_hub_app.dart) | 已配置的错误处理器优先。应用壳销毁时释放生命周期监听。 |
| EngageLab 通知角标 | 主应用冷启动及实际退后台后回到前台时请求把桌面图标角标清零。iOS 调用 `FlutterPluginEngagelab.setBadge(0)`，华为和荣耀 Android 走现有插件的厂商重置通道。[角标初始化](../lib/commons/core/engagelab_app_badge.dart) [主入口](../lib/main.dart) | 初次前台回调与暂时失焦不重复清理。同一时刻的请求合并，平台能力或 SDK 回调不足时继续启动。界面内图标角标另见[Badge 教学](../lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Badge角标/badge_demo.dart)。 |
| 本地偏好与语言 | 通过 SharedPreferences 初始化旧 SpUtil 入口。读取旧 `theme_mode` 及 `app_language`，后者无有效值时再看 `currentLanguageType`，校验后迁移到 `jobs_demo_theme` 和 `jobs_demo_locale`。启动注册 Demo 词条并加载 Intl 日期数据。[偏好初始化](../lib/commons/core/app_initializer.dart) [主入口](../lib/main.dart) | 有效新版值优先。双方均无有效值时，主题跟随系统，语言为简体中文。保留旧键，后续由全局设置写入新版键。 |
| SQLite 数据库 | iOS、Android 启动时使用独立 SQLite 教学页共用的初始化函数，在平台数据库目录打开 `demo.db`、准备版本 1 的 `items` 表，然后关闭连接。SQLite 教学页通过独立连接执行读写。[数据库初始化](../lib/pages/demos/Section@数据库/Section@原生数据库/Demo@SQLite数据库读写/数据库初始化.dart) [SQLite 教学](../lib/pages/demos/Section@数据库/Section@原生数据库/Demo@SQLite数据库读写/FMDB_Demo.dart) | 已有数据沿用原文件与表结构。准备失败记入日志并继续启动，进入 SQLite 教学时可以重试。 |
| 路由与输入 | 主应用在 Debug 挂载全局路由观察器，使用 `debugPrint` 输出命名路由的推入、替换与返回。`JobsApp` 根部的 `GestureDetector` 点击空白时退出输入焦点。[主入口](../lib/main.dart) [全局路由观察器](../JobsByPubs/JobsFlutterUtilsByPub/lib/src/global_route_observer.dart) | 三种宿主共用。按钮、输入框与滚动手势由页面处理，观察器与主应用导航同寿命。 |
| 启动教学 | [启动与路由演示](../lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@启动与路由演示/startup_routing_demo.dart)从功能组及独立源码进入。示例开屏等待一秒或由跳过触发替换，返回回到示例入口。 | 提前退出时停止待执行跳转，避免覆盖主目录。共用十语、主题、说明页与比例尺。 |
| 唯一目录 | `lib/pages/demos/` 是唯一工程内 Demo 根。全局路由观察、分页、层级与返回拦截引用的 [示意页面](../lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@全局路由观察/Pages.dart)及路由感知基类移入路由观察目录共用。 | `lib/JobsDemoTools` 旧历史清单仍可追溯，工作树路径已移除。应用级启动助手和跨 Demo 通用库按职责保留。 |
| 工程与 CI | [分析清单](../Scripts/CI/analyze-scope.txt)覆盖实际主入口与初始化器，各平台继续从 `lib/main.dart` 启动。 | 各 Demo 的直接 `main()` 仍可通过运行目标、VS Code 或 `frun` 调试。 |

主入口首次收口的验收记录如下。

- 源码对账：旧目录 320 个历史路径已定位为 260 个转发、37 个字节一致的文件及 23 个因导入或路径发生变化的文件。该批共有 419 个编号目录、412 个登记 Demo 及两个独立验收入口。检查了 1,284 条项目内 Dart 引用及 21 项 CI 分析目标，均可定位。
- 本地回归：全工程静态分析 0 错误、0 警告，保留 191 项提示。主工程 722 项通过，2 项既有截图用例跳过。Foundation 25 项通过。目录工具栏用例逐项实际打开 412 项。[启动专项](../test/app_startup_test.dart)覆盖旧值迁移、新值优先、异常数据回退、主开屏及独立演示的计时、跳过与返回。
- 运行成品：`build/demo-teaching-web/` 及 `build/demo-startup-routing-web/` 均通过 Web Release 构建。Chrome 实测主应用读取旧设置并迁移，分别从主目录和独立成品打开启动演示并验证定时替换、说明和返回。原生平台启动和远端 CI 待各自环境验收。

## 九、<span id="demo-collections-20261121">主题列表与 Demo 目录命名</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-11-21，`lib/demos/` 下的示例目录采用与 Swift 工程一致的 `Demo@名字`。重新命名 419 个原有目录，37 个子示例归入对应主题。加上新增主题后，根目录有 390 个一级目录，全树共 427 个 `Demo@` 目录。应用总登记 420 项，包括原有 412 个登记及 8 个主题列表。

| 主题 | 子示例与顺序 | 独立列表入口 |
| --- | --- | --- |
| GetX | 共 22 项，包括依赖绑定、路由、词典、容器、异步渲染、控制器和响应式监听。命名路由示例按一、二、三、四排序。 | [Demo@GetX](../lib/pages/demos/Section@状态管理/Demo@GetX/collection_demo.dart) |
| Provider | Provider 通知与计数、依赖通知状态管理。 | [Demo@Provider](../lib/pages/demos/Section@状态管理/Demo@Provider/collection_demo.dart) |
| Riverpod | Riverpod 状态管理。 | [Demo@Riverpod](../lib/pages/demos/Section@状态管理/Demo@Riverpod/collection_demo.dart) |
| BLoC | 事件驱动状态管理。 | [Demo@BLoC](../lib/pages/demos/Section@状态管理/Demo@BLoC/collection_demo.dart) |
| 国际化 | 国际化示例一、二、三。 | [Demo@国际化](../lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@国际化/collection_demo.dart) |
| 标签分页 | 标签分页示例一、二、三、四。 | [Demo@标签分页](../lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/collection_demo.dart) |
| 组件互调 | 父组件、子组件。 | [Demo@组件互调](../lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@组件互调/collection_demo.dart) |
| 容器演示 | iOS 风格的 Cupertino、Android 风格的 Material、GetX 应用容器。GetX 列表复用同一份 GetX 容器，源码归容器演示目录。 | [Demo@容器演示](../lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@容器演示/collection_demo.dart) |

| 资产 | 行为与默认值 | 持久化、生命周期及源码 |
| --- | --- | --- |
| 首页入口 | 在「功能 Demo」中点主题进入列表，子示例按登记顺序从 1 编号。点整行进入相应页面。 | [聚合登记](../lib/pages/demo_hub/hub_catalog.dart)复用原子示例登记，子示例的稳定 ID 与独立 `main()` 保留。 |
| 主题路由 | 从子示例返回列表，再返回首页或搜索。列表使用原有主题、语言与说明入口。 | [列表实现](../lib/pages/demo_hub/demo_collections.dart)使用原导航栈，子示例由原构建器维护业务状态和释放时机。 |
| 搜索与旧偏好 | 匹配子名、关键词或源码路径时显示对应主题。旧排序、置顶和最近记录中的子示例归入主题，同一主题去重。 | [首页逻辑](../lib/pages/demo_hub/home_page.dart)继续使用原偏好键。GetX 容器的旧偏好归入容器演示。 |
| 独立运行与资源 | 各主题目录及子示例源码继续支持独立运行。专属资源随各自目录。 | `flutter run -t 'lib/pages/demos/Section@状态管理/Demo@GetX/collection_demo.dart'` 可运行 GetX 列表，也可给 `-t` 传入某个子示例的真实入口。 |

- 路径核对覆盖 419 个原目录。主题和子示例均有独立 `main()`。在 `/tmp` 执行 `frun --dry-run`，GetX 主题和嵌套子示例均定位到实际工程与 SDK。
- 隔离副本静态分析得到 0 错误、0 警告和 191 条提示。主工程 723 项回归通过，2 项既有用例跳过。目录工具栏用例覆盖 420 个登记入口，保留 299 个验收基线 ID。
- Web JavaScript Release 成品位于 `build/demo-hub-grouped-web/`，`main.dart.js` 的 SHA-256 为 `07eebc49cf050ba6275c49b819b0e08b67aad5304755154d099250df3ece71e8`。Chrome 320×700 实测从「功能 Demo」进入 GetX 列表，点首行进入计数页，由 0 增至 1，再经列表返回首页。PWA 页面、清单和工作脚本均以 HTTP 200 读取。

从项目根目录启动 Web 成品：

```shell
python3 -m http.server 8765 --bind 127.0.0.1 --directory build/demo-hub-grouped-web
```

## 十、<span id="runtime-capabilities-20261122">启动能力的运行时迁移</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-11-22 复核还原的 `mainss.dart`，参考新旧 OC 工程的 AppDelegate 启动编排，将复用能力接入唯一主入口和对应功能页。主入口按执行顺序注释，可作为派生项目的起点。根构建器与各页共用 JobsDemoScale，依据当前窗口尺寸计算布局和字体比例，字体保留系统辅助字号缩放。平台实验室的滚动内容在横竖屏中遵循系统安全区。[主入口](../lib/main.dart) [比例尺](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_scale.dart) [平台实验室布局](../lib/pages/demo_hub/platform_support.dart)

| 资产 | 实际入口与行为 | 默认、持久化与生命周期 |
| --- | --- | --- |
| 主应用系统栏 | 主入口在绑定初始化和恢复主题后调用 `SystemChrome.setSystemUIOverlayStyle`。公共构造器显式传入 `SystemUiOverlayStyle` 的八个命名参数，每项带中文注释。首页和开屏使用匹配的底色。[主入口](../lib/main.dart) [公共样式](../JobsByPubs/JobsDemoFoundationByPub/lib/src/demo_system_ui.dart) | 按有效明暗主题解析样式，继续读取全局主题偏好。主应用与独立运行宿主的状态栏、导航栏对比度保护分别为 `false` 和 `true`，对应 Android 默认值。路由可声明自己的样式。 |
| 系统栏样式 | 可从功能组、搜索和独立源码进入。白底、黑底和应用默认均逐项显示八个值并提供预览。Android 由系统按版本、导航方式和系统栏透明度应用参数，边到边模式的底色由页面绘制。iOS 使用状态栏明暗。[系统栏样式 Demo](../lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@系统栏样式/系统栏样式.dart) [Android 平台行为](https://developer.android.com/about/versions/15/behavior-changes-15#edge-to-edge) | 初始选中应用默认。白底和黑底两种手动方案的状态栏、导航栏对比度保护均初始关闭，可用两个开关单独调整。切回应用默认即采用宿主值，离开后由宿主恢复默认。手动选择只在当前路由存活期间保留。 |
| 加载提示 | 主入口用 `EasyLoading.init` 装配全局提示层，并逐项注释 `EasyLoading.instance` 配置。功能组用该层实际显示淡入圆环、百分比、成功与失败提示。独立运行时使用页面自己的提示层。[主入口](../lib/main.dart) [加载提示 Demo](../lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@加载提示/loading_feedback_demo.dart) | 全局结果提示默认显示 2 秒，支持点空白关闭。当前主题、窗口及比例尺决定颜色、字号、内边距和指示器尺寸。示例退出仅关闭本页提示。独立运行路径结束时归还此前的提示层与样式。 |
| Ping 回环探测 | 主入口和系统能力实验室的独立入口在 iOS 注册 `DartPingIOS`。Android、iOS 用户可从系统能力实验室发起两次 `127.0.0.1` 探测，支持搜索「Ping」。[主入口](../lib/main.dart) [回环 Ping](../lib/pages/demos/Section@系统能力与硬件通信/Demo@系统平台能力/回环Ping.dart) | 启动只注册平台实现。探测由点击发起，在完成、超时或离开时释放订阅，不保存探测记录。 |
| 屏幕常亮 | [系统能力实验室](../lib/pages/demos/Section@系统能力与硬件通信/Demo@系统平台能力/系统平台能力.dart)在 Android、iOS 提供「保持屏幕常亮」，调用 WakelockPlus。 | 默认关闭。退后台、页面被覆盖或退出时恢复原设备状态，回到该页面可恢复尚未关闭的选择，无持久键。 |

系统栏独立源码和成品启动方式：

```shell
flutter run -t 'lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@系统栏样式/系统栏样式.dart'
python3 -m http.server 8765 --bind 127.0.0.1 --directory build/demo-hub-runtime-web
```

本次补齐八项参数后，静态分析和 8 项专项测试通过。启动测试逐项检查平台通道收到的值，Android 路由测试验证两个对比度参数可独立更新并在退出后恢复宿主值。重新构建独立 Web 入口，在 Chrome 实点黑底及两个开关，页面的两个对比度值均由 `false` 更新为 `true`。原生系统的对比度视觉效果待实屏验证。

启动模板验收通过。全仓 733 项通过、2 项既有截图用例跳过，改动范围静态分析无问题。启动与相关 Demo 的 18 项专项覆盖首屏前时区与日期数据、iOS Ping 注册、SQLite 建表请求、系统栏和方向请求、全局提示层、尺寸与主题切换、独立入口和退出恢复。[启动测试](../test/app_startup_test.dart)

Android Debug APK 在 API 37 模拟器完成冷启动，读取设备沙箱确认 `demo.db` 版本 1 包含 `items` 表。实际打开加载提示看到 65%，通过「Ping」搜索进入系统能力实验室后收到两次本机回包。竖屏切横屏后，滚动控件避开侧边系统导航，返回恢复系统方向。Web Release 成品在 Chrome 打开至首页。iOS Ping 的系统回包及 SQLite 实屏待设备验证。

三种宿主追加验收为全仓 739 项通过、2 项既有截图用例跳过。专项验证真实容器类型、Cupertino 开屏路由、主题和语言刷新、GetX 命名路由、点空白收键盘，以及 iOS 冷启动与退后台恢复各调用一次 EngageLab。Android Pixel 的厂商分支在挂载测试中跳过角标清零。改动范围的主入口、宿主、角标及专项测试静态分析无问题。[宿主测试](../test/jobs_app_hosts_test.dart) [角标测试](../test/engagelab_app_badge_test.dart)

三个 Web Release 成品位于 `build/jobs-app-host-material/`、`build/jobs-app-host-cupertino/`、`build/jobs-app-host-get/`，均在 Chrome 启动到目录。Cupertino 成品整目录复制到中文路径后从无关工作目录启动。默认 GetMaterialApp 的 Android Debug APK 构建通过。EngageLab 在 iOS 与华为／荣耀桌面上的实际角标数字待真机验证。

首次迁移的验收记录如下。

- 主工程 731 项和 Foundation 25 项测试通过，另有两个既有截图用例跳过。注册回归打开全部 422 个入口。启动专项拦截真实系统通道请求，逐项对照原白底六参数。系统栏路由测试验证合成参数及返回恢复。
- Android API 37、应用 target SDK 36，在 Pixel 模拟器三键导航下安装 APK 实测。真实状态栏和导航条白底都采得 `#FFFFFF`，黑底都采得 `#0F1115`，返回首页恢复明亮系统栏。加载提示实测显示 65% 进度，常亮实测写入和退出清除 Android 窗口标志。三键方案的底色由应用铺设，分隔线和图标由系统支持情况决定。[Flutter 系统栏 API](https://api.flutter.dev/flutter/services/SystemChrome/setSystemUIOverlayStyle.html)
- 可运行成品在 `build/app/outputs/flutter-apk/app-debug.apk`、`build/demo-hub-runtime-web/` 和 `build/demo-system-bars-web/`。独立 Web 包复制改名后，从无关工作目录启动并在 Chrome 实点切换黑底。iOS 实屏待验。

## 十一、<span id="demo-dependency-compatibility-20261127">依赖兼容与回归</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-11-27，按 [Actions #9 的分析日志](https://github.com/JobsKits/JobsFlutterBaseConfigDemo/actions/runs/46007834610/job/140535402142) 核对目录与独立源码使用的依赖接口。

| 资产 | 入口与依赖适配 | 默认值、持久化与生命周期 |
| --- | --- | --- |
| 文档与动画导入 | [Lottie](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@Lottie动画/Lottie动画.dart)、[Markdown](../lib/pages/demos/Section@富文本／普通文本处理/Demo@Markdown文档/Markdown文档.dart)和 [PDF](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@PDF文档浏览/PDF文档浏览.dart)使用 FilePicker 单选并读取文件字节。扩展名依次为 `json`、`md/markdown/txt` 和 `pdf`。 | Lottie 默认显示样例。Markdown 默认显示样例或上次保存内容，仍由原保存动作写入。PDF 初始无文档。用户取消选择时保留当前内容。 |
| 滤镜图片导出 | [相册与照片滤镜](../lib/pages/demos/Section@实用工具集/Demo@相册与照片滤镜/相册与照片滤镜.dart)将渲染结果以 `image/png` 交给 FilePicker 的保存入口。 | 初始无照片。默认文件名 `Jobs-filter.png`，导出位置由平台保存入口决定。 |
| Riverpod 状态管理 | [计数与主题 Demo](../lib/pages/demos/Section@状态管理/Demo@Riverpod/Demo@Riverpod状态管理/Riverpod.dart)通过 Riverpod 3.x 公开的 `legacy.dart` 导入 `StateNotifier` 及其 Provider。 | 计数从 0 开始，示例初始为浅色。状态归所属 ProviderScope，无持久化。 |
| 设备预览与加载提示 | [设备尺寸预览容器](../lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@设备尺寸预览容器/DevicePreviewAppDemo.dart)保留 DevicePreview 1.3.1 的页内工具栏。[加载提示](../lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@加载提示/loading_feedback_demo.dart)保留 EasyLoading 3.0.5 的宿主提示层接管与恢复。 | 预览工具栏在示例内启用，偏好由库持久化。加载提示沿用本节前述主题、关闭方式和退出恢复。 |

隔离检出使用 Flutter 3.50.1 与 Dart 3.14.0，严格锁文件解析通过，CI 的 21 个分析目标、772 项回归用例和 Web Release 构建均通过，2 项既有截图用例跳过。各平台的真实文件选择与保存对话框、iOS 构建及远端运行待验。

## 十二、<span id="demo-main-and-common-20261210">独立 Demo 与公共资源</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- 注册表的 437 个 Demo 条目均有可定位的源码运行路径与顶层 `main()`。三个通道子页分别位于 `Demo@Flutter和原生Native的交互/` 下的独立目录，各自构建 Debug bundle 通过。「长按录像」进入自己的子目录，OCR 复用目录下的验收入口。 [目录测试](../test/demo_entry_coverage_test.dart)
- 图片、视频、JSON、提示音、字体及主题分文件维护。图片通过 `AssetImage`，字体通过声明的字体对象，数据与媒体通过具名资源对象访问。需要字符串的 SDK 或插件在调用处读取对象的路径。应用主题复用 Foundation 的亮暗主题和语义色，用户选择仍按原键保存。 [公共资源](../lib/commons/index.dart)
- 「本地字体」的独立入口默认使用系统字体。用户可切换已随包声明的两套字体观察同一份样文。选择保留在页面内存中。 [字体 Demo](../lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@第三方字体/Google_fonts_demo.dart) · [资源与点击测试](../test/common_assets_test.dart)

```shell
flutter test test/demo_entry_coverage_test.dart test/common_assets_test.dart
flutter test test/jobs_app_hosts_test.dart test/adaptive_ui_demo_test.dart
flutter test test/native_channel_demos_test.dart
```

<a id="🔚" href="#前言">返回前言</a>
