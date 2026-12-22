# <span id="前言">Flutter UI 功能平行实现</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、运行与模块边界](#jobs-toc-heading-2)
- [二、功能与入口](#jobs-toc-heading-3)
- [三、资源与语义边界](#jobs-toc-heading-4)
- [四、验证](#jobs-toc-heading-5)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：53（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

本文说明可在主 App 与独立文件运行的 UI 实验；具体原生入口映射见 [ui_parity_mapping.json](./ui_parity_mapping.json)。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、运行与模块边界 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

- 首页注册表：`../lib/pages/demo_hub/ui_parity_catalog.dart`，包含34个实际页面；每页统一位于自己的中文目录，`入口.dart` 包含顶层 `main()`。
- 独立运行：在项目根执行 `flutter run -t lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@朋友圈浏览/朋友圈浏览.dart`，其它页面同理；不通过调用其它 Demo 的 `main()` 替换宿主应用。
- 使用公共 `JobsDemoApp` 预览壳，十语言及白天／黑夜／跟随系统设置可用。页面文案词库为 `../lib/pages/demo_hub/ui_parity_strings.dart`；主目录可注册 `uiParityTranslations`。
- 数据读写优先请求 `DEMO_API_BASE` 指定的服务端，默认 `http://localhost:8080/`，GET／PUT `api/ui-demos/{key}`，请求／响应结构为 `{"value":...}`。900ms超时后保留本地数据，下一次操作继续请求。成功响应的数据会替换演示值，乱序旧写响应不会覆盖较新值。
- 只读主题／绘图／输入事件等计算演示无需伪造后台请求；帖子、评论树、资料、草稿、消息、购物车、卡片状态和选择偏好提供实际请求与本地持久化。

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、功能与入口 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

| 功能 | 页面入口 | 实际交互 |
| --- | --- | --- |
| 朋友圈浏览 | [入口](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@朋友圈浏览/朋友圈浏览.dart) | 本地打包图片、分页缩放预览、点赞、留言、刷新和本地恢复 |
| 个人资料编辑 | [入口](../lib/pages/demos/Section@一些常见功能模块页面/Demo@个人资料编辑/个人资料编辑.dart) | 头像选图、昵称校验、简介、性别、生日、情感、家乡、职业和保存 |
| 发帖草稿 | [入口](../lib/pages/demos/Section@一些常见功能模块页面/Demo@发帖草稿/发帖草稿.dart) | 10字限制、9张图、照片选择、图片重排／删除、≤2MB视频字节持久化和真实预览、保存与离开复核 |
| 聊天与站内信 | [入口](../lib/pages/demos/Section@一些常见功能模块页面/Demo@聊天与站内信/聊天与站内信.dart) | 消息发送、长按回复／删除、未读标记、批量选择删除和持久化 |
| 评论与回复 | [入口](../lib/pages/demos/Section@实用UI@Sys/Demo@评论与回复/评论与回复.dart) | 三种呈现风格，多级回复树、点赞、详情、追加与持久化 |
| 双风格认证 | [入口](../lib/pages/demos/Section@一些常见功能模块页面/Demo@双风格认证/双风格认证.dart) | 同屏变形面板／双卡横滑，登录／注册／找回密码，共享输入保留和校验；本地演示不签发生产令牌 |
| 仪表盘 | [入口](../lib/pages/demos/Section@炫技特效/Demo@仪表盘/仪表盘.dart) | 弧形刻度、动态指针、数值平滑变化和线性进度 |
| 购物车步进 | [入口](../lib/pages/demos/Section@实用工具集/Demo@购物车步进/购物车步进.dart) | 增减、手输数量、0–99约束、总计与本地存储 |
| 骨架与双球刷新 | [入口](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@骨架与双球刷新/骨架与双球刷新.dart) | 呼吸骨架、双球空间运动、刷新加载、真实数据／空态 |
| 点赞与红包雨 | [入口](../lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@点赞与红包雨/点赞与红包雨.dart) | 长按持续冒泡、红包雨生成和点击收集；仅本地视觉教学 |
| 导火索倒计时 | [入口](../lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@导火索倒计时/导火索倒计时.dart) | 沿轮廓的倒计时路径、时长、开始／暂停／重置 |
| 马赛克涂抹 | [入口](../lib/pages/demos/Section@炫技特效/Demo@马赛克涂抹/马赛克涂抹.dart) | 实际RGBA采样，整图／涂抹两模式、启用开关、可调块大小和清空 |
| 镂空遮罩 | [入口](../lib/pages/demos/Section@炫技特效/Demo@镂空遮罩/镂空遮罩.dart) | 真实图片上的圆／矩形透视孔、拖动位置及孔径 |
| 滑动卡片堆 | [入口](../lib/pages/demos/Section@炫技特效/Demo@滑动卡片堆/滑动卡片堆.dart) | 前卡拖动旋转、阈值滑出、后卡上移、撤销恢复和空态 |
| 区间拖动吸边 | [入口](../lib/pages/demos/Section@炫技特效/Demo@区间拖动吸边/区间拖动吸边.dart) | 可配置Y区间、自由拖动与松手吸附左右边缘 |
| 联动分类菜单 | [入口](../lib/pages/demos/Section@一些常见功能模块页面/Demo@联动分类菜单/联动分类菜单.dart) | 左侧定位、右侧反向联动、单页／全部分组、三种宽度配置、无内容回调、异高菜单与重载 |
| 文字布局策略 | [入口](../lib/pages/demos/Section@Label/Demo@文字布局策略/文字布局策略.dart) | Label／Button标题双目标，单／多行省略、缩放、往返／连续自动滚动、自适应宽度、自动／手动换行、富文本和旋转 |
| 交互富文本 | [入口](../lib/pages/demos/Section@Label/Demo@交互富文本/交互富文本.dart) | 450ms长按切背景、点击和触感、内边距与异形角、可点选富文本、复制、文字／图片圆点多行对齐 |
| 控制事件与按钮布局 | [入口](../lib/pages/demos/Section@实用工具集/Demo@控制事件与按钮布局/控制事件与按钮布局.dart) | 普通／按下／禁用／选中／悬停／焦点、四向图文、内边距、主副富文本标题、菜单、长按、旋转防连点和List／Grid覆盖Cell |
| 四向页面转场 | [入口](../lib/pages/demos/Section@安全推页面（高度自定义）/Demo@四向页面转场/四向页面转场.dart) | 四方向真实路由、防重复push、富文本标题、工具栏星标状态、普通／工具栏／内联标题路由 |
| 侧滑多方向配置 | [入口](../lib/pages/demos/Section@安全推页面（高度自定义）/Demo@侧滑多方向配置/侧滑多方向配置.dart) | 四方向抽屉、20%–100%比例、覆盖／跟随模式、手势开合 |
| 弹出容器 | [入口](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@弹出容器/弹出容器.dart) | 50%／90%双停靠Sheet、全屏独立路由、直接锚点Popover、边缘适配、输入与计数状态 |
| 综合选择器 | [入口](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@综合选择器/综合选择器.dart) | 单选、日期、时间、颜色、多选及结果展示 |
| 国家地区区号 | [入口](../lib/pages/demos/Section@实用工具集/Demo@国家地区区号/国家地区区号.dart) | 完整235条区号、十语言地名、名称／ISO／区号搜索和选择持久化 |
| Markdown文档 | [入口](../lib/pages/demos/Section@富文本／普通文本处理/Demo@Markdown文档/Markdown文档.dart) | 本地文件导入、编辑保存、GFM表格／代码／任务清单渲染、选择文本和受限URL打开 |
| Lottie动画 | [入口](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@Lottie动画/Lottie动画.dart) | 随源码编译的自绘轨道JSON、JSON文件导入、播放／暂停／重置／拖动进度／速度／循环 |
| 分组列表与网格 | [入口](../lib/pages/demos/Section@实用UI@Sys/Demo@分组列表与网格/分组列表与网格.dart) | 分组列表／网格、圆角和边距、刷新与空态 |
| 界面环境监听 | [入口](../lib/pages/demos/Section@实用工具集/Demo@界面环境监听/界面环境监听.dart) | 窗口尺寸、主题、像素比、字体、安全区、键盘和生命周期事件观察 |
| 图标字体实验 | [入口](../lib/pages/demos/Section@阿里巴巴矢量图标库/Demo@图标字体实验/图标字体实验.dart) | 原生同款JobsIconfont／Alimama字体、PNG栅格化、官方远图本地兜底、缓存、复用取消、Apple链接与真实系统分享 |
| 跑马灯文字 | [入口](../lib/pages/demos/Section@轮播图/Demo@跑马灯文字/跑马灯文字.dart) | 四方向，连续／间隔／整页三模式，文字按钮与图片轮播，自适应尺寸、拖动、点击／长按、暂停和速度／间隔 |
| 并发通知队列 | [入口](../lib/pages/demos/Section@Flutter专属Demo/Section@原生能力对齐/Demo@并发通知队列/并发通知队列.dart) | 四槽并发、20条延迟入队、按key更新重计时、5秒完成与取消；对应原生CoreTextLearning实际通知功能 |
| 数字标签与按钮动效 | [入口](../lib/pages/demos/Section@Label/Demo@数字标签与按钮动效/数字标签与按钮动效.dart) | Label整数插值／停止，15位过滤，五种按钮主副标题、富文本小数、千分位和逆时针图标 |
| 布局节点实验 | [入口](../lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@布局节点实验/布局节点实验.dart) | Texture十类节点的Flutter等价布局、打乱／追加／按钮追加和动画更新 |
| 播放器实验室 | [入口](../lib/pages/demos/Section@直播项目相关/Demo@播放器实验室/播放器实验室.dart) | 原生播放器、本地／远程／Feed到详情、同view浮窗拖动恢复、暂停／seek／全屏／PiP与真实流量 |

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">三、资源与语义边界 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

图片复用项目已有 `assets/Images/flower.png` 与轮播资源；JobsIconfont单独复用原生字体和Alibaba官方图片，随包首帧／失败兜底，来源、SHA-256和许可边界见 [资源说明](../JobsByPubs/JobsDemoFoundationByPub/assets/iconfont/README.md)。区号数值沿用 Swift 自有 Pod 的 `sortedNameEN.plist`，地名由 Apple Foundation `Locale` 十语数据生成并随 Dart 编译，运行不依赖本机路径。Lottie轨道是Jobs自建向量动画JSON，无远程素材依赖。Markdown使用 `flutter_markdown_plus` 的GFM渲染；它不执行内联HTML或脚本。

聊天、认证、购物车和红包都是功能教学数据，不表示真实消息已送达、账户已认证或发生资金交易。草稿新选视频以≤2MB数据URI保存实际字节，浏览器直接解码，原生预览临时落盘给系统播放器，不再只保存易失效blob路径。旧草稿中的历史外部文件引用仍依赖原文件存在。

## <span id="jobs-toc-heading-5" data-jobs-toc="v2">四、验证 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

`../test/ui_parity_test.dart` 与 `../test/ui_parity_details_test.dart` 的93项测试全部通过，覆盖34页在320×568、德语1.6倍字体的明暗挂载／退出，以及十语词库、购物车、拖卡、区号、push/pop、认证、评论树、API恢复／乱序保护、字体缓存与复用取消、PNG像素尺寸、通知队列、按钮状态、交互Label、数字插值、Sheet／Popover、Texture追加及跑马灯与联动菜单。定向静态分析不压制SDK入口弃用信息，不改变第三方源码。

```shell
flutter test --no-pub test/ui_parity_test.dart test/ui_parity_details_test.dart
```

播放器iOS走真实 `AVPlayerViewController`，Android走原生播放器；iOS流量为播放器accessLog，Android明确展示应用接收流量，不把应用总流量假称单视频消耗。Web使用实际 `video_player`，原生系统PiP、网络流量等按平台能力开放。JobsIconfont的分享在iOS／Android调用系统分享面板，浏览器用 `navigator.share`，不支持时明确反馈。

所有图片选取、文件导入及外部URL打开仍由平台权限和实际资源决定；这些原生系统交互应在目标设备验证。主 App 全量编译、最终功能对照和设备验证由根工程统一执行，不将Widget测试等同于真机权限验收。

<a id="🔚" href="#前言">返回首页</a>
