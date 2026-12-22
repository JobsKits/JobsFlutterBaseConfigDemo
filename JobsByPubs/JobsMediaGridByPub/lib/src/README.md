# <span id="前言">JobsMediaGridByPub/lib/src</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、目录内容](#jobs-toc-heading-2)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：12（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

维护图片、视频网格和媒体预览的内部实现。需要公开使用的能力由上一层的包入口统一导出。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、目录内容 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [`jobs_grid_media.dart`](./jobs_grid_media.dart) · 把图片、视频和选择器数据整理成网格识别的媒体对象
- [`jobs_media_grid_view.dart`](./jobs_media_grid_view.dart) · 显示图片和视频网格，处理添加、删除和打开预览
- [`jobs_media_preview.dart`](./jobs_media_preview.dart) · 提供全屏图片缩放、横向翻页和视频播放
- [`video_file_controller.dart`](./video_file_controller.dart) · 根据编译目标导出本地文件或浏览器的视频控制器实现
- [`video_file_controller_io.dart`](./video_file_controller_io.dart) · 在支持 dart:io 的平台为本地视频文件创建控制器
- [`video_file_controller_web.dart`](./video_file_controller_web.dart) · 在浏览器为可访问的视频地址创建控制器

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
