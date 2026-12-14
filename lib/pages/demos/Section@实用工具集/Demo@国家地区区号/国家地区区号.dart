import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';
import 'country_data.dart';

// 作用：搜索并选择国家或地区，查看选中的电话区号及搜索清空后的列表。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用工具集/Demo@国家地区区号/国家地区区号.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: CountryCallingCodesDemo(),
    title: '国家地区区号',
  ),
);

const demoDescription = '搜索并选择国家或地区，查看选中的电话区号及搜索清空后的列表。';

class CountryCallingCodesDemo extends StatefulWidget {
  const CountryCallingCodesDemo({super.key});
  @override
  State<CountryCallingCodesDemo> createState() => _CountryCodesState();
}

class _CountryCodesState extends State<CountryCallingCodesDemo> {
  final query = TextEditingController();
  String? selected;
  @override
  void initState() {
    super.initState();
    UiDemoStore.read('country-selection', null).then((v) {
      if (mounted && v is String) setState(() => selected = v);
    });
  }

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode == 'zh' && locale.scriptCode == 'Hant'
        ? 'zh-Hant'
        : locale.languageCode;
    final index = const [
      'zh',
      'zh-Hant',
      'bo',
      'en',
      'ja',
      'fr',
      'es',
      'de',
      'ru',
      'ko',
    ].indexOf(code);
    final keyword = query.text.toLowerCase();
    final items = countryCallingCodes
        .where(
          (e) => '${e[0]} +${e[1]} ${(e[2] as List).join(' ')}'
              .toLowerCase()
              .contains(keyword),
        )
        .toList();
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: Text(uiTr(context, '国家地区区号')),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(demoScale.radius(16)),
            // 输入框的 controller 负责读写文本，onChanged 接收用户输入变化，decoration 控制外观。
            child: TextField(
              controller: query,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: uiTr(context, '搜索功能'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: uiTr(context, '清空搜索'),
                  onPressed: () {
                    query.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          ),
          if (selected != null) Text('${uiTr(context, '已选择')}: $selected'),
          Expanded(
            child: items.isEmpty
                ? uiEmpty(
                    context,
                    () {
                      query.clear();
                      setState(() {});
                    },
                  )
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final e = items[i];
                      final names = e[2] as List;
                      return ListTile(
                        selected: selected == '${e[0]} +${e[1]}',
                        selectedTileColor: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                        title: Text.rich(
                          jobsSearchHighlight(
                            context,
                            '${names[index < 0 ? 3 : index]}',
                            keyword,
                          ),
                        ),
                        subtitle: Text.rich(
                          jobsSearchHighlight(
                            context,
                            '${e[0]}',
                            keyword,
                          ),
                        ),
                        trailing: Text.rich(
                          jobsSearchHighlight(
                            context,
                            '+${e[1]}',
                            keyword,
                          ),
                        ),
                        onTap: () {
                          setState(() => selected = '${e[0]} +${e[1]}');
                          UiDemoStore.write('country-selection', selected).then(
                            (result) {
                              if (mounted && result is String)
                                setState(() => selected = result);
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
