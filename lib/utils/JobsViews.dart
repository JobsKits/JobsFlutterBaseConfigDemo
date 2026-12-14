import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart' show StringX;
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：提供列表加载中、无更多内容及空态的通用组件。

Widget JobsNoMoreView() {
  return Builder(
    builder: (context) {
      final scale = JobsDemoScale.of(context);
      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: scale.height(12),
        ),
        child: Center(
          child: Text(
            "- ".append("没有更多了".tr).append(" -"),
            style: AppTextStyles.text(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: scale.font(12),
            ),
          ),
        ),
      );
    },
  );
}

Widget JobsLoadingView() {
  return Builder(
    builder: (context) {
      final scale = JobsDemoScale.of(context);
      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: scale.height(12),
        ),
        child: Center(
          child: SizedBox.square(
            dimension: scale.width(18),
            child: CircularProgressIndicator(
              strokeWidth: scale.radius(2),
            ),
          ),
        ),
      );
    },
  );
}

Widget JobsEmptyHint({
  required VoidCallback onRetry,
}) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(
        Icons.image_not_supported_outlined,
        size: 48.dr,
      ),
      SizedBox(
        height: 8.dh,
      ),
      const Text('暂无内容'),
      OutlinedButton(
        onPressed: onRetry,
        child: Text('点我重试'.tr),
      ),
    ],
  );
}

// Widget JobsEmptyView() {
//   return Container(
//     height: 500.h,
//     width: double.infinity,
//     decoration: BoxDecoration(
//       color: Colors.transparent,
//       borderRadius: BorderRadius.circular(30.r),
//     ),
//     child: Column(
//       children: [
//         SizedBox(height: 50.h),
//         SvgPicture.asset(
//           Assets.theme1.images.home.iconListEmpty,
//           width: 300.w,
//         ),
//         Text(
//           '暂无数据'.tr,
//           style: TextStyle(color: Colors.white, fontSize: 40.sp),
//         ),
//       ],
//     ),
//   );
// }

// Widget JobsEmptyWhiteView() {
//   return Container(
//     height: 500.h,
//     width: double.infinity,
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(30.r),
//     ),
//     child: Column(
//       children: [
//         SizedBox(height: 50.h),
//         SvgPicture.asset(
//           Assets.theme1.images.home.iconListEmpty,
//           width: 300.w,
//         ),
//         Text(
//           '暂无数据',
//           style: TextStyle(fontSize: 40.sp),
//         ),
//       ],
//     ),
//   );
// }

// Widget JobsBuildEmptyView() {
//   return Container(
//     height: 700.h,
//     width: double.infinity,
//     decoration: BoxDecoration(
//       color: Get.context?.customTheme?.pageTwoBg,
//       borderRadius: BorderRadius.circular(30.r),
//     ),
//     child: Column(
//       children: [
//         SizedBox(height: 50.h),
//         SvgPicture.asset(
//           Assets.theme1.images.home.iconListEmpty,
//           width: 300.w,
//         ),
//         Text(
//           '暂无数据'.tr,
//           style: TextStyle(fontSize: 40.sp),
//         ),
//       ],
//     ),
//   );
// }

// Widget buildEmptyView() {
//   return Container(
//     height: 700.h,
//     width: double.infinity,
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(30.r),
//     ),
//     child: Column(
//       children: [
//         SizedBox(height: 50.h),
//         SvgPicture.asset(
//           Assets.theme1.images.home.iconListEmpty,
//           width: 300.w,
//         ),
//         Text(
//           '暂无数据'.tr,
//           style: TextStyle(fontSize: 40.sp),
//         ),
//       ],
//     ),
//   );
// }
