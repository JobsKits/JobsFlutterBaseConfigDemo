import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
// image_picker 插件只能分别调用拍照或录像功能，但不能直接调用系统相机应用的完整界面
import 'package:image_picker/image_picker.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：通过系统相机拍照并预览图片，观察设备能力与权限处理。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@媒体与设备/Demo@系统相机拍照/CameraPicDemo✅.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '系统相机拍照',
);

const demoDescription = '通过系统相机拍照并预览图片，观察设备能力与权限处理。';

// 公共测试器路径

// 仅调取相机进行拍照和回调显示
// 真机运行如果出现空白页面的解决方案：
// 方案1、在工程根目录下执行 flutter run --release 或者
// 方案2、通过 flutter devices 拿到设备id，然后 flutter run -d 设备ID。比如
// flutter run lib/调用本地相册+调用本机摄像头拍照（全部验证通过）/CameraDemo2.dart -d 00008110-000625583EE3801E

// 权限问题：Flutter代码不配置设备权限。配置权限需要进入特定的代码里面，按照设备所属的代码规范进行配置。比如：
// iOS进入`info.plist`里面进行配置
// Android通常只涉及两个主要文件：`AndroidManifest.xml` 和 `build.gradle`

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    ImagePickerDemo(
      imageSource: ImageSource.camera,
    ),
    title: 'Image Picker Demo - Camera',
  ),
);

class ImagePickerDemo extends StatefulWidget {
  final ImageSource imageSource;
  const ImagePickerDemo({
    super.key,
    required this.imageSource,
  });
  @override
  State<ImagePickerDemo> createState() => _ImagePickerDemoState();
}

class _ImagePickerDemoState extends State<ImagePickerDemo> {
  File? _image;
  final picker = ImagePicker();

  Future getImage() async {
    final pickedFile = await picker.pickImage(
      source: widget.imageSource,
    );
    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      } else {
        legacyDebugPrint('No image selected.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Image Picker Demo - Camera'),
      ),
      body: Center(
        child: _image == null
            ? const LegacyText('No image selected.')
            : Image.file(_image!),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: getImage,
        tooltip: legacyControlLabel(context, 'Take a Photo'),
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const ImagePickerDemo(
  imageSource: ImageSource.camera,
);
