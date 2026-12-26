# JobsContactIndex

## 🔥 <span id="前言">前言</span>

> 当前总行数：43（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**通讯录索引**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_contact_index/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

用分组索引定位联系人，并从姓名里取出一个完整字符作为头像。

**适用环境**　`jobs_contact_index 1.0.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[unorm_dart](https://github.com/yshrsmz/unorm-dart)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_contact_index:
    path: JobsByPubs/JobsContactIndexByPub
```

**调用示例**　空姓名返回 #。索引栏的 onSelection 由宿主连接到分组滚动逻辑。

```dart
import 'package:jobs_contact_index/jobs_contact_index.dart';

void main() {
  assert(jobsContactAvatarGlyph('  李雷 ') == '李');
  assert(jobsContactAvatarGlyph(' ') == '#');
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_contact_index"]
  P --> A["jobsContactAvatarGlyph"]
  A --> B["去空白并取首字符"]
  P -.-> D["unorm_dart"]
```

**关键流程图**

```mermaid
flowchart LR
  A["输入联系人姓名"] --> B["jobsContactAvatarGlyph"] --> C["去空白并取首字符"] --> D["头像字形或井号"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_contact_index.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsContactIndexByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 3 项，失败 0，跳过 0。头像配色、当前分组放大和联系人点击。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。点击后显示去除首尾空白的姓名首字，纯空白姓名显示 #。 |
<!-- /component-guide -->

`JobsContactIndex` 接收分组顺序、可跳转分组和当前选中分组。`alphabet` 预设 A–Z 和 #。索引在可用区域内竖直居中，每项最多 16 逻辑像素，窗口较矮时等比分配空间。手指点按、连续拖动和辅助功能激活通过回调交给页面滚动。当前字母以 1.15 倍显示，离开该分组后恢复原大小。

## 一、<span id="usage">联系人头像与示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`jobsContactAvatarGlyph(name)` 提取去除首尾空白后的第一个完整字符，保留汉字、数字和组合 Emoji，空名称显示 #。

`jobsContactAvatarBackground(name)` 将规范化后的姓名按 UTF-8 计算 FNV-1a，匹配原生工程同一套 10 色盘。空姓名使用最后一色，字形使用白色。

基础工程的「原生能力对齐 → 联系人字母索引」展示列表与索引双向定位，以及圆形头像。点按头像和整行均显示联系人名称，并可通过 `ContactIndexDemo.onContactTap` 接入后续操作。[Demo](../../lib/pages/demos/Section@实用UI@Sys/Demo@联系人字母索引/联系人字母索引.dart)

目录说明见 [lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
