import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { textRecognition } from '@kit.CoreVisionKit';
import { image } from '@kit.ImageKit';
import {
  FlutterPlugin, FlutterPluginBinding, MethodCall, MethodCallHandler, MethodChannel, MethodResult
} from '@ohos/flutter_ohos';

const ENGINE = 'HarmonyOS Core Vision Kit';
const SAMPLE = 'jobs_rust_ocr_sample.png';

class Recognition {
  cancelled: boolean = false;
  errorCode: string = 'invalid_image';
}

// 解码后按 EXIF 校正方向，让行框与 Flutter 展示的原图一致。
async function orient(source: image.ImageSource, pixels: image.PixelMap): Promise<boolean> {
  let value: string = '1';
  try {
    value = await source.getImageProperty(image.PropertyKey.ORIENTATION, { defaultValue: '1' });
  } catch {
    return false; // 无 EXIF 的输入保持原方向。
  }
  const names = ['top-left', 'top-right', 'bottom-right', 'bottom-left',
    'left-top', 'right-top', 'right-bottom', 'left-bottom'];
  const code = Number(value) || names.indexOf(value.toLowerCase()) + 1;
  if (code === 2 || code === 5 || code === 7) {
    await pixels.flip(true, false);
  } else if (code === 4) {
    await pixels.flip(false, true);
  }
  if (code === 3) {
    await pixels.rotate(180);
  } else if (code === 5 || code === 8) {
    await pixels.rotate(270);
  } else if (code === 6 || code === 7) {
    await pixels.rotate(90);
  }
  return code >= 5 && code <= 8;
}

// 系统只提供行角点。按实际解码尺寸映回原图，不补造置信度。
function encodeLines(blocks: textRecognition.TextBlock[], scaleX: number, scaleY: number): Map<string, Object>[] {
  const lines: Map<string, Object>[] = [];
  for (const block of blocks) {
    for (const line of block.lines) {
      if (!line.cornerPoints.length) {
        continue;
      }
      const xs = line.cornerPoints.map((point: textRecognition.PixelPoint) => point.x * scaleX);
      const ys = line.cornerPoints.map((point: textRecognition.PixelPoint) => point.y * scaleY);
      const entry = new Map<string, Object>();
      entry.set('text', line.value);
      entry.set('bbox', [Math.min(...xs), Math.min(...ys), Math.max(...xs), Math.max(...ys)]);
      lines.push(entry);
    }
  }
  return lines;
}

async function readText(pixels: image.PixelMap, job: Recognition): Promise<textRecognition.TextRecognitionResult> {
  if (job.cancelled) {
    throw new Error('Cancelled');
  }
  job.errorCode = 'core_unavailable';
  if (!await textRecognition.init()) {
    throw new Error('OCR service unavailable');
  }
  try {
    if (job.cancelled) {
      throw new Error('Cancelled');
    }
    job.errorCode = 'recognition_failed';
    const vision: textRecognition.VisionInfo = { pixelMap: pixels };
    return await textRecognition.recognizeText(vision);
  } catch (error) {
    const code = (error as BusinessError).code;
    if (code === 401) {
      job.errorCode = 'invalid_image';
    } else if (code === 1001400002) {
      job.errorCode = 'core_unavailable';
    }
    throw new Error(job.errorCode);
  } finally {
    await textRecognition.release();
  }
}

