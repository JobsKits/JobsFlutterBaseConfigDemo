import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

// 作用：点击列表中的项目，iOS 会使用 URL Scheme 打开已安装的目标 App。
// 独立运行：flutter run -t "lib/pages/demos/Section@系统能力与硬件通信/Demo@应用间跳转/应用间跳转.dart"

void main() => runApp(
  const JobsDemoApp(
    title: interAppLaunchTitle,
    home: InterAppLaunchDemo(),
  ),
);

const interAppLaunchTitle = '应用间跳转';
const interAppLaunchDescription =
    '点击列表中的项目，iOS 会使用 URL Scheme 打开已安装的目标 App。OC 新旧工程共用同一个入口。';

class InterAppLaunchDemo extends StatefulWidget {
  const InterAppLaunchDemo({super.key});

  @override
  State<InterAppLaunchDemo> createState() => _InterAppLaunchDemoState();
}

class _InterAppLaunchDemoState extends State<InterAppLaunchDemo> {
  static const _destinations = {
    'Swift': 'jobsswiftdemo',
    'SwiftUI': 'jobsswiftuidemo',
    'OC': 'jobsocdemo',
  };
  bool _opening = false;

  String _appLabel(String name) =>
      tr(context, '{app} 项目').replaceFirst('{app}', name);

  Future<void> _openApp(String name, String scheme) async {
    if (_opening) return;
    setState(() => _opening = true);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri(
          scheme: scheme,
          host: 'launch',
        ),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      // iOS 或插件报告无法启动时，使用与无可用处理程序相同的提示。
    } finally {
      if (mounted) setState(() => _opening = false);
    }
    if (opened || !mounted || ModalRoute.of(context)?.isCurrent != true) return;

    final message =
        tr(
          context,
          '无法打开{app}。请确认已安装对应的 Demo。',
        ).replaceFirst(
          '{app}',
          _appLabel(name),
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    registerInterAppLaunchStrings();
    final supported = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(tr(context, interAppLaunchTitle)),
        description: interAppLaunchDescription,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.all(scale.radius(16)),
          children: [
            Card(
              child: Column(
                children: [
                  for (final MapEntry(
                        key: name,
                        value: scheme,
                      )
                      in _destinations.entries)
                    ListTile(
                      title: Text(_appLabel(name)),
                      trailing: Icon(
                        Icons.open_in_new,
                        size: scale.radius(20),
                      ),
                      onTap: supported && !_opening
                          ? () => _openApp(name, scheme)
                          : null,
                    ),
                ],
              ),
            ),
            if (!supported)
              Padding(
                padding: EdgeInsets.only(
                  top: scale.height(12),
                ),
                child: Text(tr(context, '当前平台不支持此设备功能')),
              ),
          ],
        ),
      ),
    );
  }
}

void registerInterAppLaunchStrings() {
  JobsDemoStrings.registerTranslations(_translations);
}

const _translations = <String, List<String>>{
  interAppLaunchTitle: [
    interAppLaunchTitle,
    '應用程式間跳轉',
    'ཉེར་སྤྱོད་བརྗེ་བ།',
    'Open another app',
    'アプリ間移動',
    'Ouvrir une autre app',
    'Abrir otra aplicación',
    'Andere App öffnen',
    'Открыть другое приложение',
    '다른 앱 열기',
  ],
  interAppLaunchDescription: [
    interAppLaunchDescription,
    '點選清單中的專案，iOS 會使用 URL Scheme 開啟已安裝的目標 App。OC 新舊專案共用同一個入口。',
    'ཐོ་གཞུང་ནས་གདམ་ན་ iOS ཡིས་ URL Scheme བརྒྱུད་ནས་བསྒར་ཟིན་པའི་ཉེར་སྤྱོད་ཁ་ཕྱེ། OC གསར་རྙིང་གཉིས་ཀྱི་འཇུག་ས་གཅིག་ཡིན།',
    'Select a project to open its installed app using an iOS URL scheme. Both OC versions use the same scheme.',
    'プロジェクトを選ぶと、iOS の URL スキームでインストール済みのアプリを開きます。OC の新旧バージョンは同じスキームを使います。',
    'Sélectionnez un projet pour ouvrir son app installée via un schéma d’URL iOS. Les deux versions d’OC partagent le même schéma.',
    'Selecciona un proyecto para abrir su aplicación instalada mediante un esquema de URL de iOS. Las dos versiones de OC comparten el mismo esquema.',
    'Wähle ein Projekt, um die installierte App per iOS-URL-Schema zu öffnen. Beide OC-Versionen verwenden dasselbe Schema.',
    'Выберите проект, чтобы открыть установленное приложение через схему URL iOS. Обе версии OC используют одну схему.',
    '프로젝트를 선택하면 iOS URL 스킴을 통해 설치된 앱이 열립니다. 두 OC 버전은 같은 스킴을 사용합니다.',
  ],
  '{app} 项目': [
    '{app} 项目',
    '{app} 專案',
    '{app} ལས་གཞི།',
    '{app} project',
    '{app} プロジェクト',
    'Projet {app}',
    'Proyecto {app}',
    '{app}-Projekt',
    'Проект {app}',
    '{app} 프로젝트',
  ],
  '无法打开{app}。请确认已安装对应的 Demo。': [
    '无法打开{app}。请确认已安装对应的 Demo。',
    '無法開啟{app}。請確認已安裝對應的 Demo。',
    '{app} ཁ་ཕྱེ་མ་ཐུབ། Demo དེ་བསྒར་ཡོད་མེད་ཞིབ་བཤེར་བྱེད།',
    'Could not open {app}. Make sure its demo app is installed.',
    '{app}を開けません。対応するデモアプリのインストールを確認してください。',
    'Impossible d’ouvrir {app}. Vérifiez que l’app de démonstration est installée.',
    'No se pudo abrir {app}. Comprueba que la aplicación de demostración esté instalada.',
    '{app} konnte nicht geöffnet werden. Prüfe, ob die Demo-App installiert ist.',
    'Не удалось открыть {app}. Убедитесь, что демонстрационное приложение установлено.',
    '{app}을 열 수 없습니다. 해당 데모 앱이 설치되어 있는지 확인하세요.',
  ],
};
