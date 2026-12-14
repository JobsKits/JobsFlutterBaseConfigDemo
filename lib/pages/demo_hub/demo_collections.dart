import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'legacy_catalog.dart';
import 'legacy_support.dart';

// 作用：把相关独立示例组合成首页可浏览的主题列表。

const demoCollectionDescription = '点选列表中的一项进入示例。';

class DemoCollection {
  const DemoCollection(
    this.title,
    this.memberIds, {
    required this.sourcePath,
  });

  final String title;
  final List<String> memberIds;
  final String sourcePath;

  List<LegacyDemoEntry> get members => [
    for (final id in memberIds) _legacyEntries[id]!,
  ];

  Widget buildPage(BuildContext context) {
    final entries = members;
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(tr(context, title)),
        description: demoCollectionDescription,
      ),
      body: SafeArea(
        child: ListView.builder(
          key: const ValueKey('demo-collection-list'),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              key: ValueKey('collection-${entry.id}'),
              minTileHeight: scale.height(56),
              leading: Text('${index + 1}'),
              title: Text(tr(context, entry.title)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  settings: RouteSettings(
                    name: '/demo/${entry.id}',
                  ),
                  builder: entry.buildPage,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void runStandalone() {
    registerDemoCollectionStrings();
    runApp(
      LegacyGetDemoApp(
        title: title,
        description: demoCollectionDescription,
        builder: buildPage,
      ),
    );
  }
}

final _legacyEntries = {
  for (final entry in legacyDemos) entry.id: entry,
};

const demoCollections = <String, DemoCollection>{
  'getx': DemoCollection(
    'GetX',
    [
      'legacy-complete-129',
      'legacy-complete-153',
      'legacy-complete-125',
      'legacy-complete-109',
      'legacy-complete-128',
      'legacy-complete-127',
      'legacy-complete-126',
      'legacy-complete-40',
      'legacy-complete-24',
      'legacy-complete-144',
      'legacy-complete-45',
      'legacy-complete-47',
      'legacy-complete-157',
      'legacy-complete-118',
      'legacy-complete-48',
      'legacy-complete-46',
      'legacy-complete-154',
      'legacy-get-workers',
      'legacy-get-observer',
      'legacy-get-binding',
      'legacy-get-lifecycle',
      'legacy-complete-20',
    ],
    sourcePath: 'lib/pages/demos/Section@状态管理/Demo@GetX/collection_demo.dart',
  ),
  'provider': DemoCollection(
    'Provider',
    [
      'legacy-complete-5',
      'legacy-provider',
    ],
    sourcePath: 'lib/pages/demos/Section@状态管理/Demo@Provider/collection_demo.dart',
  ),
  'riverpod': DemoCollection(
    'Riverpod',
    ['legacy-complete-56'],
    sourcePath: 'lib/pages/demos/Section@状态管理/Demo@Riverpod/collection_demo.dart',
  ),
  'bloc': DemoCollection(
    'BLoC',
    ['legacy-bloc'],
    sourcePath: 'lib/pages/demos/Section@状态管理/Demo@BLoC/collection_demo.dart',
  ),
  'internationalization': DemoCollection(
    '国际化',
    [
      'legacy-complete-35',
      'legacy-complete-44',
      'legacy-complete-115',
    ],
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@国际化/collection_demo.dart',
  ),
  'tab-pagination': DemoCollection(
    '标签分页',
    [
      'legacy-complete-101',
      'legacy-complete-91',
      'legacy-complete-106',
      'legacy-complete-108',
    ],
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/collection_demo.dart',
  ),
  'widget-calls': DemoCollection(
    '组件互调',
    [
      'legacy-complete-14',
      'legacy-complete-15',
    ],
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@组件互调/collection_demo.dart',
  ),
  'app-containers': DemoCollection(
    '容器演示',
    [
      'legacy-complete-19',
      'legacy-complete-18',
      'legacy-complete-24',
    ],
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@容器演示/collection_demo.dart',
  ),
};

// GetX 容器可在两个列表打开，容器演示是它在首页的归属。
final demoCollectionParentByChild = {
  for (final entry in demoCollections.entries)
    for (final child in entry.value.memberIds) child: entry.key,
};

String demoDirectoryId(String id) => demoCollectionParentByChild[id] ?? id;

void registerDemoCollectionStrings() =>
    JobsDemoStrings.registerTranslations(_collectionTranslations);

const _collectionTranslations = <String, List<String>>{
  '国际化': [
    '国际化',
    '國際化',
    'སྐད་ཡིག་མང་པོ།',
    'Internationalization',
    '国際化',
    'Internationalisation',
    'Internacionalización',
    'Internationalisierung',
    'Интернационализация',
    '국제화',
  ],
  '标签分页': [
    '标签分页',
    '標籤分頁',
    'མཆོང་སྒོའི་ཤོག་ངོས།',
    'Tabbed pages',
    'タブページ',
    'Pages à onglets',
    'Páginas con pestañas',
    'Seiten mit Tabs',
    'Страницы с вкладками',
    '탭 페이지',
  ],
  '组件互调': [
    '组件互调',
    '元件互相呼叫',
    'ཆ་ཤས་ཕན་ཚུན་འབོད་པ།',
    'Calls between widgets',
    'ウィジェット間の呼び出し',
    'Appels entre composants',
    'Llamadas entre componentes',
    'Aufrufe zwischen Widgets',
    'Вызовы между виджетами',
    '위젯 간 호출',
  ],
  '容器演示': [
    '容器演示',
    '應用程式容器',
    'ཉེར་སྤྱོད་སྣོད།',
    'App containers',
    'アプリのコンテナ',
    'Conteneurs d’application',
    'Contenedores de aplicación',
    'App-Container',
    'Контейнеры приложений',
    '앱 컨테이너',
  ],
  demoCollectionDescription: [
    demoCollectionDescription,
    '點選列表中的一項進入範例。',
    'དཔེ་སྟོན་འགོ་འཛུགས་པར་ཐོ་གཞུང་ནས་གཅིག་འདེམས།',
    'Select a row to open its demo.',
    '項目を選択するとデモが開きます。',
    'Sélectionnez une ligne pour ouvrir sa démo.',
    'Selecciona una fila para abrir su demostración.',
    'Wähle eine Zeile aus, um ihre Demo zu öffnen.',
    'Выберите строку, чтобы открыть пример.',
    '행을 선택하면 예제가 열립니다.',
  ],
};
