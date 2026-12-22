import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
// The standalone preview exercises the SDK app roots alongside GetX.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' as sdk_cupertino;
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk_material;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' show GetCupertinoApp, GetMaterialApp;
import 'package:jobs_adaptive_ui/jobs_adaptive_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：切换控件的源码写法，观察两种写法如何通过 .ui 选中设备风格。

/// flutter run -t 'lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@双向UI自适应/双向UI自适应.dart'
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = JobsDemoSettings();
  await settings.init();
  registerAdaptiveUiStrings();
  runApp(
    _AdaptiveUiPreview(
      settings: settings,
    ),
  );
}

const adaptiveUiDemoTitle = '双向 UI 自适应';
const adaptiveUiDemoDescription =
    '切换控件的源码写法，观察两种写法如何通过 .ui 选中设备风格。'
    '开关、文本和日期共用状态。App 壳、页面和控件分别调用 .ui。';

bool _stringsRegistered = false;

void registerAdaptiveUiStrings() {
  if (_stringsRegistered) {
    return;
  }
  JobsDemoStrings.registerTranslations(_translations);
  _stringsRegistered = true;
}

class _AdaptiveUiPreview extends StatelessWidget {
  const _AdaptiveUiPreview({required this.settings});

  final JobsDemoSettings settings;

  @override
  Widget build(BuildContext context) => JobsDemoScope(
    settings: settings,
    child: ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final scale = JobsDemoScale.of(context);
        final light = jobsDemoTheme(
          Brightness.light,
          scale: scale,
        );
        final dark = jobsDemoTheme(
          Brightness.dark,
          scale: scale,
        );
        final brightness = switch (settings.themeMode) {
          material.ThemeMode.light => Brightness.light,
          material.ThemeMode.dark => Brightness.dark,
          material.ThemeMode.system => MediaQuery.platformBrightnessOf(context),
        };
        final effective = brightness == Brightness.dark ? dark : light;
        final cupertinoTheme = sdk_cupertino.CupertinoThemeData(
          brightness: brightness,
          primaryColor: effective.colorScheme.primary,
          primaryContrastingColor: effective.colorScheme.onPrimary,
          barBackgroundColor: effective.colorScheme.surface,
          scaffoldBackgroundColor: effective.scaffoldBackgroundColor,
        );
        const appSource = String.fromEnvironment(
          'JOBS_ADAPTIVE_APP',
          defaultValue: 'get-material',
        );
        const home = AdaptiveUiDemo();
        String title(BuildContext context) => tr(context, adaptiveUiDemoTitle);
        Widget buildContent(BuildContext context, Widget? child) =>
            jobsModernGetBuilder(
              context,
              JobsDemoPlatformTheme(
                child: child ?? const SizedBox.shrink(),
              ),
              light: light,
              dark: dark,
            );

        return switch (appSource) {
          'get-material' => GetMaterialApp(
            onGenerateTitle: title,
            debugShowCheckedModeBanner: false,
            locale: settings.locale,
            supportedLocales: jobsDemoLocales,
            localizationsDelegates: jobsDemoLocalizationDelegates,
            theme: jobsLegacyTheme(light),
            darkTheme: jobsLegacyTheme(dark),
            themeMode: jobsLegacyThemeMode(settings.themeMode),
            builder: buildContent,
            home: home,
          ).ui,
          'get-cupertino' => GetCupertinoApp(
            onGenerateTitle: title,
            debugShowCheckedModeBanner: false,
            locale: settings.locale,
            supportedLocales: jobsDemoLocales,
            localizationsDelegates: jobsDemoLocalizationDelegates,
            theme: cupertinoTheme,
            builder: buildContent,
            home: home,
          ).ui,
          'material' => sdk_material.MaterialApp(
            onGenerateTitle: title,
            debugShowCheckedModeBanner: false,
            locale: settings.locale,
            supportedLocales: jobsDemoLocales,
            localizationsDelegates: jobsDemoLocalizationDelegates,
            theme: jobsLegacyTheme(light),
            darkTheme: jobsLegacyTheme(dark),
            themeMode: jobsLegacyThemeMode(settings.themeMode),
            builder: buildContent,
            home: home,
          ).ui,
          'cupertino' => sdk_cupertino.CupertinoApp(
            onGenerateTitle: title,
            debugShowCheckedModeBanner: false,
            locale: settings.locale,
            supportedLocales: jobsDemoLocales,
            localizationsDelegates: jobsDemoLocalizationDelegates,
            theme: cupertinoTheme,
            builder: buildContent,
            home: home,
          ).ui,
          _ => throw ArgumentError.value(
            appSource,
            'JOBS_ADAPTIVE_APP',
            'get-material / get-cupertino / material / cupertino',
          ),
        };
      },
    ),
  );
}

