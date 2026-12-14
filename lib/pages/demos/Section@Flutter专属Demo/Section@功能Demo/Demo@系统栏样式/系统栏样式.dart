import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import '系统栏样式文案.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

// 作用：切换白底、黑底和应用默认样式，查看 SystemUiOverlayStyle 的八项配置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@系统栏样式/系统栏样式.dart"

void main() {
  registerSystemUiOverlayStyleTranslations();
  runApp(
    const JobsDemoApp(
      title: systemUiOverlayStyleTitle,
      home: SystemUiOverlayStyleDemo(
        standalone: true,
      ),
      showSettings: false,
    ),
  );
}

const systemUiOverlayStyleTitle = '系统栏样式';
const systemUiOverlayStyleDescription =
    '切换白底、黑底和应用默认样式，查看 SystemUiOverlayStyle 的八项配置。白底和黑底方案可以调整 Android 透明系统栏的对比度保护。移动端将样式交给系统，所有平台均可查看预览。';

void registerSystemUiOverlayStyleTranslations() {
  JobsDemoStrings.registerTranslations({
    ...systemUiOverlayStyleLabels,
    systemUiOverlayStyleTitle: systemUiOverlayStyleTitles,
    systemUiOverlayStyleDescription: [
      systemUiOverlayStyleDescription,
      '切換白底、黑底和應用程式預設樣式，查看狀態列與系統導覽列的八項設定。行動裝置將樣式交給系統。Android 邊到邊模式下，頁面會為透明系統列繪製底色。所有平台均可查看預覽。',
      'རྒྱབ་ལྗོངས་དཀར་ནག་དང་ཉེར་སྤྱོད་སྔོན་སྒྲིག་བརྗེས་ནས་གནས་སྟངས་སྟར་དང་འགྲུལ་སྐྱོད་སྟར་གྱི་སྒྲིག་ཆས་བརྒྱད་ལ་ལྟ་ཐུབ། ལག་ཐོག་སྒྲིག་ཆས་ཀྱིས་རྣམ་པ་དེ་མ་ལག་ལ་སྤྲོད། Android ཡི་མཐའ་ནས་མཐའ་བར་གྱི་རྣམ་པར་ཤོག་ངོས་ཀྱིས་གསལ་བའི་སྟར་གྱི་རྒྱབ་ལྗོངས་འབྲི། སྟེགས་བུ་ཚང་མར་སྔོན་ལྟ་བྱ་ཐུབ།',
      'Choose white, black, or the app default to inspect eight status and navigation bar settings. Mobile devices apply the style through the system. In Android edge-to-edge mode the page paints behind transparent system bars. The preview works on every platform.',
      '白、黒、アプリ既定を切り替え、ステータスバーとシステムナビゲーションバーの 8 項目を確認できます。モバイルではスタイルを OS に渡します。Android のエッジツーエッジ表示ではページが透明なシステムバーの背景を描画します。プレビューは全プラットフォームで利用できます。',
      'Choisissez le fond blanc, noir ou le style par défaut pour examiner huit réglages des barres d’état et de navigation. Sur mobile, le style est transmis au système. En mode bord à bord sur Android, la page dessine derrière les barres transparentes. L’aperçu fonctionne sur toutes les plateformes.',
      'Elige blanco, negro o el valor predeterminado para consultar ocho ajustes de las barras de estado y navegación. En móviles, el estilo se aplica a través del sistema. En el modo de borde a borde de Android, la página dibuja detrás de las barras transparentes. La vista previa funciona en todas las plataformas.',
      'Wählen Sie Weiß, Schwarz oder den App-Standard, um acht Einstellungen der Status- und Navigationsleisten zu prüfen. Mobil wird der Stil an das System übergeben. Im Android-Modus von Rand zu Rand zeichnet die Seite hinter transparenten Systemleisten. Die Vorschau funktioniert auf allen Plattformen.',
      'Выберите белый, чёрный или стандартный вариант, чтобы проверить восемь параметров панелей состояния и навигации. На мобильных устройствах стиль передаётся системе. В полноэкранном режиме Android страница рисует фон за прозрачными системными панелями. Предпросмотр доступен на всех платформах.',
      '흰색, 검은색 또는 앱 기본값을 선택하고 상태 표시줄과 탐색 표시줄의 여덟 가지 설정을 확인하세요. 모바일에서는 스타일을 시스템에 전달합니다. Android의 에지 투 에지 모드에서는 페이지가 투명한 시스템 표시줄 뒤에 배경을 그립니다. 미리보기는 모든 플랫폼에서 사용할 수 있습니다.',
    ],
  });
}

