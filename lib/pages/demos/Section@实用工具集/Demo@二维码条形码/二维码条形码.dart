import 'package:material_ui/material_ui.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/lab_support.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：输入文本并切换 QR、Code128 或 DataMatrix，比较相同内容生成的编码图形。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用工具集/Demo@二维码条形码/二维码条形码.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: parityBarcodeDescription,
    home: BarcodeDemo(),
    title: '二维码条形码',
  ),
);

const parityBarcodeDescription =
    '输入文本并切换 QR、Code128 或 DataMatrix，比较相同内容生成的编码图形。';

class BarcodeDemo extends StatefulWidget {
  const BarcodeDemo({super.key});
  @override
  State<BarcodeDemo> createState() => _State();
}

class _State extends State<BarcodeDemo> {
  final input = TextEditingController(
    text: 'Jobs Flutter 2026',
  );
  int mode = 0;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LabFrame(
    title: '二维码条形码',
    children: [
      TextField(
        controller: input,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: labTr(context, '内容'),
        ),
      ),
      Wrap(
        spacing: JobsDemoScale.of(context).width(8),
        children: [
          for (var i = 0; i < 3; i++)
            ChoiceChip(
              label: Text(['QR', 'Code128', 'DataMatrix'][i]),
              selected: mode == i,
              onSelected: (_) => setState(() => mode = i),
            ),
        ],
      ),
      Center(
        child: DecoratedBox(
          decoration: DemoDecorations.whiteCodeSurface,
          child: Padding(
            padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
            child: BarcodeWidget(
              barcode: [
                Barcode.qrCode(),
                Barcode.code128(),
                Barcode.dataMatrix(),
              ][mode],
              data: input.text.isEmpty ? 'Jobs' : input.text,
              color: Colors.black,
              width: JobsDemoScale.of(context).width(240),
              height: mode == 1
                  ? JobsDemoScale.of(context).height(100)
                  : JobsDemoScale.of(context).height(240),
              drawText: false,
              errorBuilder: (_, error) => SizedBox(
                width: JobsDemoScale.of(context).width(240),
                child: Text(
                  error,
                  style: AppTextStyles.black,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
