# <span id="前言">JobsRustOCRByPub 鸿蒙专版</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [🔥 入口与使用](#jobs-toc-heading-2)
- [一、宿主与限制](#jobs-toc-heading-3)
- [二、验证](#jobs-toc-heading-4)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：19（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">🔥 入口与使用</span><!-- jobs-toc:heading-end -->

鸿蒙专版通过 [JobsRustOCRPlugin](./src/main/ets/JobsRustOCRPlugin.ets) 把 `jobs/rust_ocr` 接入 [**HarmonyOS Core Vision Kit**](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/core-vision-text-recognition-api/)。鸿蒙端调用系统服务，无需打包 Apple 使用的 Rust SDK。接口沿用 [Dart 客户端](../lib/jobs_rust_ocr.dart)。

| 调用 | 鸿蒙行为 |
| --- | --- |
| `coreVersion()` | 设备支持时返回 `HarmonyOS Core Vision Kit`，与 `JobsOCRResult.harmonyEngine` 一致 |
| `sampleImage()` | 返回[随包 PNG](./src/main/resources/rawfile/jobs_rust_ocr_sample.png)，尺寸为 1600 × 500 |
| `recognize()` | 对同一张样本执行系统文字识别 |
| `recognize(image: bytes)` | 解码 PNG 或 JPEG，校正方向，返回文字和原图像素坐标。解码长边最多 4096 像素，行框按比例映回正向原图 |
| `cancel()` | 标记当前请求已取消。系统调用返回后释放资源，原请求以 `cancelled` 结束，期间再次识别返回 `busy` |

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">一、宿主与限制 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

- 使用鸿蒙专版清单和 [**Flutter**](https://flutter.dev/) 的鸿蒙适配 SDK，保留生成的插件注册入口。宿主需要 Stage 模型、API 12 或以上以及 `SystemCapability.AI.OCR.TextRecognition`。若 Flutter SDK 要求更高的 API 级别，以宿主构建配置为准。
- 设备与区域限制见[华为官方能力说明](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/core-vision-introduction/)。系统服务对地区有要求，请在受支持的中国大陆设备上验证。服务缺失或初始化失败返回 `core_unavailable`，图片无效返回 `invalid_image`。
- 系统接口提供文字和角点，未提供逐行置信度。展示时先检查 `hasConfidence`。插件不记录识别内容，也不保存用户图片。

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">二、验证 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

- 独立临时宿主已完成 arm64 调试版未签名 HAP 编译，核对插件注册、引擎名称与随包样本。构建使用 Flutter `3.44.9+ohos-1.0.0` 和 Dart `3.12.2`。这些版本仅记录验证环境。
- [Dart 测试](../test/README.md)使用模拟通道。真实识别需要在已签名的设备上打开「离线文字识别」，读取预置样本后执行识别，核对引擎名称、末行 `Jobs OCR 2026` 和行框位置。再选择带方向信息的手机照片，核对方向、取消后无迟到文字以及再次识别。
- 样本取自 Jobs 自建的混合文字测试图，第一行的 Rust 是图片内容。鸿蒙识别引擎以 `engine` 字段为准。本轮尚未连接鸿蒙设备验证推理。

<a id="🔚" href="#前言">我是有底线的➤点我回到首页</a>
