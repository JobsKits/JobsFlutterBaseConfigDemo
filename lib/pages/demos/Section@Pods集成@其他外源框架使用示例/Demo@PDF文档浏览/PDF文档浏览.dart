import 'dart:typed_data';
import 'dart:async';

import 'package:jobs_platform_lab/jobs_platform_lab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

import '../../../demo_hub/platform_support.dart';
import '../../../demo_hub/platform_strings.dart';

// 作用：打开 PDF 样本并前后翻页，观察原生 PDF 渲染和页码的同步。
// 独立运行：flutter run -t "lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@PDF文档浏览/PDF文档浏览.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: platformPdfDescription,
    home: PDFDocumentLabDemo(),
  ),
);

const platformPdfDescription = '打开 PDF 样本并前后翻页，观察原生 PDF 渲染和页码的同步。';

class PDFDocumentLabDemo extends StatefulWidget {
  const PDFDocumentLabDemo({super.key});
  @override
  State<PDFDocumentLabDemo> createState() => _PDFDocumentLabDemoState();
}

class _PDFDocumentLabDemoState extends State<PDFDocumentLabDemo> {
  final state = NativeLabState();
  final password = TextEditingController();
  int pages = 0;
  int index = 0;
  Uint8List? raster;
  Future<void> open() async {
    Uint8List? bytes;
    // 鸿蒙由 PDF 通道直接打开系统选择器，保留文档的临时读取授权。
    if (!JobsPlatformLab.isHarmonyOS) {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      bytes = await file?.readAsBytes();
      if (!mounted || bytes == null) return;
    }
    final value = await state.run(
      'pdf.open',
      {
        'bytes': ?bytes,
        'password': password.text,
      },
    );
    if (value is Map && value['cancelled'] != true && mounted) {
      setState(() {
        pages = value['pages'] as int;
        index = 0;
      });
      await render();
    }
  }

  Future<void> render() async {
    final value = await state.run(
      'pdf.page',
      {
        'index': index,
        'width': 1200,
      },
    );
    if (value is Uint8List && mounted) setState(() => raster = value);
  }

  @override
  void dispose() {
    if (JobsPlatformLab.hasNativeBridge) {
      unawaited(JobsPlatformLab.invoke<void>('pdf.close').catchError((_) {}));
    }
    state.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NativeLabPanel(
    title: 'PDF文档浏览',
    state: state,
    children: [
      TextField(
        controller: password,
        obscureText: true,
        decoration: InputDecoration(
          labelText: platformText(context, '密码'),
        ),
      ),
      FilledButton(
        onPressed: open,
        child: Text(platformText(context, '打开PDF')),
      ),
      if (raster != null)
        SizedBox(
          height: JobsDemoScale.of(context).height(420),
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 5,
            child: Image.memory(raster!),
          ),
        ),
      Wrap(
        spacing: JobsDemoScale.of(context).width(8),
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('${index + 1} / $pages'),
          FilledButton.tonal(
            onPressed: index > 0
                ? () async {
                    setState(() => index--);
                    await render();
                  }
                : null,
            child: Text(platformText(context, '上一页')),
          ),
          FilledButton.tonal(
            onPressed: index + 1 < pages
                ? () async {
                    setState(() => index++);
                    await render();
                  }
                : null,
            child: Text(platformText(context, '下一页')),
          ),
        ],
      ),
    ],
  );
}