class AdaptiveUiDemo extends StatefulWidget {
  const AdaptiveUiDemo({super.key});

  @override
  State<AdaptiveUiDemo> createState() => _AdaptiveUiDemoState();
}

class _AdaptiveUiDemoState extends State<AdaptiveUiDemo> {
  final _textController = TextEditingController();
  bool _cupertinoSource = false;
  bool _notifications = false;
  double _volume = 0.5;
  DateTime? _date;

  @override
  void initState() {
    super.initState();
    registerAdaptiveUiStrings();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 只重建当前预览，保留外面的 App、路由和本页的输入状态。
    final platform = JobsDemoScope.uiPlatformOf(context);
    return withJobsUiPlatform(platform, () => _buildPreview(platform));
  }

  Widget _buildPreview(TargetPlatform platform) {
    final scale = JobsDemoScale.of(context);
    final title = Text(tr(context, adaptiveUiDemoTitle));
    final description = tr(
      context,
      adaptiveUiDemoDescription,
    );
    final hintStyle = AppTextStyles.colored(
      color: material.Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final body = ListView(
      padding: EdgeInsets.all(scale.width(16)),
      children: [
        Text(tr(context, 'adaptiveUi.source')),
        SizedBox(
          height: scale.height(8),
        ),
        material.SegmentedButton<bool>(
          segments: const [
            material.ButtonSegment(
              value: false,
              label: Text('Material'),
            ),
            material.ButtonSegment(
              value: true,
              label: Text('Cupertino'),
            ),
          ],
          selected: {_cupertinoSource},
          onSelectionChanged: (value) {
            FocusManager.instance.primaryFocus?.unfocus();
            setState(() => _cupertinoSource = value.single);
          },
        ).ui,
        SizedBox(
          height: scale.height(20),
        ),
        _sourceRow(
          title: Text(
            tr(
              context,
              'adaptiveUi.notifications',
            ),
          ),
          trailing: _cupertinoSource
              ? cupertino.CupertinoSwitch(
                  value: _notifications,
                  onChanged: _setNotifications,
                ).ui
              : material.Switch(
                  value: _notifications,
                  onChanged: _setNotifications,
                ).ui,
        ),
        _sourceRow(
          title: Text(tr(context, 'adaptiveUi.volume')),
          subtitle: _cupertinoSource
              ? cupertino.CupertinoSlider(
                  value: _volume,
                  onChanged: _setVolume,
                ).ui
              : material.Slider(
                  value: _volume,
                  onChanged: _setVolume,
                ).ui,
        ),
        SizedBox(
          height: scale.height(12),
        ),
        if (_cupertinoSource)
          cupertino.CupertinoTextField(
            controller: _textController,
            placeholder: tr(context, 'adaptiveUi.note'),
            placeholderStyle: hintStyle,
          ).ui
        else
          material.TextField(
            controller: _textController,
            decoration: material.InputDecoration(
              hintText: tr(context, 'adaptiveUi.note'),
              hintStyle: hintStyle,
            ),
          ).ui,
        SizedBox(
          height: scale.height(12),
        ),
        _sourceButton(
          Text(
            _date == null
                ? tr(context, 'adaptiveUi.date')
                : material.MaterialLocalizations.of(context)
                      .formatCompactDate(_date!),
          ),
          // 这些回调在点按时才执行，需要单独传入预览风格。
          () => withJobsUiPlatform(platform, _chooseDate),
        ),
        _sourceButton(
          Text(tr(context, 'adaptiveUi.alert')),
          () => withJobsUiPlatform(platform, _showAlert),
        ),
      ],
    );

    if (_cupertinoSource) {
      return cupertino.CupertinoPageScaffold(
        navigationBar: cupertino.CupertinoNavigationBar(
          middle: title,
          trailing: JobsDemoActions(
            description: description,
          ),
        ),
        child: SafeArea(
          child: body,
        ),
      ).ui;
    }
    return material.Scaffold(
      appBar: JobsDemoAppBar(
        title: title,
        description: description,
      ),
      body: SafeArea(
        child: body,
      ),
    ).ui;
  }

  Widget _sourceRow({
    required Widget title,
    Widget? subtitle,
    Widget? trailing,
  }) {
    return _cupertinoSource
        ? cupertino.CupertinoListTile(
            title: title,
            subtitle: subtitle,
            trailing: trailing,
          ).ui
        : material.ListTile(
            title: title,
            subtitle: subtitle,
            trailing: trailing,
          ).ui;
  }

  Widget _sourceButton(Widget label, VoidCallback onPressed) {
    return _cupertinoSource
        ? cupertino.CupertinoButton(
            onPressed: onPressed,
            child: label,
          ).ui
        : material.TextButton(
            onPressed: onPressed,
            child: label,
          ).ui;
  }

  void _setNotifications(bool value) {
    setState(() => _notifications = value);
  }

  void _setVolume(double value) {
    setState(() => _volume = value);
  }

  Future<void> _chooseDate() async {
    final current = DateTime.now();
    final result = await showJobsDatePicker(
      context: context,
      initialDate: _date ?? current,
      firstDate: DateTime(current.year - 1),
      lastDate: DateTime(
        current.year + 1,
        12,
        31,
      ),
      title: tr(context, 'adaptiveUi.date'),
      cancelText: tr(context, 'adaptiveUi.cancel'),
      confirmText: tr(context, 'adaptiveUi.confirm'),
    );
    if (mounted && result != null) {
      setState(() => _date = result);
    }
  }

  Future<void> _showAlert() {
    return showJobsDialog<void>(
      context: context,
      builder: (context) {
        final title = Text(
          tr(
            context,
            'adaptiveUi.notifications',
          ),
        );
        final label = Text(tr(context, 'adaptiveUi.confirm'));
        void close() => Navigator.of(context).pop();

        return _cupertinoSource
            ? cupertino.CupertinoAlertDialog(
                title: title,
                actions: [
                  cupertino.CupertinoDialogAction(
                    onPressed: close,
                    child: label,
                  ),
                ],
              ).ui
            : material.AlertDialog(
                title: title,
                actions: [
                  material.TextButton(
                    onPressed: close,
                    child: label,
                  ),
                ],
              ).ui;
      },
    );
  }
}

const _translations = <String, List<String>>{
  adaptiveUiDemoTitle: [
    adaptiveUiDemoTitle,
    '雙向 UI 自適應',
    'མ་ལག་གཞིར་བཟུང་བའི་ UI',
    'Platform-adaptive UI',
    'プラットフォーム適応 UI',
    'Interface adaptée à la plateforme',
    'Interfaz adaptada a la plataforma',
    'Plattformangepasste Oberfläche',
    'Интерфейс по платформе',
    '플랫폼 적응형 UI',
  ],
  adaptiveUiDemoDescription: [
    adaptiveUiDemoDescription,
    '切換控制項的原始寫法，觀察 .ui 如何依裝置套用樣式。兩種寫法共用開關、文字和日期狀態。App、頁面與控制項分別呼叫 .ui。',
    'སྒམ་དང་ཡིག་གེ། ཚེས་གྲངས་བཅས་ཀྱི་གནས་སྟངས་གཅིག་ཡིན། .ui གིས་མ་ལག་ལ་བསྟུན་པའི་རྣམ་པ་འདེམས།',
    'Switch the source widgets to see how .ui selects the device style. Both sources share switch, text, and date state. App, page, and controls use .ui separately.',
    '部品の書き方を切り替えると、.ui が端末に合う表示を選びます。スイッチ、テキスト、日付の状態は共通です。アプリ、ページ、部品ごとに .ui を使います。',
    'Changez les widgets source pour voir .ui choisir le style de l’appareil. Les deux sources partagent l’état du bouton, du texte et de la date. L’application, la page et les contrôles utilisent .ui séparément.',
    'Cambia los widgets de origen para ver cómo .ui elige el estilo del dispositivo. El interruptor, el texto y la fecha comparten estado. La aplicación, la página y los controles usan .ui por separado.',
    'Wechseln Sie die Ausgangs-Widgets. Mit .ui wird der Gerätestil gewählt. Schalter, Text und Datum verwenden denselben Zustand. App, Seite und Elemente rufen .ui separat auf.',
    'Переключайте исходные виджеты, чтобы увидеть выбор стиля устройства через .ui. Переключатель, текст и дата используют общее состояние. Приложение, страница и элементы вызывают .ui отдельно.',
    '위젯의 작성 방식을 바꾸면 .ui가 기기 스타일을 선택합니다. 스위치, 텍스트, 날짜 상태를 공유합니다. 앱, 페이지, 컨트롤은 .ui를 각각 사용합니다.',
  ],
  'adaptiveUi.source': [
    '控件源码写法',
    '控制項原始寫法',
    'ཚོད་འཛིན་གྱི་འབྲི་སྟངས།',
    'Source widgets',
    '部品の書き方',
    'Widgets source',
    'Widgets de origen',
    'Ausgangs-Widgets',
    'Исходные виджеты',
    '위젯 작성 방식',
  ],
  'adaptiveUi.notifications': [
    '通知',
    '通知',
    'བརྡ་ཐོ།',
    'Notifications',
    '通知',
    'Notifications',
    'Notificaciones',
    'Benachrichtigungen',
    'Уведомления',
    '알림',
  ],
  'adaptiveUi.volume': [
    '音量',
    '音量',
    'སྒྲ་ཤུགས།',
    'Volume',
    '音量',
    'Volume',
    'Volumen',
    'Lautstärke',
    'Громкость',
    '음량',
  ],
  'adaptiveUi.note': [
    '输入备注',
    '輸入備註',
    'ཟུར་མཆན་འབྲི།',
    'Enter a note',
    'メモを入力',
    'Saisir une note',
    'Escribe una nota',
    'Notiz eingeben',
    'Введите заметку',
    '메모 입력',
  ],
  'adaptiveUi.date': [
    '选择日期',
    '選擇日期',
    'ཚེས་གྲངས་འདེམས།',
    'Select date',
    '日付を選択',
    'Choisir une date',
    'Selecciona una fecha',
    'Datum auswählen',
    'Выберите дату',
    '날짜 선택',
  ],
  'adaptiveUi.alert': [
    '显示弹窗',
    '顯示彈窗',
    'སྒེའུ་ཁུང་སྟོན།',
    'Show dialog',
    'ダイアログを表示',
    'Afficher le dialogue',
    'Mostrar diálogo',
    'Dialog anzeigen',
    'Показать диалог',
    '대화상자 표시',
  ],
  'adaptiveUi.cancel': [
    '取消',
    '取消',
    'ཕྱིར་འཐེན།',
    'Cancel',
    'キャンセル',
    'Annuler',
    'Cancelar',
    'Abbrechen',
    'Отмена',
    '취소',
  ],
  'adaptiveUi.confirm': [
    '确认',
    '確認',
    'ངོས་ལེན།',
    'OK',
    '確認',
    'OK',
    'Aceptar',
    'Bestätigen',
    'ОК',
    '확인',
  ],
};
