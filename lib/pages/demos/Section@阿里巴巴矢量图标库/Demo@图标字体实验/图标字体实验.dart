import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_platform_lab/jobs_platform_lab.dart';
import 'package:url_launcher/url_launcher.dart';
import '分享平台.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：浏览图标与字体样例，比较图片缓存效果，并查看本地资源和系统分享的接入方式。
// 独立运行：flutter run -t "lib/pages/demos/Section@阿里巴巴矢量图标库/Demo@图标字体实验/图标字体实验.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: IconFontLaboratoryDemo(),
  ),
);

const demoDescription = '浏览图标与字体样例，比较图片缓存效果，并查看本地资源和系统分享的接入方式。';

class IconFontLaboratoryDemo extends StatefulWidget {
  const IconFontLaboratoryDemo({super.key});
  @override
  State<IconFontLaboratoryDemo> createState() => _IconFontState();
}

class _IconFontState extends State<IconFontLaboratoryDemo> {
  final query = TextEditingController();
  final sample = TextEditingController(
    text: '阿里妈妈·智造字\nAI 0123456789',
  );
  double size = 34;

  double get scaledSize => JobsDemoScale.of(context).font(size);
  int tab = 0, refresh = 0, rotation = 0, reloadGeneration = 0;
  JobsIconfontAsset asset = JobsIconfontAsset.logo;
  JobsIconfontGlyph selected = JobsIconfontGlyph.component;
  Uint8List? raster;
  String status = '等待';
  int renderGeneration = 0;
  @override
  void dispose() {
    query.dispose();
    sample.dispose();
    super.dispose();
  }

  Future<void> render() async {
    final generation = ++renderGeneration;
    final bytes = await selected.rasterize(
      size: scaledSize * 2,
      scale: MediaQuery.devicePixelRatioOf(context),
      color: Theme.of(context).colorScheme.primary,
    );
    if (mounted && generation == renderGeneration)
      setState(() => raster = bytes);
  }

  void event(JobsIconfontCacheSource source) {
    if (mounted)
      setState(
        () => status = switch (source) {
          JobsIconfontCacheSource.memory => '内存缓存',
          JobsIconfontCacheSource.disk => '磁盘缓存',
          JobsIconfontCacheSource.network => '网络',
        },
      );
  }

  Widget image({
    JobsIconfontAsset? value,
    int? token,
    double? width,
  }) => JobsIconfontImage(
    key: ValueKey('preview-$reloadGeneration'),
    asset: value ?? asset,
    refreshToken: token ?? refresh,
    width: width ?? scaledSize * 3,
    height: 110.dh,
    onResult: event,
    onError: () {
      if (mounted) setState(() => status = '失败');
    },
  );
  static const appleURL = 'https://developer.apple.com/xcode/swiftui/';
  Future<void> openApple() async {
    try {
      final opened = await launchUrl(Uri.parse(appleURL));
      if (!opened && mounted) uiNotice(context, '失败');
    } catch (_) {
      if (mounted) uiNotice(context, '失败');
    }
  }

  Future<void> shareApple() async {
    try {
      if (JobsPlatformLab.hasNativeBridge) {
        await JobsPlatformLab.invoke<Object?>(
          'system.share',
          {
            'url': appleURL,
            'text': 'SwiftUI',
          },
        );
      } else if (!await shareBrowserLink(appleURL)) {
        if (mounted) uiNotice(context, '当前平台不支持系统分享');
      }
    } catch (_) {
      if (mounted) uiNotice(context, '失败');
    }
  }

