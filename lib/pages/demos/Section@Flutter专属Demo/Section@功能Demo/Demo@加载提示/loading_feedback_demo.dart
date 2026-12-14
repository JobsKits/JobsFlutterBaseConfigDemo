import 'dart:async';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：使用 EasyLoading 展示转圈、百分比进度、成功和失败提示。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@加载提示/loading_feedback_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: loadingFeedbackTitle,
    home: LoadingFeedbackDemo(),
  ),
);

const loadingFeedbackTitle = '加载提示';
const loadingFeedbackDescription =
    '使用 EasyLoading 展示转圈、百分比进度、成功和失败提示。点击空白处可关闭转圈提示；关闭这个选项后，可以用关闭按钮结束提示。';

class LoadingFeedbackDemo extends StatefulWidget {
  const LoadingFeedbackDemo({super.key});

  @override
  State<LoadingFeedbackDemo> createState() => _LoadingFeedbackDemoState();
}

enum _Feedback { loading, progress, success, failure }

class _LoadingFeedbackDemoState extends State<LoadingFeedbackDemo> {
  final _tapToDismiss = ValueNotifier(true);
  late final bool _usesHostOverlay;
  late final VoidCallback _restoreOverlay;
  VoidCallback? _restoreAppearance;
  OverlayEntry? _overlay;
  Widget? _feedbackWidget;
  _Feedback? _active;
  int _revision = 0;
  ({
    ColorScheme colors,
    double scale,
    Locale locale,
  })?
  _appearance;

  bool get _ownsOverlay =>
      _overlay != null &&
      identical(
        EasyLoading.instance.overlayEntry,
        _overlay,
      );

  bool get _ownsFeedback =>
      _ownsOverlay &&
      _feedbackWidget != null &&
      identical(
        EasyLoading.instance.w,
        _feedbackWidget,
      );

