# <span id="前言">Jobs Profile Interactions</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、组件接口](#jobs-toc-heading-2)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：51（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**登录与头像交互**　[组件官网](https://jobskits.github.io/JobsFlutterBaseConfigDemo/JobsByPubs/jobs_profile_interactions/) · [本地官网](./官网/index.html) · [AI 维护规约](./AGENTS.md)

复用登录表单和头像历史组件，让宿主控制文案、校验和提交结果。

**适用环境**　`jobs_profile_interactions 1.0.0` · `Dart >=3.14.0 <4.0.0 · Flutter >=3.50.0`　[pubspec.yaml](./pubspec.yaml)

鸿蒙专版清单　Dart >=3.12.2 <4.0.0 · Flutter >=3.44.9。原生能力以实现为准。

**清单依赖**　[audioplayers](https://github.com/bluefireteam/audioplayers/tree/main/packages/audioplayers)、[jobs_media_source_sheet](../JobsMediaSourceSheetByPub/官网/index.html)、[material_ui](https://github.com/flutter/packages/tree/main/packages/material_ui)、[video_player](https://github.com/flutter/packages/tree/main/packages/video_player/video_player)。

**接入示例**　在宿主 pubspec.yaml 的 dependencies 下合并此项，再运行 flutter pub get。

```yaml
dependencies:
  jobs_profile_interactions:
    path: JobsByPubs/JobsProfileInteractionsByPub
```

**调用示例**　示例用空错误模拟成功。实际项目需接入认证服务并按接口返回错误。

```dart
import 'package:jobs_profile_interactions/jobs_profile_interactions.dart';

final login = JobsAuthDoor(
  translate: (key) {
    return key;
  },
  submit: (request) async {
    return null;
  },
);
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["Flutter 页面"] --> P["jobs_profile_interactions"]
  P --> A["JobsAuthDoor"]
  A --> B["宿主异步提交"]
  P -.-> D["audioplayers · jobs_media_source_sheet 等"]
```

**关键流程图**

```mermaid
flowchart LR
  A["输入表单"] --> B["JobsAuthDoor"] --> C["宿主异步提交"] --> D["反馈校验结果"]
```

**数据库与版本**　远程头像视频可由宿主注入下载和缓存逻辑，组件接收播放资源与进度，不独立建业务库。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | pubspec.yaml 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | lib/jobs_profile_interactions.dart 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsByPubs/JobsProfileInteractionsByPub 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Flutter 3.50.3 · Dart 3.14.3 · macOS 主机测试。宿主专项测试 通过 3 项，失败 0，跳过 0。头像历史的加载进度、媒体选择取消、滑动与计时重启。 |
| 应用联验 | 5 / 5 | 2026-12-26 · Flutter 3.50.3 · iPhone 17 模拟器 · iOS 27.3 · 独立应用。输入账号和测试值，异步提交后显示宿主返回的校验错误，再次提交成功后清空密码。未连接线上服务。 |
<!-- /component-guide -->

Flutter 项目通过本地 path 依赖接入 `jobs_profile_interactions`。从 `package:jobs_profile_interactions/jobs_profile_interactions.dart` 导入两个 Widget。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、组件接口 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- `JobsAvatarHistory` 接收有序媒体集合。首项为当前头像，每项提供预览，视频项另提供 `VideoPlayerController` 工厂。配置 `onMediaSource` 后，点头像使用 [JobsMediaSourceSheet](../JobsMediaSourceSheetByPub/README.md) 获取相册或照相选择，宿主负责权限与采集。折叠选中、请求移除仍由宿主回调承接。媒体含视频时自动翻页暂停，纯图片轮播可由 `allowsAutomaticPaging` 控制。
- 远程视频可通过 `loadVideo` 由宿主按权限下载、缓存并报告数据比例。未知长度时传 `null`，收到取消信号时结束下载。下载、初始化和缓冲时中央显示旋转指示，已知下载进度同时显示百分比。播放器默认静音，右上角可切换。
- `JobsAuthDoor` 接收本地化、异步提交和历史账号建议。提交请求附模式、账号、密码和记住开关。宿主返回字段及文案以显示错误，并管理账号、密码、业务验证码或会话。可选 `challenge` 用于宿主追加验证控件。

基础工程目录里的「下拉头像为轮播图」「双风格认证」调用包的公开接口。轮播 Demo 可从相册选择图片或视频、用相机拍照，页面会话内保留所选素材，并用随包样片模拟视频分块加载。认证示例账号和密码保留在页面会话内。

目录说明见 [assets/](./assets/README.md)、[lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
