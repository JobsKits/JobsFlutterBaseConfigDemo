import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：通过系统浏览器打开 Apple 官网或用户输入的网页地址。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用工具集/Demo@统一打开外部地址/统一打开外部地址.dart"

void main() => runApp(
  const JobsDemoApp(
    home: ExternalAddressDemo(),
  ),
);

const openAddressTitle = '统一打开外部 URL';
const openAddressDescription = '通过系统浏览器打开 Apple 官网或用户输入的网页地址。';

class ExternalAddressDemo extends StatefulWidget {
  const ExternalAddressDemo({super.key});

  @override
  State<ExternalAddressDemo> createState() => _ExternalAddressDemoState();
}

class _ExternalAddressDemoState extends State<ExternalAddressDemo> {
  final _address = TextEditingController();
  bool _opening = false;

  Future<void> _open(String value) async {
    if (_opening) return;
    FocusScope.of(context).unfocus();
    final input = value.trim();
    final initial = Uri.tryParse(input);
    final url = initial?.hasScheme == true
        ? initial
        : Uri.tryParse('https://$input');
    setState(() => _opening = true);
    try {
      final allowed =
          url != null &&
          (url.scheme == 'http' || url.scheme == 'https') &&
          url.host.isNotEmpty &&
          url.userInfo.isEmpty;
      if (allowed &&
          await launchUrl(
            url,
            mode: LaunchMode.externalApplication,
          )) {
        return;
      }
      _showFailure();
    } on Object {
      _showFailure();
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  void _showFailure() {
    if (mounted)
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(tr(context, '无法打开这个 URL')),
          ),
        );
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(tr(context, openAddressTitle)),
      ),
      body: ListView(
        padding: EdgeInsets.all(scale.radius(18)),
        children: [
          Text(
            tr(context, openAddressDescription),
            style: AppTextStyles.colored(
              color: colors.onSurfaceVariant,
            ),
          ),
          SizedBox(
            height: scale.height(14),
          ),
          FilledButton(
            onPressed: _opening ? null : () => _open('https://www.apple.com'),
            child: Text(tr(context, '打开 Apple 官网')),
          ),
          SizedBox(
            height: scale.height(14),
          ),
          Row(
            children: [
              Expanded(
                // 输入框的 controller 负责读写文本，onChanged 接收用户输入变化，decoration 控制外观。
                child: TextField(
                  controller: _address,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  enableSuggestions: false,
                  onSubmitted: _open,
                  decoration: InputDecoration(
                    hintText: tr(context, '输入或粘贴 URL'),
                  ),
                ),
              ),
              SizedBox(
                width: scale.width(8),
              ),
              TextButton(
                onPressed: _opening ? null : () => _open(_address.text),
                child: Text(tr(context, '打开')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
