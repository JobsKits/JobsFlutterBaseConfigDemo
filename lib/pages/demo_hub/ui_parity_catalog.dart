import 'legacy_catalog.dart';
import '../demos/Section@轮播图/Demo@头像历史/头像历史.dart' as avatar_history;
import '../demos/Section@实用UI@Sys/Demo@联系人字母索引/联系人字母索引.dart' as contact_index;
import '../demos/Section@Pods集成@其他外源框架使用示例/Demo@朋友圈浏览/朋友圈浏览.dart' as ui0;
import '../demos/Section@Flutter专属Demo/Section@基础功能与导航容器/Demo@九宫格/九宫格.dart' as media_grid;
import '../demos/Section@一些常见功能模块页面/Demo@个人资料编辑/个人资料编辑.dart' as ui1;
import '../demos/Section@一些常见功能模块页面/Demo@发帖草稿/发帖草稿.dart' as ui2;
import '../demos/Section@一些常见功能模块页面/Demo@聊天与站内信/聊天与站内信.dart' as ui3;
import '../demos/Section@实用UI@Sys/Demo@评论与回复/评论与回复.dart' as ui4;
import '../demos/Section@一些常见功能模块页面/Demo@双风格认证/双风格认证.dart' as ui5;
import '../demos/Section@炫技特效/Demo@仪表盘/仪表盘.dart' as ui6;
import '../demos/Section@实用工具集/Demo@购物车步进/购物车步进.dart' as ui7;
import '../demos/Section@Pods集成@其他外源框架使用示例/Demo@骨架与双球刷新/骨架与双球刷新.dart' as ui8;
import '../demos/Section@JobsSwiftTimer系列衍生产品/Demo@点赞与红包雨/点赞与红包雨.dart' as ui9;
import '../demos/Section@JobsSwiftTimer系列衍生产品/Demo@导火索倒计时/导火索倒计时.dart' as ui10;
import '../demos/Section@炫技特效/Demo@马赛克涂抹/马赛克涂抹.dart' as ui11;
import '../demos/Section@炫技特效/Demo@镂空遮罩/镂空遮罩.dart' as ui12;
import '../demos/Section@炫技特效/Demo@滑动卡片堆/滑动卡片堆.dart' as ui13;
import '../demos/Section@炫技特效/Demo@区间拖动吸边/区间拖动吸边.dart' as ui14;
import '../demos/Section@一些常见功能模块页面/Demo@联动分类菜单/联动分类菜单.dart' as ui15;
import '../demos/Section@Label/Demo@文字布局策略/文字布局策略.dart' as ui16;
import '../demos/Section@Label/Demo@交互富文本/交互富文本.dart' as ui17;
import '../demos/Section@实用工具集/Demo@控制事件与按钮布局/控制事件与按钮布局.dart' as ui18;
import '../demos/Section@安全推页面（高度自定义）/Demo@四向页面转场/四向页面转场.dart' as ui19;
import '../demos/Section@安全推页面（高度自定义）/Demo@侧滑多方向配置/侧滑多方向配置.dart' as ui20;
import '../demos/Section@Pods集成@其他外源框架使用示例/Demo@弹出容器/弹出容器.dart' as ui21;
import '../demos/Section@Pods集成@其他外源框架使用示例/Demo@综合选择器/综合选择器.dart' as ui22;
import '../demos/Section@实用工具集/Demo@国家地区区号/国家地区区号.dart' as ui23;
import '../demos/Section@富文本／普通文本处理/Demo@Markdown文档/Markdown文档.dart' as ui24;
import '../demos/Section@Pods集成@其他外源框架使用示例/Demo@Lottie动画/Lottie动画.dart' as ui25;
import '../demos/Section@实用UI@Sys/Demo@分组列表与网格/分组列表与网格.dart' as ui26;
import '../demos/Section@实用工具集/Demo@界面环境监听/界面环境监听.dart' as ui27;
import '../demos/Section@阿里巴巴矢量图标库/Demo@图标字体实验/图标字体实验.dart' as ui28;
import '../demos/Section@轮播图/Demo@跑马灯文字/跑马灯文字.dart' as ui29;
import '../demos/Section@Flutter专属Demo/Section@原生能力对齐/Demo@并发通知队列/并发通知队列.dart' as ui30;
import '../demos/Section@Label/Demo@数字标签与按钮动效/数字标签与按钮动效.dart' as ui31;
import '../demos/Section@Pods集成@其他外源框架使用示例/Demo@布局节点实验/布局节点实验.dart' as ui32;
import '../demos/Section@直播项目相关/Demo@播放器实验室/播放器实验室.dart' as ui33;
import '../demos/Section@Label/Demo@UILabel文字旋转/UILabel文字旋转.dart' as label_rotation;
import '../demos/Section@Label/Demo@带小圆点文本及对齐/带小圆点文本及对齐.dart' as label_bullets;