enum _OverlayPreset {
  appDefault('应用默认', null),
  light('白底', Brightness.light),
  dark('黑底', Brightness.dark);

  const _OverlayPreset(
    this.label,
    this.brightness,
  );

  final String label;
  final Brightness? brightness;
}

class SystemUiOverlayStyleDemo extends StatefulWidget {
  const SystemUiOverlayStyleDemo({
    super.key,
    this.standalone = false,
  });

  final bool standalone;

  @override
  State<SystemUiOverlayStyleDemo> createState() =>
      _SystemUiOverlayStyleDemoState();
}

class _SystemUiOverlayStyleDemoState extends State<SystemUiOverlayStyleDemo> {
  _OverlayPreset _preset = _OverlayPreset.appDefault;
  bool _statusBarContrastEnforced = false;
  bool _navigationBarContrastEnforced = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scale = JobsDemoScale.of(context);
    final colors = theme.colorScheme;
    final presetBrightness = _preset.brightness;
    final style = presetBrightness == null
        ? jobsDemoSystemOverlayStyle(theme.brightness)
        : jobsDemoSystemOverlayStyle(
            presetBrightness,
            statusBarContrastEnforced: _statusBarContrastEnforced,
            navigationBarContrastEnforced: _navigationBarContrastEnforced,
          );
    final statusBackground = style.statusBarColor ?? colors.surface;
    final navigationBackground =
        style.systemNavigationBarColor ?? colors.surface;

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(
          tr(
            context,
            systemUiOverlayStyleTitle,
          ),
        ),
        description: systemUiOverlayStyleDescription,
        backgroundColor: statusBackground,
        foregroundColor: _iconColor(style.statusBarIconBrightness),
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: style,
        actions: [
          if (widget.standalone)
            IconButton(
              tooltip: tr(context, '演示设置'),
              icon: Icon(
                Icons.tune,
                size: scale.radius(24),
              ),
              // 从底部显示一个模态路由。builder 构建面板，关闭时可把选择结果交还调用者。
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => const JobsDemoSettingsPanel(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AnnotatedRegion<SystemUiOverlayStyle>(
        key: const ValueKey('system-overlay-navigation-region'),
        value: style,
        child: ColoredBox(
          color: navigationBackground,
          // SafeArea 避开系统栏和屏幕缺口。top、bottom 等开关决定哪些方向需要留出空间。
          child: const SafeArea(
            top: false,
            child: SizedBox.shrink(),
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.all(scale.radius(16)),
          children: [
            Wrap(
              spacing: scale.width(8),
              runSpacing: scale.height(8),
              children: [
                for (final preset in _OverlayPreset.values)
                  ChoiceChip(
                    key: ValueKey('system-overlay-preset-${preset.name}'),
                    label: Text(tr(context, preset.label)),
                    selected: preset == _preset,
                    onSelected: (_) => setState(() => _preset = preset),
                  ),
              ],
            ),
            SizedBox(
              height: scale.height(16),
            ),
            Text(
              tr(context, '系统栏预览'),
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(
              height: scale.height(8),
            ),
            _OverlayPreview(
              style: style,
              statusBackground: statusBackground,
              navigationBackground: navigationBackground,
            ),
            SizedBox(
              height: scale.height(16),
            ),
            if (presetBrightness != null) ...[
              SwitchListTile(
                key: const ValueKey('system-overlay-status-contrast'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  tr(context, '状态栏对比度保护'),
                  style: theme.textTheme.bodyMedium,
                ),
                value: _statusBarContrastEnforced,
                onChanged: (value) =>
                    setState(() => _statusBarContrastEnforced = value),
              ),
              SwitchListTile(
                key: const ValueKey('system-overlay-navigation-contrast'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  tr(context, '导航栏对比度保护'),
                  style: theme.textTheme.bodyMedium,
                ),
                value: _navigationBarContrastEnforced,
                onChanged: (value) =>
                    setState(() => _navigationBarContrastEnforced = value),
              ),
            ],
            for (final (name, value) in _properties(style))
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: scale.height(4),
                ),
                child: Wrap(
                  spacing: scale.width(10),
                  runSpacing: scale.height(2),
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      value,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

List<(String, String)> _properties(SystemUiOverlayStyle style) => [
  ('statusBarColor', _hex(style.statusBarColor)), // 状态栏背景颜色。
  (
    'statusBarIconBrightness',
    _brightness(style.statusBarIconBrightness),
  ), // Android 状态栏图标的明暗。
  (
    'statusBarBrightness',
    _brightness(style.statusBarBrightness),
  ), // iOS 状态栏所依据的背景明暗。
  (
    'systemStatusBarContrastEnforced',
    style.systemStatusBarContrastEnforced.toString(),
  ), // Android 透明状态栏是否启用系统对比度保护。
  (
    'systemNavigationBarColor',
    _hex(style.systemNavigationBarColor),
  ), // Android 导航栏背景颜色。
  (
    'systemNavigationBarIconBrightness',
    _brightness(style.systemNavigationBarIconBrightness),
  ), // Android 导航键或手势指示条的明暗。
  (
    'systemNavigationBarDividerColor',
    _hex(style.systemNavigationBarDividerColor),
  ), // 支持该效果的 Android 导航栏分割线。
  (
    'systemNavigationBarContrastEnforced',
    style.systemNavigationBarContrastEnforced.toString(),
  ), // Android 透明导航栏是否启用系统对比度保护。
];

String _hex(Color? color) => color == null
    ? 'null'
    : '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

String _brightness(Brightness? brightness) =>
    brightness == null ? 'null' : 'Brightness.${brightness.name}';

Color _iconColor(Brightness? brightness) =>
    brightness == Brightness.light ? Colors.white : Colors.black;

class _OverlayPreview extends StatelessWidget {
  const _OverlayPreview({
    required this.style,
    required this.statusBackground,
    required this.navigationBackground,
  });

  final SystemUiOverlayStyle style;
  final Color statusBackground;
  final Color navigationBackground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scale = JobsDemoScale.of(context);
    final statusForeground = _iconColor(style.statusBarIconBrightness);

    return DecoratedBox(
      decoration: DemoDecorations.outline(
        radius: scale.radius(12),
        stroke: colors.outline,
        width: scale.radius(1),
      ),
      child: Padding(
        padding: EdgeInsets.all(scale.radius(1)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(scale.radius(11)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                key: const ValueKey('system-overlay-preview-status'),
                color: statusBackground,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: scale.width(12),
                    vertical: scale.height(8),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '09:41',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: statusForeground,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.signal_cellular_alt,
                        color: statusForeground,
                        size: scale.radius(16),
                      ),
                      SizedBox(
                        width: scale.width(4),
                      ),
                      Icon(
                        Icons.battery_full,
                        color: statusForeground,
                        size: scale.radius(16),
                      ),
                    ],
                  ),
                ),
              ),
              ColoredBox(
                color: colors.surfaceContainer,
                child: SizedBox(
                  height: scale.height(34),
                ),
              ),
              ColoredBox(
                color:
                    style.systemNavigationBarDividerColor ?? Colors.transparent,
                child: SizedBox(
                  height: scale.height(1),
                ),
              ),
              ColoredBox(
                key: const ValueKey('system-overlay-preview-navigation'),
                color: navigationBackground,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: scale.height(8),
                  ),
                  child: Center(
                    child: DecoratedBox(
                      decoration: DemoDecorations.rounded(
                        color: _iconColor(
                          style.systemNavigationBarIconBrightness,
                        ),
                        radius: scale.radius(2),
                      ),
                      child: SizedBox(
                        width: scale.width(92),
                        height: scale.height(4),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