  @override
  void initState() {
    super.initState();
    registerLoadingFeedbackStrings();
    // 主工程只有一个加载层。独立运行时由本页安装局部加载层。
    _usesHostOverlay =
        context.findAncestorWidgetOfExactType<FlutterEasyLoading>() != null;
    final previousOverlay = EasyLoading.instance.overlayEntry;
    _restoreOverlay = () => EasyLoading.instance.overlayEntry = previousOverlay;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _overlay = EasyLoading.instance.overlayEntry;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appearance = (
      colors: Theme.of(context).colorScheme,
      scale: JobsDemoScale.of(context).factor,
      locale: Localizations.localeOf(context),
    );
    if (appearance != _appearance && _ownsFeedback) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final feedback = _active;
        if (mounted && _ownsFeedback && feedback != null) {
          unawaited(_present(feedback));
        }
      });
    }
    _appearance = appearance;
  }

  @override
  void dispose() {
    _revision++;
    if (_usesHostOverlay && _ownsFeedback) {
      // 共享的 Overlay 仍由宿主管理。帧末再关闭提示，避免在卸载阶段启动动画。
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_ownsFeedback) {
          unawaited(
            EasyLoading.dismiss(
              animation: false,
            ),
          );
        }
      });
    }
    if (!_usesHostOverlay && _ownsOverlay) {
      // 局部加载层结束后恢复进入页面前的样式和 Overlay。
      if (_ownsFeedback) {
        unawaited(
          EasyLoading.dismiss(
            animation: false,
          ),
        );
      }
      _restoreAppearance?.call();
      _restoreOverlay();
    }
    _tapToDismiss.dispose();
    super.dispose();
  }

  Future<void> _present(_Feedback feedback) async {
    if (!_ownsOverlay) return;
    final revision = ++_revision;
    if (EasyLoading.isShow) {
      await EasyLoading.dismiss(
        animation: false,
      );
    }
    if (!mounted || !_ownsOverlay || revision != _revision) return;
    _active = feedback;
    if (!_usesHostOverlay) _applyAppearance();
    final dismissOnTap = _tapToDismiss.value;
    // 使用库实际的提示 API，所有示例状态由本地按钮控制。
    final presentation = switch (feedback) {
      _Feedback.loading => EasyLoading.show(
        status: tr(context, '处理中…'),
        dismissOnTap: dismissOnTap,
      ),
      _Feedback.progress => EasyLoading.showProgress(
        .65,
        status: '65%',
      ),
      _Feedback.success => EasyLoading.showSuccess(
        tr(context, '操作完成'),
        dismissOnTap: dismissOnTap,
      ),
      _Feedback.failure => EasyLoading.showError(
        tr(context, '操作失败'),
        dismissOnTap: dismissOnTap,
      ),
    };
    _feedbackWidget = EasyLoading.instance.w;
    unawaited(presentation);
  }

  void _applyAppearance() {
    final loading = EasyLoading.instance;
    _restoreAppearance ??= _saveAppearance(loading);
    final colors = Theme.of(context).colorScheme;
    final scale = JobsDemoScale.of(context);
    loading
      ..indicatorType = EasyLoadingIndicatorType.fadingCircle
      ..loadingStyle = EasyLoadingStyle.custom
      ..backgroundColor = colors.surfaceContainerHighest
      ..indicatorColor = colors.primary
      ..progressColor = colors.primary
      ..textColor = colors.onSurface
      ..textStyle = AppTextStyles.text(
        color: colors.onSurface,
        fontSize: scale.font(15),
      )
      ..indicatorSize = scale.radius(40)
      ..radius = scale.radius(12)
      ..progressWidth = scale.width(3)
      ..contentPadding = EdgeInsets.symmetric(
        horizontal: scale.width(20),
        vertical: scale.height(15),
      )
      ..textPadding = EdgeInsets.only(
        bottom: scale.height(10),
      )
      ..maskType = EasyLoadingMaskType.none
      ..userInteractions = true
      ..dismissOnTap = _tapToDismiss.value;
  }

  void _dismiss() {
    _active = null;
    _revision++;
    if (_ownsFeedback) unawaited(EasyLoading.dismiss());
  }

  Widget _withOverlay(Widget child) => _usesHostOverlay
      ? child
      : FlutterEasyLoading(
          child: child,
        );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      title: Text(tr(context, loadingFeedbackTitle)),
      description: loadingFeedbackDescription,
    ),
    body: SafeArea(
      top: false,
      child: _withOverlay(
        PopScope<Object?>(
          onPopInvokedWithResult: (didPop, _) {
            if (didPop && _usesHostOverlay && _ownsFeedback) {
              // 返回时清掉本页提示，首页继续使用同一加载层。
              _revision++;
              _active = null;
              unawaited(
                EasyLoading.dismiss(
                  animation: false,
                ),
              );
            }
          },
          // valueListenable 发生变化时，builder 收到新值并重建这里的内容。
          child: ValueListenableBuilder<bool>(
            valueListenable: _tapToDismiss,
            builder:
                (
                  context,
                  tapToDismiss,
                  _,
                ) {
                  final scale = JobsDemoScale.of(context);
                  return ListView(
                    padding: EdgeInsets.all(scale.width(20)),
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          tr(context, '点击空白处关闭'),
                          style: AppTextStyles.sized(
                            fontSize: scale.font(16),
                          ),
                        ),
                        value: tapToDismiss,
                        onChanged: (value) => _tapToDismiss.value = value,
                      ),
                      SizedBox(
                        height: scale.height(12),
                      ),
                      Wrap(
                        spacing: scale.width(12),
                        runSpacing: scale.height(8),
                        children: [
                          FilledButton(
                            key: const ValueKey('show-loading'),
                            onPressed: () => _present(_Feedback.loading),
                            child: Text(tr(context, '显示加载')),
                          ),
                          OutlinedButton(
                            onPressed: () => _present(_Feedback.progress),
                            child: Text(tr(context, '显示进度')),
                          ),
                          OutlinedButton(
                            onPressed: () => _present(_Feedback.success),
                            child: Text(tr(context, '成功')),
                          ),
                          OutlinedButton(
                            onPressed: () => _present(_Feedback.failure),
                            child: Text(tr(context, '失败')),
                          ),
                          TextButton(
                            key: const ValueKey('dismiss-loading'),
                            onPressed: _dismiss,
                            child: Text(tr(context, '关闭提示')),
                          ),
                        ],
                      ),
                    ],
                  );
                },
          ),
        ),
      ),
    ),
  );
}

VoidCallback _saveAppearance(EasyLoading value) {
  final original = (
    indicatorType: value.indicatorType,
    loadingStyle: value.loadingStyle,
    backgroundColor: value.backgroundColor,
    indicatorColor: value.indicatorColor,
    progressColor: value.progressColor,
    textColor: value.textColor,
    textStyle: value.textStyle,
    indicatorSize: value.indicatorSize,
    radius: value.radius,
    progressWidth: value.progressWidth,
    contentPadding: value.contentPadding,
    textPadding: value.textPadding,
    maskType: value.maskType,
    userInteractions: value.userInteractions,
    dismissOnTap: value.dismissOnTap,
  );
  return () {
    value
      ..indicatorType = original.indicatorType
      ..loadingStyle = original.loadingStyle
      ..backgroundColor = original.backgroundColor
      ..indicatorColor = original.indicatorColor
      ..progressColor = original.progressColor
      ..textColor = original.textColor
      ..textStyle = original.textStyle
      ..indicatorSize = original.indicatorSize
      ..radius = original.radius
      ..progressWidth = original.progressWidth
      ..contentPadding = original.contentPadding
      ..textPadding = original.textPadding
      ..maskType = original.maskType
      ..userInteractions = original.userInteractions
      ..dismissOnTap = original.dismissOnTap;
  };
}

void registerLoadingFeedbackStrings() =>
    JobsDemoStrings.registerTranslations(_strings);