async function recognize(data: Uint8Array, job: Recognition): Promise<Map<string, Object>> {
  const start = Date.now();
  const source = image.createImageSource(data.buffer.slice(data.byteOffset, data.byteOffset + data.byteLength));
  try {
    const original = (await source.getImageInfo()).size;
    const ratio = Math.min(1, 4096 / Math.max(original.width, original.height));
    const pixels = await source.createPixelMap({
      desiredPixelFormat: image.PixelMapFormat.RGBA_8888,
      desiredSize: {
        width: Math.max(1, Math.round(original.width * ratio)),
        height: Math.max(1, Math.round(original.height * ratio))
      },
      editable: true
    });
    try {
      const swapped = await orient(source, pixels);
      const width = swapped ? original.height : original.width;
      const height = swapped ? original.width : original.height;
      const decoded = (await pixels.getImageInfo()).size;
      const text = await readText(pixels, job);
      const reply = new Map<string, Object>();
      reply.set('engine', ENGINE);
      reply.set('width', width);
      reply.set('height', height);
      reply.set('elapsed_ms', Date.now() - start);
      reply.set('text', text.value);
      reply.set('lines', encodeLines(text.blocks, width / decoded.width, height / decoded.height));
      return reply;
    } finally {
      await pixels.release();
    }
  } finally {
    await source.release();
  }
}

export default class JobsRustOCRPlugin implements FlutterPlugin, MethodCallHandler {
  private channel?: MethodChannel;
  private context?: common.Context;
  private active?: Recognition;

  getUniqueClassName(): string {
    return 'JobsRustOCRPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.context = binding.getApplicationContext();
    this.channel = new MethodChannel(binding.getBinaryMessenger(), 'jobs/rust_ocr');
    this.channel.setMethodCallHandler(this);
  }

  onDetachedFromEngine(_binding: FlutterPluginBinding): void {
    this.channel?.setMethodCallHandler(null);
    this.channel = undefined;
    this.context = undefined;
    this.cancel();
  }

  private cancel(): void {
    // 系统 API 没有中断句柄。等原任务释放资源后丢弃迟到结果。
    if (this.active) {
      this.active.cancelled = true;
    }
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    const context = this.context;
    const channel = this.channel;
    if (!context || !channel) {
      result.error('core_unavailable', 'Flutter engine detached', null);
      return;
    }
    switch (call.method) {
      case 'cancel':
        this.cancel();
        result.success(null);
        return;
      case 'sampleImage':
        context.resourceManager.getRawFileContent(SAMPLE).then((bytes: Uint8Array) => {
          if (this.channel === channel) {
            result.success(bytes);
          }
        }).catch(() => {
          if (this.channel === channel) {
            result.error('sample_unavailable', 'OCR sample unavailable', null);
          }
        });
        return;
      case 'coreVersion':
      case 'recognizeImage':
      case 'recognizeSample':
        if (!canIUse('SystemCapability.AI.OCR.TextRecognition')) {
          result.error('core_unavailable', ENGINE + ' unavailable on this device', null);
        } else if (call.method === 'coreVersion') {
          result.success(ENGINE);
        } else if (this.active) {
          result.error('busy', 'OCR already running', null);
        } else {
          this.run(call, result, channel, context);
        }
        return;
      default:
        result.notImplemented();
    }
  }

  private async run(call: MethodCall, result: MethodResult, channel: MethodChannel, context: common.Context): Promise<void> {
    const job = new Recognition();
    this.active = job;
    let reply: Map<string, Object> | undefined;
    try {
      const sample = call.method === 'recognizeSample';
      job.errorCode = sample ? 'sample_unavailable' : 'invalid_image';
      const data: Object | null = sample ? await context.resourceManager.getRawFileContent(SAMPLE) :
        call.argument('bytes') as Object | null;
      if (!(data instanceof Uint8Array) || !data.length) {
        throw new Error('No image data');
      }
      job.errorCode = 'invalid_image';
      reply = await recognize(data, job);
    } catch {
      // 仅回传阶段错误码，避免记录图像或识别文本。
    } finally {
      this.active = undefined;
    }
    if (channel !== this.channel) {
      return;
    }
    if (job.cancelled) {
      result.error('cancelled', 'Recognition cancelled', null);
    } else if (!reply) {
      result.error(job.errorCode, ENGINE + ' failed: ' + job.errorCode, null);
    } else {
      result.success(reply);
    }
  }
}
