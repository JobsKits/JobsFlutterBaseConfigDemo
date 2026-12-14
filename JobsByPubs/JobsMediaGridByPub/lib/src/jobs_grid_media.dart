import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

// 作用：把图片、视频和选择器数据整理成网格识别的媒体对象。

enum JobsGridMediaKind { photo, animated, video }

class JobsGridMedia {
  JobsGridMedia.asset(
    String path,
    this.kind, {
    this.posterAsset,
  }) : asset = path,
       file = null;

  JobsGridMedia.file(
    XFile source,
    this.kind,
  ) : file = source,
      asset = null,
      posterAsset = null;

  final JobsGridMediaKind kind;
  final String? asset;
  final XFile? file;
  final String? posterAsset;
  late final Future<Uint8List>? _bytes = file?.readAsBytes();

  Widget image(BoxFit fit) {
    final path = asset;
    if (path != null) {
      return Image.asset(
        path,
        fit: fit,
        errorBuilder: _fallback,
      );
    }
    return FutureBuilder<Uint8List>(
      future: _bytes,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Image.memory(
            snapshot.requireData,
            fit: fit,
            errorBuilder: _fallback,
          );
        }
        if (snapshot.hasError) {
          return _fallback(
            context,
            snapshot.error!,
            snapshot.stackTrace,
          );
        }
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );
  }

  static Widget _fallback(
    BuildContext context,
    Object error,
    StackTrace? stack,
  ) {
    return const Center(
      child: Icon(Icons.broken_image_outlined),
    );
  }
}