const _strings = <String, List<String>>{
  loadingFeedbackTitle: [
    loadingFeedbackTitle,
    '載入提示',
    'འཇུག་བཞིན་པའི་བརྡ་སྟོན།',
    'Loading feedback',
    '読み込み表示',
    'Indicateurs de chargement',
    'Indicadores de carga',
    'Ladeanzeigen',
    'Индикаторы загрузки',
    '로딩 알림',
  ],
  loadingFeedbackDescription: [
    loadingFeedbackDescription,
    '使用 EasyLoading 顯示轉圈、百分比進度、成功和失敗提示。點擊空白處可關閉轉圈提示。停用此選項後，可使用關閉按鈕。',
    'EasyLoading སྤྱད་ནས་འཇུག་བཞིན་པ་དང་། འཕེལ་རིམ། ལེགས་འགྲུབ། ཕམ་ཉེས་བཅས་སྟོན། སྟོང་ཆར་གནོན་པའམ་སྒོ་རྒྱག་མཐེབ་སྤྱད་ནས་སྒོ་རྒྱོབ།',
    'Try the EasyLoading spinner, progress, success, and error messages. Tap outside to close the spinner. When tap-to-dismiss is off, use the close button.',
    'EasyLoading のスピナー、進捗、成功、エラー表示を試します。スピナーは外側をタップすると閉じます。この設定をオフにした場合は閉じるボタンを使います。',
    'Essayez les indicateurs EasyLoading de chargement, de progression, de réussite et d’erreur. Touchez à l’extérieur pour fermer le chargement, ou utilisez le bouton de fermeture si cette option est désactivée.',
    'Prueba la carga, el progreso, el éxito y el error con EasyLoading. Toca fuera para cerrar el indicador de carga. Si la opción está desactivada, usa el botón de cierre.',
    'Teste Ladeanzeige, Fortschritt, Erfolg und Fehler mit EasyLoading. Tippe außerhalb der Ladeanzeige, um sie zu schließen. Bei ausgeschalteter Option hilft die Schließen-Schaltfläche.',
    'Проверьте загрузку, ход выполнения, успех и ошибку в EasyLoading. Нажатие вне индикатора закрывает загрузку. Когда эта функция отключена, используйте кнопку закрытия.',
    'EasyLoading의 로딩, 진행률, 성공 및 오류 알림을 확인하세요. 알림 바깥을 누르면 로딩이 닫힙니다. 이 옵션을 끄면 닫기 버튼을 사용하세요.',
  ],
  '显示加载': [
    '显示加载',
    '顯示載入',
    'འཇུག་བཞིན་པ་སྟོན།',
    'Show loading',
    '読み込みを表示',
    'Afficher le chargement',
    'Mostrar carga',
    'Laden anzeigen',
    'Показать загрузку',
    '로딩 표시',
  ],
  '显示进度': [
    '显示进度',
    '顯示進度',
    'འཕེལ་རིམ་སྟོན།',
    'Show progress',
    '進捗を表示',
    'Afficher la progression',
    'Mostrar progreso',
    'Fortschritt anzeigen',
    'Показать ход выполнения',
    '진행률 표시',
  ],
  '关闭提示': [
    '关闭提示',
    '關閉提示',
    'བརྡ་སྟོན་སྒོ་རྒྱོབ།',
    'Close message',
    '表示を閉じる',
    'Fermer le message',
    'Cerrar mensaje',
    'Meldung schließen',
    'Закрыть сообщение',
    '알림 닫기',
  ],
  '点击空白处关闭': [
    '点击空白处关闭',
    '點擊空白處關閉',
    'སྟོང་ཆར་གནོན་ནས་སྒོ་རྒྱོབ།',
    'Tap outside to close',
    '外側をタップして閉じる',
    'Toucher à l’extérieur pour fermer',
    'Tocar fuera para cerrar',
    'Zum Schließen außerhalb tippen',
    'Нажать снаружи для закрытия',
    '바깥을 눌러 닫기',
  ],
  '处理中…': [
    '处理中…',
    '處理中…',
    'ལས་སྒྲུབ་བཞིན་པ།',
    'Working…',
    '処理中…',
    'Traitement…',
    'Procesando…',
    'Wird verarbeitet…',
    'Обработка…',
    '처리 중…',
  ],
  '操作完成': [
    '操作完成',
    '操作完成',
    'ལས་ཀ་ཚར་སོང་།',
    'Operation complete',
    '処理が完了しました',
    'Opération terminée',
    'Operación completada',
    'Vorgang abgeschlossen',
    'Операция завершена',
    '작업 완료',
  ],
  '操作失败': [
    '操作失败',
    '操作失敗',
    'ལས་ཀ་ཕམ་སོང་།',
    'Operation failed',
    '処理に失敗しました',
    'Échec de l’opération',
    'Error en la operación',
    'Vorgang fehlgeschlagen',
    'Ошибка операции',
    '작업 실패',
  ],
};
