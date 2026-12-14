import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart'; // 公共测试器路径
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：写入和读取本地样例，观察键值存储如何在不同访问时机恢复数据。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@网络与存储/Demo@本地数据存取/StorageHelperDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '本地数据存取',
);

const demoDescription = '写入和读取本地样例，观察键值存储如何在不同访问时机恢复数据。';

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    StorageDemo(),
    title: '本地数据存取',
  ),
);

class StorageDemo extends StatefulWidget {
  const StorageDemo({super.key});
  @override
  State<StorageDemo> createState() => _StorageDemoState();
}

class _StorageDemoState extends State<StorageDemo> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _stringController = TextEditingController();
  final TextEditingController _intController = TextEditingController();
  final TextEditingController _doubleController = TextEditingController();
  final TextEditingController _boolController = TextEditingController();
  final TextEditingController _dateTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadStoredData();
  }

  Future<void> _loadStoredData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userInfoString = prefs.getString('userInfo');
    if (userInfoString != null) {
      Map<String, dynamic> userInfoMap = jsonDecode(userInfoString);
      _nameController.text = userInfoMap['name'].toString().isEmpty
          ? ""
          : userInfoMap['name'];
      _ageController.text = userInfoMap['age'].toString().isEmpty
          ? ""
          : userInfoMap['age'].toString();
    }

    _stringController.text = prefs.getString('stringValue') ?? '';
    _intController.text = (prefs.getInt('intValue') ?? '').toString();
    _doubleController.text = (prefs.getDouble('doubleValue') ?? '').toString();
    _boolController.text = (prefs.getBool('boolValue') ?? '').toString();
    _dateTimeController.text = prefs.getString('dateTimeValue') ?? '';
  }

  Future<void> _saveString() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'stringValue',
      _stringController.text,
    );
    _showSuccessMessage('字符串 ${_stringController.text} 存储成功');
  }

  Future<void> _saveInt() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'intValue',
      int.parse(_intController.text),
    );
    _showSuccessMessage('int值 ${_intController.text} 存储成功');
  }

  Future<void> _saveDouble() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(
      'doubleValue',
      double.parse(_doubleController.text),
    );
    _showSuccessMessage('Double值 ${_doubleController.text} 存储成功');
  }

  Future<void> _saveBool() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      'boolValue',
      _boolController.text.toLowerCase() == 'true',
    );
    _showSuccessMessage('Dool值 ${_boolController.text} 存储成功');
  }

  Future<void> _saveDateTime() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'dateTimeValue',
      _dateTimeController.text,
    );
    _showSuccessMessage('DateTime值 ${_dateTimeController.text} 存储成功');
  }

  Future<void> _saveUserInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String userInfo;
    if (_ageController.text.isEmpty || _ageController.text is! int) {
      userInfo = jsonEncode({
        'name': _nameController.text.isEmpty ? "" : _nameController.text,
      });
    } else {
      userInfo = jsonEncode({
        'name': _nameController.text.isEmpty ? "" : _nameController.text,
        'age': int.parse(_ageController.text),
      });
    }

    await prefs.setString('userInfo', userInfo);

    if (_ageController.text.isEmpty || _ageController.text is! int) {
      _showSuccessMessage('Userinfo.姓名 ${_nameController.text} 存储成功');
    } else {
      _showSuccessMessage('Userinfo.姓名 ${_nameController.text} 存储成功');
      _showSuccessMessage('Userinfo.年龄 ${_ageController.text} 存储成功');
    }
  }

  Future<void> _resetAll() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _nameController.clear();
    _ageController.clear();
    _stringController.clear();
    _intController.clear();
    _doubleController.clear();
    _boolController.clear();
    _dateTimeController.clear();
    _showSuccessMessage('重置数据成功');
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LegacyText(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('本地数据存取的Demo'),
      ),
      body: Padding(
        padding: EdgeInsets.all(demoScale.radius(16.0)),
        child: ListView(
          children: [
            _buildTextField(
              '姓名',
              _nameController,
              _saveUserInfo,
            ),
            _buildTextField(
              '年龄',
              _ageController,
              _saveUserInfo,
            ),
            _buildTextField(
              'String Value',
              _stringController,
              _saveString,
            ),
            _buildTextField(
              'Integer Value',
              _intController,
              _saveInt,
            ),
            _buildTextField(
              'Double Value',
              _doubleController,
              _saveDouble,
            ),
            _buildTextField(
              'Boolean Value',
              _boolController,
              _saveBool,
            ),
            _buildTextField(
              'Date Time Value',
              _dateTimeController,
              _saveDateTime,
            ),
            SizedBox(
              height: demoScale.height(20),
            ),
            ElevatedButton(
              onPressed: _resetAll,
              child: const LegacyText('全部重置'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    Future<void> Function() saveFunction,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 8.0.dh,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: legacyInputDecoration(
                context,
                InputDecoration(
                  labelText: label,
                ),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: saveFunction,
            child: const LegacyText('保存'),
          ),
        ],
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('本地数据存取'),
    ),
    body: SafeArea(
      child: const StorageDemo(),
    ),
  ),
);
