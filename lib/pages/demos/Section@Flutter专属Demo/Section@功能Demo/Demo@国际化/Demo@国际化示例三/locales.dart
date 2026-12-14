import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';

// 作用：为语言切换菜单生成 Flutter Locale 选项。

List<PopupMenuEntry<Locale>> getLocaleMenuItems() {
  return const <PopupMenuEntry<Locale>>[
    PopupMenuItem<Locale>(
      value: Locale('zh', ''),
      child: LegacyText('中文'),
    ),
    PopupMenuItem<Locale>(
      value: Locale('en', ''),
      child: LegacyText('English'),
    ),
    PopupMenuItem<Locale>(
      value: Locale('ja', ''),
      child: LegacyText('日本語'),
    ),
  ];
}