// 作用：登记界面功能对照的目录条目、源码入口和导航目标。

final uiParityDemos = <LegacyDemoEntry>[
  LegacyDemoEntry(
    id: 'label-bullets',
    title: label_bullets.bulletTextTitle,
    group: 'Label',
    sourcePath: 'lib/pages/demos/Section@Label/Demo@带小圆点文本及对齐/带小圆点文本及对齐.dart',
    description: label_bullets.bulletTextDescription,
    builder: (_) => const label_bullets.BulletTextDemo(),
  ),
  LegacyDemoEntry(
    id: 'label-rotation',
    title: label_rotation.labelRotationTitle,
    group: 'Label',
    sourcePath: 'lib/pages/demos/Section@Label/Demo@UILabel文字旋转/UILabel文字旋转.dart',
    description: label_rotation.labelRotationDescription,
    builder: (_) => const label_rotation.LabelRotationDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-contact-index',
    title: '联系人字母索引',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用UI@Sys/Demo@联系人字母索引/联系人字母索引.dart',
    description: contact_index.demoDescription,
    tags: const ['JobsContactIndex'],
    builder: (_) => const contact_index.ContactIndexDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-avatar-history',
    title: avatar_history.avatarHistoryTitle,
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@轮播图/Demo@头像历史/头像历史.dart',
    description: avatar_history.demoDescription,
    tags: const ['JobsAvatarHistoryDemoVC'],
    builder: (_) => const avatar_history.AvatarHistoryDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-media-grid',
    title: '九宫格',
    group: '基础功能与导航容器',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@基础功能与导航容器/Demo@九宫格/九宫格.dart',
    description: media_grid.demoDescription,
    tags: const ['JobsMediaGrid', '图片', '视频'],
    builder: (_) => const media_grid.MediaGridDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-0',
    title: '朋友圈浏览',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@朋友圈浏览/朋友圈浏览.dart',
    description: ui0.demoDescription,
    tags: const [
      "JobsSwiftParityMomentsPreviewDemoVC",
      "GKPhotoBrowserByUIKitDemoVC",
      "GKPhotoBrowserByTextureSwiftSupportDemoVC",
    ],
    builder: (_) => const ui0.MomentsBrowserDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-1',
    title: '个人资料编辑',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@一些常见功能模块页面/Demo@个人资料编辑/个人资料编辑.dart',
    description: ui1.demoDescription,
    tags: const ["LGOEditProfileDemoVC", "JobsSwiftParityEditProfileDemoVC"],
    builder: (_) => const ui1.ProfileEditorDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-2',
    title: '发帖草稿',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@一些常见功能模块页面/Demo@发帖草稿/发帖草稿.dart',
    description: ui2.demoDescription,
    tags: const ["JobsPostDraftDemoVC", "JobsPostVC"],
    builder: (_) => const ui2.PostDraftDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-3',
    title: '消息',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@一些常见功能模块页面/Demo@聊天与站内信/聊天与站内信.dart',
    description: ui3.demoDescription,
    tags: const [
      "LiveChatDemoVC",
      "JobsIMShowVC",
      "MessageListDemoVC",
      "UITableViewCellEditorVC",
      "聊天与站内信",
    ],
    builder: (_) => const ui3.ChatInboxDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-4',
    title: '评论与回复',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用UI@Sys/Demo@评论与回复/评论与回复.dart',
    description: ui4.demoDescription,
    tags: const ["JobsSwiftCommentDemoVC", "JobsOCCommentDemoVC"],
    builder: (_) => const ui4.CommentsDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-5',
    title: '双风格认证',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@一些常见功能模块页面/Demo@双风格认证/双风格认证.dart',
    description: ui5.demoDescription,
    tags: const ["JobsAppDoorDemoVC", "JobsAppDoorDemoListVC"],
    builder: (_) => const ui5.AuthStylesDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-6',
    title: '仪表盘',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@仪表盘/仪表盘.dart',
    description: ui6.demoDescription,
    tags: const ["FTDashboadDemoVC", "JobsSwiftParityDashboardDemoVC"],
    builder: (_) => const ui6.GaugeDashboardDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-7',
    title: '购物车步进',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@购物车步进/购物车步进.dart',
    description: ui7.demoDescription,
    tags: const ["JobsOCNumberStepperDemoVC", "JobsSwiftNumberStepperDemoVC"],
    builder: (_) => const ui7.CartStepperDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-8',
    title: '骨架与双球刷新',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@骨架与双球刷新/骨架与双球刷新.dart',
    description: ui8.demoDescription,
    tags: const [
      "SkeletonViewDemoVC",
      "JobsOCSkeletonViewDemoVC",
      "JobsDouyinRefreshDemoVC",
    ],
    builder: (_) => const ui8.SkeletonRefreshDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-9',
    title: '点赞与红包雨',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@点赞与红包雨/点赞与红包雨.dart',
    description: ui9.demoDescription,
    tags: const [
      "JobsLongPressLikeDemoVC",
      "JobsRedPacketRainDemoVC",
      "RedPacketRainDemoVC",
    ],
    builder: (_) => const ui9.LikeRainDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-10',
    title: '导火索倒计时',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@导火索倒计时/导火索倒计时.dart',
    description: ui10.demoDescription,
    tags: const [
      "JobsCountdownLayerDemoVC",
      "JobsSysProgressDemoVC",
      "JobsProgressDemoVC",
    ],
    builder: (_) => const ui10.FuseCountdownDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-11',
    title: '马赛克涂抹',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@马赛克涂抹/马赛克涂抹.dart',
    description: ui11.demoDescription,
    tags: const ["JobsMosaicDemoListVC", "MosaicDemoListVC"],
    builder: (_) => const ui11.MosaicBrushDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-12',
    title: '镂空遮罩',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@镂空遮罩/镂空遮罩.dart',
    description: ui12.demoDescription,
    tags: const ["TransparentRegionVC"],
    builder: (_) => const ui12.CutoutMaskDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-13',
    title: '滑动卡片堆',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@滑动卡片堆/滑动卡片堆.dart',
    description: ui13.demoDescription,
    tags: const ["JobsCardStackDemoVC", "GXCardViewDemoVC"],
    builder: (_) => const ui13.SwipeCardsDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-14',
    title: '区间拖动吸边',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@区间拖动吸边/区间拖动吸边.dart',
    description: ui14.demoDescription,
    tags: const ["JobsDockingScrollDemoVC", "JobsScrollViewVC"],
    builder: (_) => const ui14.BoundedDockDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-15',
    title: '联动分类菜单',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@一些常见功能模块页面/Demo@联动分类菜单/联动分类菜单.dart',
    description: ui15.demoDescription,
    tags: const ["JobsVerticalMenuMainVC", "JobsLinkageMenuViewDemoVC"],
    showsCatalogSubtitle: false,
    builder: (_) => const ui15.LinkedMenuDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-16',
    title: '文字布局策略',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Label/Demo@文字布局策略/文字布局策略.dart',
    description: ui16.demoDescription,
    tags: const [
      "UILabelScrollingDemoVC",
      "JobsLabelBehaviorDemoVC",
      "TestLabelVC",
      "JobsLabelRotationDemoVC",
      "UILabelWordRotatingVC",
    ],
    builder: (_) => const ui16.TextStrategiesDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-17',
    title: '交互富文本',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Label/Demo@交互富文本/交互富文本.dart',
    description: ui17.demoDescription,
    tags: const [
      "JobsInteractiveLabelDemoVC",
      "TestBaseLabelVC",
      "JobsBulletTextDemoVC",
      "PointLabTestVC",
    ],
    builder: (_) => const ui17.InteractiveTextDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-18',
    title: '控制事件与按钮布局',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@控制事件与按钮布局/控制事件与按钮布局.dart',
    description: ui18.demoDescription,
    tags: const [
      "JobsControlEventsDemoVC",
      "JobsSwiftParityControlEventsDemoVC",
      "JobsButtonCoverCellDemoListVC",
      "CustomBtnVC",
      "UIButtonBackgroundColorDemoVC",
      "UIButtonDemoVC",
      "JobsButtonDemoVC",
      "ButtonMenuDemoView",
    ],
    builder: (_) => const ui18.ControlEventsDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-19',
    title: '四向页面转场',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@安全推页面（高度自定义）/Demo@四向页面转场/四向页面转场.dart',
    description: ui19.demoDescription,
    tags: const [
      "JobsNavigationDemoVC",
      "JobsViewPushDemoVC",
      "SafetyPushDemoVC",
      "JobsPresentingVC",
      "DirectionalPushDemoView",
      "NavigationDemoView",
    ],
    builder: (_) => const ui19.DirectionalNavigationDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-20',
    title: '侧滑多方向配置',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@安全推页面（高度自定义）/Demo@侧滑多方向配置/侧滑多方向配置.dart',
    description: ui20.demoDescription,
    tags: const ["JobsSideDrawerDemoVC"],
    builder: (_) => const ui20.DrawerConfigurationDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-21',
    title: '弹出容器',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@弹出容器/弹出容器.dart',
    description: ui21.demoDescription,
    tags: const [
      "FSPopoverDemoVC",
      "SwiftEntryKitDemoVC",
      "JXCategoryPopupVC",
      "PresentationDemoView",
      "AlertDialogDemoView",
    ],
    builder: (_) => const ui21.PresentationContainersDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-22',
    title: '综合选择器',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@综合选择器/综合选择器.dart',
    description: ui22.demoDescription,
    tags: const ["BRPickerDemoVC", "PickersDemoView"],
    builder: (_) => const ui22.PickerLaboratoryDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-23',
    title: '国家地区区号',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@国家地区区号/国家地区区号.dart',
    description: ui23.demoDescription,
    tags: const ["JobsSwiftCountryCodeCtrlDemoVC", "JobsOCCountryCodeCtrl"],
    builder: (_) => const ui23.CountryCallingCodesDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-24',
    title: 'Markdown文档',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@富文本／普通文本处理/Demo@Markdown文档/Markdown文档.dart',
    description: ui24.demoDescription,
    tags: const [
      "JobsMarkdownDocumentsDemoVC",
      "JobsOCMarkdownDocumentsDemoVC",
    ],
    builder: (_) => const ui24.MarkdownDocumentsDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-25',
    title: 'Lottie动画',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@Lottie动画/Lottie动画.dart',
    description: ui25.demoDescription,
    tags: const ["LottieDemoVC"],
    builder: (_) => const ui25.LottieAnimationDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-26',
    title: '分组列表与网格',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用UI@Sys/Demo@分组列表与网格/分组列表与网格.dart',
    description: ui26.demoDescription,
    tags: const [
      "EmptyTableViewDemoVC",
      "EmptyCollectionViewDemoVC",
      "UITableViewCellCornerDemoVC",
      "CustomTableViewCellVC",
      "ListFormDemoView",
      "LayoutDemoView",
    ],
    builder: (_) => const ui26.GroupedCollectionDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-27',
    title: '界面环境监听',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@界面环境监听/界面环境监听.dart',
    description: ui27.demoDescription,
    tags: const [
      "JobsSwiftParityTraitChangeDemoVC",
      "ControlValuesDemoView",
      "JobsSwiftUIDebugPanelDemoView",
    ],
    builder: (_) => const ui27.EnvironmentObserverDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-28',
    title: '图标字体实验',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@阿里巴巴矢量图标库/Demo@图标字体实验/图标字体实验.dart',
    description: ui28.demoDescription,
    tags: const ["JobsIconfontDemoListVC", "AsyncLinkShareDemoView"],
    builder: (_) => const ui28.IconFontLaboratoryDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-29',
    title: '跑马灯文字',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@轮播图/Demo@跑马灯文字/跑马灯文字.dart',
    description: ui29.demoDescription,
    tags: const ["JobsMarqueeDemoVC", "JobsMarqueeViewDemoVC"],
    builder: (_) => const ui29.MarqueeTextDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-30',
    title: '并发通知队列',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生能力对齐/Demo@并发通知队列/并发通知队列.dart',
    description: ui30.demoDescription,
    tags: const ["CoreTextLearningVC"],
    builder: (_) => const ui30.ConcurrentNotificationsDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-31',
    title: '数字标签与按钮动效',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Label/Demo@数字标签与按钮动效/数字标签与按钮动效.dart',
    description: ui31.demoDescription,
    tags: const [
      "JobsAnimatedNumberLabelDemoVC",
      "AnimationEffectLabelDemoVC",
      "AnimatedButtonNumberDemoVC",
      "JobsSwiftParityAnimatedButtonNumberDemoVC",
    ],
    builder: (_) => const ui31.AnimatedNumbersDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-32',
    title: '布局节点实验',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@布局节点实验/布局节点实验.dart',
    description: ui32.demoDescription,
    tags: const ["ComponentKitLikeKitchenSinkVC"],
    builder: (_) => const ui32.LayoutNodesDemo(),
  ),
  LegacyDemoEntry(
    id: 'ui-parity-33',
    title: '播放器实验室',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@直播项目相关/Demo@播放器实验室/播放器实验室.dart',
    description: ui33.demoDescription,
    tags: const ["BMPlayerDemoVC", "PNPlayerDemoVC", "JobsZFPlayerDemoListVC"],
    builder: (_) => const ui33.PlayerLaboratoryDemo(),
  ),
];
