import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { fileIo as fs, picker } from '@kit.CoreFileKit';
import { image } from '@kit.ImageKit';
import { pdfService } from '@kit.PDFKit';
import { MethodCall } from '@ohos/flutter_ohos';
import { data, LabData, limit, text } from './LabChannel';

export default class LabPdf {
  private document?: pdfService.PdfDocument;
  private path: string = '';
  private generation: number = 0;

  // SDK 需要本地路径。只复制用户本轮选中的文件，绝不接受调用方指定的磁盘路径。
  async open(context: common.UIAbilityContext, call: MethodCall): Promise<LabData> {
    const ticket = ++this.generation;
    const path = context.cacheDir + '/jobs-pdf-' + util.generateRandomUUID() + '.pdf';
    const bytes = call.argument('bytes') as Uint8Array | undefined;
    const maxBytes = 64 * 1024 * 1024;
    let candidate: pdfService.PdfDocument | undefined = undefined;
    try {
      if (bytes) {
        if (!bytes.byteLength || bytes.byteLength > maxBytes) throw new Error('PDF 大小须在 1 字节至 64 MiB 之间');
        const file = fs.openSync(path, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
        try {
          const payload = new ArrayBuffer(bytes.byteLength);
          new Uint8Array(payload).set(bytes);
          if (await fs.write(file.fd, payload) !== payload.byteLength) throw new Error('PDF 缓存写入不完整');
        } finally {
          fs.closeSync(file);
        }
      } else {
        const options = new picker.DocumentSelectOptions();
        options.maxSelectNumber = 1;
        options.fileSuffixFilters = ['.pdf'];
        const selected = await new picker.DocumentViewPicker(context).select(options);
        if (!selected?.length || ticket !== this.generation) return data(['cancelled', true]);
        const source = await fs.open(selected[0], fs.OpenMode.READ_ONLY);
        try {
          const size = fs.statSync(source.fd).size;
          if (size <= 0 || size > maxBytes) throw new Error('PDF 大小须在 1 字节至 64 MiB 之间');
          await fs.copyFile(source.fd, path);
        } finally {
          fs.closeSync(source);
        }
      }
      if (ticket !== this.generation) return data(['cancelled', true]);
      candidate = new pdfService.PdfDocument();
      const status = candidate.loadDocument(path, text(call, 'password'));
      if (status === pdfService.ParseResult.PARSE_ERROR_PASSWORD) throw new Error('PDF 密码错误或缺少密码');
      if (status !== pdfService.ParseResult.PARSE_SUCCESS) throw new Error('PDF 打开失败，错误码 ' + status);
      const count = candidate.getPageCount();
      if (count < 1) throw new Error('文档没有可显示的页面');
      // 新文档确认可用后再释放旧文档，取消选择和密码错误均保留当前页。
      this.close();
      this.document = candidate;
      this.path = path;
      return data(['pages', count], ['cancelled', false]);
    } finally {
      if (this.path !== path) {
        try { candidate?.releaseDocument(); } finally {
          if (fs.accessSync(path)) fs.unlinkSync(path);
        }
      }
    }
  }

  async page(call: MethodCall): Promise<Uint8Array> {
    const document = this.document;
    if (!document) throw new Error('请先打开 PDF');
    const index = call.argument('index') as number;
    if (!Number.isInteger(index) || index < 0 || index >= document.getPageCount()) throw new Error('页码超出范围');
    const page = document.getPage(index);
    const matrix = new pdfService.PdfMatrix();
    let pixels: image.PixelMap;
    try {
      const aspect = page.getHeight() / page.getWidth();
      if (!Number.isFinite(aspect) || aspect <= 0) throw new Error('PDF 页面尺寸无效');
      matrix.width = Math.floor(limit(call, 'width', 1200, 1, 3072));
      matrix.height = Math.max(1, Math.round(matrix.width * aspect));
      if (matrix.height > 4096) throw new Error('PDF 页面过长，请减小渲染宽度');
      matrix.rotate = 0;
      matrix.x = 0;
      matrix.y = 0;
      pixels = page.getCustomPagePixelMap(matrix, false, true);
    } finally {
      page.release();
    }
    const packer = image.createImagePacker();
    try {
      const png = await packer.packToData(pixels, { format: 'image/png', quality: 100 });
      return new Uint8Array(png);
    } finally {
      await packer.release();
      await pixels.release();
    }
  }

  close(): void {
    ++this.generation;
    const document = this.document;
    const path = this.path;
    this.document = undefined;
    this.path = '';
    try {
      document?.releaseDocument();
    } finally {
      if (path && fs.accessSync(path)) fs.unlinkSync(path);
    }
  }
}
