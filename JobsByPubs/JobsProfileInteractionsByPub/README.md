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

> 当前总行数：11（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

Flutter 项目通过本地 path 依赖接入 `jobs_profile_interactions`。从 `package:jobs_profile_interactions/jobs_profile_interactions.dart` 导入两个 Widget。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、组件接口 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- `JobsAvatarHistory` 接收有序媒体集合。首项为当前头像，每项提供预览，视频项另提供 `VideoPlayerController` 工厂。配置 `onMediaSource` 后，点头像使用 [JobsMediaSourceSheet](../JobsMediaSourceSheetByPub/README.md) 获取相册或照相选择，宿主负责权限与采集。折叠选中、请求移除仍由宿主回调承接。媒体含视频时自动翻页暂停，纯图片轮播可由 `allowsAutomaticPaging` 控制。
- 远程视频可通过 `loadVideo` 由宿主按权限下载、缓存并报告数据比例。未知长度时传 `null`，收到取消信号时结束下载。下载、初始化和缓冲时中央显示旋转指示，已知下载进度同时显示百分比。播放器默认静音，右上角可切换。
- `JobsAuthDoor` 接收本地化、异步提交和历史账号建议。提交请求附模式、账号、密码和记住开关。宿主返回字段及文案以显示错误，并管理账号、密码、业务验证码或会话。可选 `challenge` 用于宿主追加验证控件。

基础工程目录里的「下拉头像为轮播图」「双风格认证」调用包的公开接口。轮播 Demo 可从相册选择图片或视频、用相机拍照，页面会话内保留所选素材，并用随包样片模拟视频分块加载。认证示例账号和密码保留在页面会话内。

目录说明见 [assets/](./assets/README.md)、[lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
