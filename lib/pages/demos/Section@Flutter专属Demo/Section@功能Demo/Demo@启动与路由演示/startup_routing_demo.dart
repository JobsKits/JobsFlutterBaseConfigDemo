import 'dart:async';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：从入口推入模拟开屏，等待一秒或点跳过后，开屏路由被首页替换。返回直接回到示例入口，可再次运行。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@启动与路由演示/startup_routing_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: startupRoutingTitle,
    home: StartupRoutingDemo(),
  ),
);

const startupRoutingTitle = '启动与路由演示';
const startupRoutingDescription =
    '从入口推入模拟开屏，等待一秒或点跳过后，开屏路由被首页替换。返回直接回到示例入口，可再次运行。';

class StartupRoutingDemo extends StatelessWidget {
  const StartupRoutingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    registerStartupRoutingStrings();
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(tr(context, startupRoutingTitle)),
        description: startupRoutingDescription,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(scale.width(16)),
          child: FilledButton(
            // push 把新路由放到当前页面上方。异步结果等目标页 pop 后才返回。
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                settings: const RouteSettings(
                  name: '/preview/startup/splash',
                ),
                builder: (_) => const _StartupSplash(),
              ),
            ),
            child: Text(tr(context, '开屏演示')),
          ),
        ),
      ),
    );
  }
}

class _StartupSplash extends StatefulWidget {
  const _StartupSplash();

  @override
  State<_StartupSplash> createState() => _StartupSplashState();
}

class _StartupSplashState extends State<_StartupSplash> {
  late final Timer _navigationTimer;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(
      const Duration(
        seconds: 1,
      ),
      _finish,
    );
  }

  void _finish() {
    if (!mounted || _ready || ModalRoute.of(context)?.isCurrent != true) return;
    _ready = true;
    _navigationTimer.cancel();
    // 路由替换会从返回栈移除当前页。目标页返回时会打开栈中更早的页面。
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(
          name: '/preview/startup/home',
        ),
        builder: (_) => const _StartupDestination(),
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      key: const ValueKey('startup-demo-splash'),
      appBar: AppBar(
        title: Text(tr(context, '开屏演示')),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: scale.width(32),
              child: const CircularProgressIndicator(),
            ),
            SizedBox(
              height: scale.height(20),
            ),
            TextButton(
              onPressed: _finish,
              child: Text(tr(context, '跳过')),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartupDestination extends StatelessWidget {
  const _StartupDestination();

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      key: const ValueKey('startup-demo-destination'),
      appBar: JobsDemoAppBar(
        title: Text(tr(context, startupRoutingTitle)),
        description: startupRoutingDescription,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(scale.width(16)),
          child: Text(
            tr(context, '开屏已替换为示例首页'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: scale.font(18),
            ),
          ),
        ),
      ),
    );
  }
}

void registerStartupRoutingStrings() =>
    JobsDemoStrings.registerTranslations(_startupTranslations);

const _startupTranslations = <String, List<String>>{
  startupRoutingTitle: [
    '启动与路由演示',
    '啟動與路由示範',
    'འགོ་འཛུགས་དང་ལམ་སྟོན།',
    'Startup and routing',
    '起動と画面遷移',
    'Démarrage et navigation',
    'Inicio y navegación',
    'Start und Navigation',
    'Запуск и навигация',
    '시작 및 화면 전환',
  ],
  startupRoutingDescription: [
    startupRoutingDescription,
    '從入口推入模擬開屏，等候一秒或點選略過後，開屏路由由首頁取代。返回入口後可以再執行一次。',
    'འགོ་འཛུགས་ཤོག་ངོས་ཕྱེ་ནས་སྐར་ཆ་གཅིག་རྗེས་གཙོ་ངོས་སུ་བརྗེ། ཕྱིར་ལོག་ནས་བསྐྱར་དུ་ཚོད་ལྟ་བྱེད་ཐུབ།',
    'Open the sample splash. After one second, or when you tap Skip, it is replaced by the sample home. Go back to run it again.',
    '開いた起動画面は1秒後、またはスキップを押すとホームに置き換わります。戻ると再実行できます。',
    'Ouvrez l’écran de démarrage. Il est remplacé par l’accueil après une seconde ou en appuyant sur Ignorer. Revenez pour recommencer.',
    'Abre la pantalla inicial. Tras un segundo o al tocar Omitir, la sustituye el inicio de ejemplo. Vuelve para repetir.',
    'Öffne den Startbildschirm. Nach einer Sekunde oder beim Überspringen ersetzt ihn die Beispiel-Startseite. Gehe zurück, um es erneut zu testen.',
    'Откройте заставку. Через секунду или при нажатии «Пропустить» её заменит пример главной страницы. Вернитесь, чтобы повторить.',
    '시작 화면을 열면 1초 후 또는 건너뛰기를 누를 때 예제 홈이 화면을 대체합니다. 돌아가 다시 실행할 수 있습니다.',
  ],
  '开屏已替换为示例首页': [
    '开屏已替换为示例首页',
    '開屏已替換為示範首頁',
    'འགོ་འཛུགས་ཤོག་ངོས་གཙོ་ངོས་སུ་བརྗེས་ཟིན།',
    'Splash replaced by the sample home',
    '起動画面をサンプルのホームに切り替えました',
    'L’accueil remplace l’écran de démarrage',
    'El inicio de ejemplo ha sustituido la pantalla inicial',
    'Die Beispiel-Startseite hat den Startbildschirm ersetzt',
    'Заставка заменена примером главной страницы',
    '시작 화면이 예제 홈으로 전환되었습니다',
  ],
};
