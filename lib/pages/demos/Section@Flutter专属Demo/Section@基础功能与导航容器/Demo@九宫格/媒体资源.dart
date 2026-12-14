import 'package:jobs_flutter_base_config/commons/index.dart'
    show AppImages, AppVideos;
import 'package:jobs_media_grid/jobs_media_grid.dart';

// 作用：集中提供九宫格示例使用的图片和视频资源。

List<JobsGridMedia> buildDemoMedia() => [
  JobsGridMedia.asset(
    AppImages.flower.assetName,
    JobsGridMediaKind.photo,
  ),
  JobsGridMedia.asset(
    AppVideos.welcome.path,
    JobsGridMediaKind.video,
    posterAsset: AppVideos.welcome.poster.assetName,
  ),
  JobsGridMedia.asset(
    AppImages.welcomeAnimation.assetName,
    JobsGridMediaKind.animated,
  ),
  JobsGridMedia.asset(
    AppImages.carouselFirst.assetName,
    JobsGridMediaKind.photo,
  ),
  JobsGridMedia.asset(
    AppImages.carouselSecond.assetName,
    JobsGridMediaKind.photo,
  ),
];
