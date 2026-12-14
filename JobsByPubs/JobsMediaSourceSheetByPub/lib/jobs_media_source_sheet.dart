import 'package:material_ui/material_ui.dart';

// 作用：显示拍摄或相册菜单，并返回用户选择的媒体来源。

enum JobsMediaSource { gallery, camera }

/// Returns the selected source, or null when dismissed. Permissions and media
/// acquisition belong to the caller.
Future<JobsMediaSource?> showJobsMediaSourceSheet(
  BuildContext context, {
  String galleryLabel = '相册',
  String cameraLabel = '照相',
  String cancelLabel = '取消',
}) => showModalBottomSheet<JobsMediaSource>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        16,
        8,
        16,
        8,
      ),
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 480,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.photo_library_outlined),
                        title: Text(galleryLabel),
                        onTap: () =>
                            Navigator.pop(context, JobsMediaSource.gallery),
                      ),
                      const Divider(
                        height: 1,
                      ),
                      ListTile(
                        leading: const Icon(Icons.photo_camera_outlined),
                        title: Text(cameraLabel),
                        onTap: () =>
                            Navigator.pop(context, JobsMediaSource.camera),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 8,
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFB3261E),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(cancelLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  },
);