  Widget glyphPanel() {
    final keyword = query.text.toLowerCase();
    final entries = JobsIconfontGlyph.values
        .where((e) => e.name.toLowerCase().contains(keyword))
        .toList();
    return ListView(
      padding: EdgeInsets.all(16.dr),
      children: [
        TextField(
          controller: query,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: uiTr(context, '搜索功能'),
          ),
        ),
        SizedBox(
          height: 16.dh,
        ),
        Wrap(
          spacing: 8.dw,
          runSpacing: 8.dh,
          children: [
            for (final glyph in entries)
              ChoiceChip(
                avatar: glyph.build(
                  size: 24.dr,
                  color: Theme.of(context).colorScheme.primary,
                ),
                label: Text.rich(
                  jobsSearchHighlight(context, glyph.name, keyword),
                ),
                selected: selected == glyph,
                onSelected: (_) => setState(() {
                  selected = glyph;
                  raster = null;
                }),
              ),
          ],
        ),
        if (entries.isEmpty)
          uiEmpty(
            context,
            () {
              query.clear();
              setState(() {});
            },
          ),
        SizedBox(
          height: 24.dh,
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 24.dw,
          children: [
            selected.build(
              size: scaledSize,
              color: Theme.of(context).colorScheme.primary,
            ),
            Text(
              selected.character,
              style: AppTextStyles.text(
                fontFamily: JobsIconfontGlyph.fontFamily,
                fontSize: scaledSize,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            OutlinedButton(
              onPressed: render,
              child: selected.build(
                size: scaledSize,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 16.dh,
        ),
        FilledButton(
          onPressed: render,
          child: Text(uiTr(context, '生成')),
        ),
        if (raster != null)
          Image.memory(
            raster!,
            width: scaledSize * 2,
            height: scaledSize * 2,
          ),
        Text('U+${selected.codePoint.toRadixString(16).toUpperCase()}'),
      ],
    );
  }

  Widget textPanel() => ListView(
    padding: EdgeInsets.all(20.dr),
    children: [
      TextField(
        controller: sample,
        maxLines: 3,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: uiTr(context, '内容'),
        ),
      ),
      SizedBox(
        height: 20.dh,
      ),
      Text(
        sample.text,
        textAlign: TextAlign.center,
        style: AppTextStyles.text(
          fontFamily: JobsIconfontGlyph.textFontFamily,
          fontFamilyFallback: const [
            'packages/jobs_demo_foundation/NotoTibetan',
          ],
          fontSize: scaledSize,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      SizedBox(
        height: 24.dh,
      ),
      Text(
        sample.text,
        textAlign: TextAlign.center,
        style: AppTextStyles.sized(
          fontSize: scaledSize,
        ),
      ),
    ],
  );
  Widget remotePanel() => ListView(
    padding: EdgeInsets.all(20.dr),
    children: [
      DropdownButtonFormField<JobsIconfontAsset>(
        initialValue: asset,
        isExpanded: true,
        items: [
          for (final value in JobsIconfontAsset.values)
            DropdownMenuItem(
              value: value,
              child: Text(value.name),
            ),
        ],
        onChanged: (value) => setState(() {
          asset = value!;
          refresh = 0;
          status = '等待';
        }),
      ),
      SizedBox(
        height: 24.dh,
      ),
      Center(
        child: image(),
      ),
      SizedBox(
        height: 16.dh,
      ),
      Text(
        uiTr(context, status),
        textAlign: TextAlign.center,
      ),
      Wrap(
        spacing: 8.dw,
        children: [
          OutlinedButton.icon(
            onPressed: openApple,
            icon: const Icon(Icons.open_in_new),
            label: Text(uiTr(context, '打开Apple官方页面')),
          ),
          OutlinedButton.icon(
            onPressed: shareApple,
            icon: const Icon(Icons.share),
            label: Text(uiTr(context, '系统分享链接')),
          ),
        ],
      ),
      Wrap(
        spacing: 8.dw,
        children: [
          FilledButton(
            onPressed: () => setState(() => refresh++),
            child: Text(uiTr(context, '重新加载')),
          ),
          OutlinedButton(
            onPressed: () async {
              await JobsIconfontCache.shared.clear();
              if (mounted)
                setState(() {
                  refresh++;
                  status = '等待';
                });
            },
            child: Text(uiTr(context, '清空')),
          ),
        ],
      ),
    ],
  );
  Widget reusePanel() => Column(
    children: [
      TextButton.icon(
        onPressed: () => setState(() => rotation++),
        icon: const Icon(Icons.swap_horiz),
        label: Text(uiTr(context, '切换卡片')),
      ),
      Expanded(
        // 列表按需构建可见条目。itemCount 是数量，itemBuilder 按索引提供每行。
        child: ListView.builder(
          itemCount: 40,
          itemBuilder: (context, index) {
            final value = JobsIconfontAsset
                .values[(index + rotation) % JobsIconfontAsset.values.length];
            return ListTile(
              key: ValueKey(index),
              leading: JobsIconfontImage(
                key: ValueKey('image-$index'),
                asset: value,
                width: 54.dw,
                height: 54.dh,
              ),
              title: Text('$index ${value.name}'),
              subtitle: Text(uiTr(context, '图片')),
            );
          },
        ),
      ),
    ],
  );
  Widget cachePanel() => ListView(
    padding: EdgeInsets.all(20.dr),
    children: [
      Center(
        child: image(),
      ),
      Text(
        uiTr(context, status),
        textAlign: TextAlign.center,
      ),
      SizedBox(
        height: 16.dh,
      ),
      FilledButton(
        onPressed: () => setState(() {
          refresh = 0;
          reloadGeneration++;
          status = '等待';
        }),
        child: Text(uiTr(context, '读取')),
      ),
      OutlinedButton(
        onPressed: () {
          JobsIconfontCache.shared.clearMemory();
          setState(() {
            refresh = 0;
            reloadGeneration++;
            status = '等待';
          });
        },
        child: Text(uiTr(context, '磁盘缓存')),
      ),
      TextButton(
        onPressed: () async {
          await JobsIconfontCache.shared.clear();
          if (mounted)
            setState(() {
              refresh = 0;
              reloadGeneration++;
              status = '等待';
            });
        },
        child: Text(uiTr(context, '清空')),
      ),
    ],
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '图标字体实验')),
    ),
    body: Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Padding(
            padding: EdgeInsets.all(JobsDemoScale.of(context).radius(8)),
            child: Wrap(
              spacing: JobsDemoScale.of(context).width(8),
              children: [
                for (var index = 0; index < 5; index++)
                  ChoiceChip(
                    label: Text(
                      uiTr(
                        context,
                        ['图标字体实验', '字号', '网络', '条目', '内存缓存'][index],
                      ),
                    ),
                    selected: index == tab,
                    onSelected: (_) => setState(() => tab = index),
                  ),
              ],
            ),
          ),
        ),
        Slider(
          value: size,
          min: 18,
          max: 64,
          onChanged: (value) => setState(() => size = value),
        ),
        Expanded(
          child: switch (tab) {
            0 => glyphPanel(),
            1 => textPanel(),
            2 => remotePanel(),
            3 => reusePanel(),
            _ => cachePanel(),
          },
        ),
      ],
    ),
  );
}
