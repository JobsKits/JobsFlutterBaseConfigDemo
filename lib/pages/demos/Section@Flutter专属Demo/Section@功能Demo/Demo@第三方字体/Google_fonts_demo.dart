import 'package:jobs_flutter_base_config/commons/demo.dart';

// 作用：用同一段文字比较系统字体与随应用打包的字体。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@第三方字体/Google_fonts_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: localFontsDemoTitle,
    home: LocalFontsDemo(),
  ),
);

const localFontsDemoTitle = '本地字体';
const localFontsDemoDescription = '用同一段文字比较系统字体与随应用打包的字体。';

class LocalFontsDemo extends StatefulWidget {
  const LocalFontsDemo({super.key});

  @override
  State<LocalFontsDemo> createState() => _LocalFontsDemoState();
}

class _LocalFontsDemoState extends State<LocalFontsDemo> {
  static const _fonts = {
    'System': AppTextStyles.inherited,
    'Akrobat': AppFonts.akrobatBold,
    'Proxima Nova': AppFonts.proximaNovaBold,
  };
  static const _sample = 'The quick brown fox jumps over 1234567890.';

  String _selected = _fonts.keys.first;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      title: Text(tr(context, localFontsDemoTitle)),
      description: localFontsDemoDescription,
    ),
    body: SafeArea(
      child: ListView(
        padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
        children: [
          Wrap(
            spacing: JobsDemoScale.of(context).radius(8),
            runSpacing: JobsDemoScale.of(context).radius(8),
            children: [
              for (final name in _fonts.keys)
                ChoiceChip(
                  label: Text(name),
                  selected: name == _selected,
                  onSelected: (_) => setState(() => _selected = name),
                ),
            ],
          ),
          SizedBox(
            height: JobsDemoScale.of(context).height(24),
          ),
          Text(
            _sample,
            key: const ValueKey('local-font-preview'),
            style: Theme.of(context).textTheme.headlineMedium
                ?.merge(_fonts[_selected]),
          ),
        ],
      ),
    ),
  );
}
