// 作用：登记Swift 对照的目录条目、源码入口和导航目标。

/// Swift UIKit RootListVC.makeDemo2D() 的目录顺序。
/// 映射只登记已存在的 Flutter 页面；组合功能仍使用原来的独立路由。
typedef SwiftDemoRoute = ({
  String? swiftID,
  String flutterID,
});

const flutterOnlyDemoGroup = 'Flutter 专属 Demo';
const nativeDatabaseDemoSection = '原生数据库';

const swiftCatalogRowTitles = <String, String>{
  'parity-micro-bridge': '微应用 / 微程序：JS 与 Native 白名单桥接',
  'session-isolation': '应用多开：宿主内独立账号会话',
  'parity-mpaas': 'mPaaS：平台能力协议与本地适配器',
  'parity-sandbox': '沙箱环境：命名空间文件与越界拒绝',
  'parity-pwa': 'PWA：原生离线包与 Service Worker',
};

const swiftDemoGroups = <String, List<SwiftDemoRoute>>{
  '微应用与容器技术学习': [
    (
      swiftID: 'JobsMicroApplicationDemoVC',
      flutterID: 'parity-micro-bridge',
    ),
    (
      swiftID: 'JobsMultiSessionDemoVC',
      flutterID: 'session-isolation',
    ),
    (
      swiftID: 'JobsMPaaSDemoVC',
      flutterID: 'parity-mpaas',
    ),
    (
      swiftID: 'JobsSandboxDemoVC',
      flutterID: 'parity-sandbox',
    ),
    (
      swiftID: 'JobsPWADemoVC',
      flutterID: 'parity-pwa',
    ),
    (
      swiftID: null,
      flutterID: 'jobs-remote-kits',
    ),
  ],
  '数据库': [
    (
      swiftID: 'JobsMobileDBDemoVC',
      flutterID: 'jobs-mobile-db',
    ),
    (
      swiftID: 'JobsCoreDataDemoVC',
      flutterID: 'platform-core-data',
    ),
    (
      swiftID: null,
      flutterID: 'legacy-complete-4',
    ),
    (
      swiftID: null,
      flutterID: 'platform-harmony-rdb',
    ),
  ],
  '系统能力与硬件通信': [
    (
      swiftID: 'JobsAppJumpDemoVC',
      flutterID: 'inter-app-launch',
    ),
    (
      swiftID: 'JobsRustOCRDemoVC',
      flutterID: 'rust-ocr',
    ),
    (
      swiftID: 'JobsARKitDemoVC',
      flutterID: 'platform-ar',
    ),
    (
      swiftID: 'JobsAudioRecorderDemoVC',
      flutterID: 'platform-audio',
    ),
    (
      swiftID: 'JobsBluetoothDemoVC',
      flutterID: 'platform-bluetooth',
    ),
    (
      swiftID: 'JobsCoreMotionDemoVC',
      flutterID: 'platform-motion',
    ),
    (
      swiftID: 'JobsSceneDelegateDemoVC',
      flutterID: 'platform-scenes',
    ),
    (
      swiftID: 'JobsMotionAppIconDemoVC',
      flutterID: 'platform-icons',
    ),
    (
      swiftID: 'JobsScreenshotProtectionDemoVC',
      flutterID: 'platform-screen',
    ),
    (
      swiftID: 'JobsLandscapeSwitchDemoVC',
      flutterID: 'platform-system',
    ),
    (
      swiftID: 'JobsClipboardCueDemoVC',
      flutterID: 'legacy-complete-172',
    ),
    (
      swiftID: 'JobsWidgetDemoVC',
      flutterID: 'platform-widget',
    ),
  ],
  'JobsSwiftTimer系列衍生产品': [
    (
      swiftID: 'JobsWorkerDemoVC',
      flutterID: 'throttle-debounce',
    ),
    (
      swiftID: 'TaskCenterComponentDemoVC',
      flutterID: 'task-dependencies',
    ),
    (
      swiftID: 'JobsTimerMgrDemoVC',
      flutterID: 'parity-multi-timer',
    ),
    (
      swiftID: 'JobsImageRotationDemoVC',
      flutterID: 'extra-clock',
    ),
    (
      swiftID: 'AnimatedButtonNumberDemoVC',
      flutterID: 'parallel-animated-number',
    ),
    (
      swiftID: 'JobsMarqueeDemoVC',
      flutterID: 'ui-parity-29',
    ),
    (
      swiftID: 'JobsAvatarHistoryDemoVC',
      flutterID: 'ui-avatar-history',
    ),
    (
      swiftID: 'JobsCountdownDemoVC',
      flutterID: 'legacy-countdown',
    ),
    (
      swiftID: 'ClockDemoVC',
      flutterID: 'parallel-clock',
    ),
    (
      swiftID: 'LuckyWheelDemoVC',
      flutterID: 'legacy-complete-107',
    ),
    (
      swiftID: 'RedPacketRainDemoVC',
      flutterID: 'ui-parity-9',
    ),
    (
      swiftID: 'JobsCountdownLayerDemoVC',
      flutterID: 'ui-parity-10',
    ),
    (
      swiftID: 'JobsSysProgressDemoVC',
      flutterID: 'native-widget-linear-progress-indicator',
    ),
    (
      swiftID: 'JobsProgressDemoVC',
      flutterID: 'extra-progress',
    ),
  ],
  'Label': [
    (
      swiftID: 'AnimationEffectLabelDemoVC',
      flutterID: 'ui-parity-31',
    ),
    (
      swiftID: 'UILabelScrollingDemoVC',
      flutterID: 'ui-parity-16',
    ),
    (
      swiftID: 'JobsInteractiveLabelDemoVC',
      flutterID: 'ui-parity-17',
    ),
    (
      swiftID: 'JobsBulletTextDemoVC',
      flutterID: 'label-bullets',
    ),
    (
      swiftID: 'JobsLabelRotationDemoVC',
      flutterID: 'label-rotation',
    ),
  ],
  '阿里巴巴矢量图标库': [
    (
      swiftID: 'JobsIconfontDemoListVC',
      flutterID: 'ui-parity-28',
    ),
  ],
  'Pods集成@其他外源框架使用示例': [
    (
      swiftID: 'FSPopoverDemoVC',
      flutterID: 'parallel-popup',
    ),
    (
      swiftID: 'PicLoadDemoVC',
      flutterID: 'legacy-complete-98',
    ),
    (
      swiftID: 'BRPickerDemoVC',
      flutterID: 'ui-parity-22',
    ),
    (
      swiftID: 'GKPhotoBrowserByUIKitDemoVC',
      flutterID: 'ui-parity-0',
    ),
    (
      swiftID: 'ComponentKitLikeKitchenSinkVC',
      flutterID: 'ui-parity-32',
    ),
    (
      swiftID: 'LunarDemoVC',
      flutterID: 'extra-lunar',
    ),
    (
      swiftID: 'PDFDemoVC',
      flutterID: 'platform-pdf',
    ),
    (
      swiftID: 'LottieDemoVC',
      flutterID: 'ui-parity-25',
    ),
    (
      swiftID: 'SkeletonViewDemoVC',
      flutterID: 'ui-parity-8',
    ),
    (
      swiftID: 'SwiftEntryKitDemoVC',
      flutterID: 'ui-parity-21',
    ),
  ],
  'Pods集成@网络请求适用示例': [
    (
      swiftID: 'JobsNetworkingListDemoVC',
      flutterID: 'legacy-http',
    ),
    (
      swiftID: 'JobsWebSocketDemoVC',
      flutterID: 'parity-websocket',
    ),
    (
      swiftID: 'MoyaDemoVC',
      flutterID: 'legacy-dio',
    ),
  ],
  '3rd集成@区分设备条件编译': [
    (
      swiftID: 'UnityDemoVC',
      flutterID: 'platform-unity',
    ),
    (
      swiftID: 'FlutterDemoVC',
      flutterID: 'interop-flutter-calls-native',
    ),
  ],
  '直播项目相关': [
    (
      swiftID: 'HKLocalRecordVC',
      flutterID: 'platform-video',
    ),
    (
      swiftID: 'BMPlayerDemoVC',
      flutterID: 'ui-parity-33',
    ),
    (
      swiftID: 'PNPlayerDemoVC',
      flutterID: 'legacy-network-video',
    ),
  ],
  '炫技特效': [
    (
      swiftID: 'FoldTableDemoVC',
      flutterID: 'parallel-groups',
    ),
    (
      swiftID: 'JobsWalletDemoVC',
      flutterID: 'parallel-wallet-cards',
    ),
    (
      swiftID: 'TransparentRegionVC',
      flutterID: 'ui-parity-12',
    ),
    (
      swiftID: 'MosaicDemoListVC',
      flutterID: 'ui-parity-11',
    ),
    (
      swiftID: 'SphereDemoVC',
      flutterID: 'extra-sphere',
    ),
    (
      swiftID: 'IrregularButtonDemoVC',
      flutterID: 'legacy-shapes',
    ),
    (
      swiftID: 'JobsCardStackDemoVC',
      flutterID: 'ui-parity-13',
    ),
    (
      swiftID: 'JobsDockingScrollDemoVC',
      flutterID: 'ui-parity-14',
    ),
    (
      swiftID: 'SlideToUnlockDemoVC',
      flutterID: 'parallel-slide-unlock',
    ),
    (
      swiftID: 'GestureUnlockDemoVC',
      flutterID: 'parallel-pattern-unlock',
    ),
    (
      swiftID: 'FTDashboadDemoVC',
      flutterID: 'ui-parity-6',
    ),
  ],
  '实用UI@Sys': [
    (
      swiftID: 'JobsButtonDemoVC',
      flutterID: 'legacy-complete-12',
    ),
    (
      swiftID: 'UIButtonDemoVC',
      flutterID: 'native-widget-cupertino-button',
    ),
    (
      swiftID: 'UIButtonBackgroundColorDemoVC',
      flutterID: 'legacy-complete-66',
    ),
    (
      swiftID: 'BaseWebViewDemoVC',
      flutterID: 'legacy-complete-151',
    ),
    (
      swiftID: 'UITextFieldDemoVC',
      flutterID: 'legacy-extra-input',
    ),
    (
      swiftID: 'JobsHandwritingDemoVC',
      flutterID: 'handwriting',
    ),
    (
      swiftID: 'EmptyTableViewDemoVC',
      flutterID: 'parallel-empty',
    ),
    (
      swiftID: 'JobsContactIndexDemoVC',
      flutterID: 'ui-contact-index',
    ),
    (
      swiftID: 'EmptyCollectionViewDemoVC',
      flutterID: 'ui-parity-26',
    ),
    (
      swiftID: 'JobsSwiftCommentDemoVC',
      flutterID: 'ui-parity-4',
    ),
    (
      swiftID: 'JobsSwiftSearcherDemoVC',
      flutterID: 'parallel-search',
    ),
  ],
  '实用工具集': [
    (
      swiftID: 'JobsDebugPanelDemoVC',
      flutterID: 'parity-debug',
    ),
    (
      swiftID: 'LocalNotificationDemoVC',
      flutterID: 'legacy-complete-59',
    ),
    (
      swiftID: 'JobsSwiftRefresherDemoVC',
      flutterID: 'legacy-extra-refresh',
    ),
    (
      swiftID: 'KeyboardDemoVC',
      flutterID: 'legacy-keyboard',
    ),
    (
      swiftID: 'PhotoAlbumDemoVC',
      flutterID: 'extra-photo',
    ),
    (
      swiftID: 'JobsSaltedImageStoreDemoVC',
      flutterID: 'parity-image-store',
    ),
    (
      swiftID: 'JobsRandomNumberDemoVC',
      flutterID: 'parity-random',
    ),
    (
      swiftID: 'JobsSwiftCountryCodeCtrlDemoVC',
      flutterID: 'ui-parity-23',
    ),
    (
      swiftID: 'JobsSwiftCalendarDemoVC',
      flutterID: 'calendar',
    ),
    (
      swiftID: 'JobsSwiftExcelDemoVC',
      flutterID: 'extra-excel',
    ),
    (
      swiftID: 'JobsSwiftPatchDemoVC',
      flutterID: 'parity-patch',
    ),
    (
      swiftID: 'JobsControlEventsDemoVC',
      flutterID: 'ui-parity-18',
    ),
    (
      swiftID: 'JobsSwiftNumberStepperDemoVC',
      flutterID: 'ui-parity-7',
    ),
    (
      swiftID: 'JobsSwiftGraphicCaptchaDemoVC',
      flutterID: 'graphic-captcha',
    ),
    (
      swiftID: 'TabBarDemoVC',
      flutterID: 'legacy-bottom-tabs',
    ),
    (
      swiftID: 'ToastDemoVC',
      flutterID: 'parity-toast',
    ),
    (
      swiftID: 'UIAlertDemoVC',
      flutterID: 'native-widget-alert-dialog',
    ),
    (
      swiftID: 'QRCodeDemoVC',
      flutterID: 'parity-barcode',
    ),
    (
      swiftID: 'CNIDDemoVC',
      flutterID: 'parity-cnid',
    ),
    (
      swiftID: 'TraitChangeDemoVC',
      flutterID: 'ui-parity-27',
    ),
    (
      swiftID: 'JobsOpenDemoVC',
      flutterID: 'parity-open-url',
    ),
  ],
  '一些常见功能模块页面': [
    (
      swiftID: 'MessageListDemoVC',
      flutterID: 'ui-parity-3',
    ),
    (
      swiftID: 'JobsPostDraftDemoVC',
      flutterID: 'ui-parity-2',
    ),
    (
      swiftID: 'LGOEditProfileDemoVC',
      flutterID: 'ui-parity-1',
    ),
    (
      swiftID: 'HomeLinkageDemoListVC',
      flutterID: 'legacy-linked-tabs',
    ),
    (
      swiftID: 'HomeLinkageDemoListVC',
      flutterID: 'ui-parity-15',
    ),
    (
      swiftID: 'JobsAppDoorDemoVC',
      flutterID: 'ui-parity-5',
    ),
  ],
  'JXSegmentedView': [
    (
      swiftID: 'CashbackRootVC',
      flutterID: 'legacy-category',
    ),
  ],
  '富文本/普通文本处理': [
    (
      swiftID: 'JobsMarkdownDocumentsDemoVC',
      flutterID: 'ui-parity-24',
    ),
    (
      swiftID: 'RichTextDemoVC',
      flutterID: 'legacy-complete-150',
    ),
    (
      swiftID: 'JobsTextDemoVC',
      flutterID: 'legacy-complete-163',
    ),
    (
      swiftID: 'JobsStringCompressionDemoVC',
      flutterID: 'parity-compression',
    ),
  ],
  '安全推页面（高度自定义）': [
    (
      swiftID: 'JobsViewPushDemoVC',
      flutterID: 'ui-parity-19',
    ),
    (
      swiftID: 'JobsSideDrawerDemoVC',
      flutterID: 'ui-parity-20',
    ),
  ],
  '其他': [
    (
      swiftID: 'SwiftPackageManagerDemoVC',
      flutterID: 'parity-protocols',
    ),
    (
      swiftID: 'SafeCodableDemoVC',
      flutterID: 'parity-safe-decode',
    ),
    (
      swiftID: 'SnowflakeDemoVC',
      flutterID: 'snowflake',
    ),
  ],
};
