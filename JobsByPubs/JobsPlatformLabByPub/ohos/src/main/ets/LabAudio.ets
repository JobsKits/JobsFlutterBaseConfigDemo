import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { fileIo as fs } from '@kit.CoreFileKit';
import { media } from '@kit.MediaKit';
import { MethodCall } from '@ohos/flutter_ohos';
import { authorize, data, Emit, LabData, limit, text } from './LabChannel';

// 录音和回放均持有自己的 fd，直到对应媒体实例释放。
export default class LabAudio {
  private emit: Emit;
  private folder: string;
  private recorder?: media.AVRecorder;
  private output?: fs.File;
  private activeName: string = '';
  private player?: media.AVPlayer;
  private input?: fs.File;
  private meter: number = -1;
  private deadline: number = -1;
  private detached: boolean = false;
  private generation: number = 0;
  private preparing: boolean = false;

  constructor(context: common.UIAbilityContext, emit: Emit) {
    this.emit = emit;
    this.folder = context.filesDir + '/JobsPlatformLabRecordings';
  }

  async handle(context: common.UIAbilityContext, call: MethodCall): Promise<Object | undefined> {
    if (!fs.accessSync(this.folder)) fs.mkdirSync(this.folder);
    const name = text(call, 'name');
    switch (call.method) {
      case 'audio.status': return data(['recording', !!this.recorder], ['name', this.activeName]);
      case 'audio.permission':
        await authorize(context, 'ohos.permission.MICROPHONE');
        return true;
      case 'audio.start': return this.start(context, limit(call, 'maxSeconds', 0, 0, 3600));
      case 'audio.cancel':
        await this.stop(true);
        return true;
      case 'audio.stop': return this.stop(false);
      case 'audio.pause':
      case 'audio.resume':
        if (!this.recorder) throw new Error('当前没有录音');
        if (call.method === 'audio.pause') await this.recorder.pause();
        else await this.recorder.resume();
        return true;
      case 'audio.list':
        return fs.listFileSync(this.folder).filter((file: string) =>
          this.valid(file) && file !== this.activeName).map((file: string) => {
          const stat = fs.statSync(this.folder + '/' + file);
          return data(['name', file], ['bytes', stat.size], ['created', stat.mtime]);
        });
      case 'audio.play':
      case 'audio.delete': {
        if (!this.valid(name) || name === this.activeName) throw new Error('录音名称无效或正在录音');
        const path = this.folder + '/' + name;
        if (!fs.lstatSync(path).isFile()) throw new Error('录音不存在');
        await this.stopPlayback();
        if (call.method === 'audio.delete') fs.unlinkSync(path);
        else await this.play(path);
        return true;
      }
      case 'audio.stopPlayback':
        await this.stopPlayback();
        return true;
      default: return undefined;
    }
  }

  private valid(name: string): boolean {
    return /^[a-f0-9-]{36}\.m4a$/i.test(name);
  }

  private async start(context: common.UIAbilityContext, seconds: number): Promise<LabData> {
    if (this.recorder || this.preparing) throw new Error('录音已启动或正在准备');
    this.preparing = true;
    const ticket = ++this.generation;
    const name = util.generateRandomUUID() + '.m4a';
    const path = this.folder + '/' + name;
    let recorder: media.AVRecorder | undefined = undefined;
    let file: fs.File | undefined = undefined;
    try {
      await authorize(context, 'ohos.permission.MICROPHONE');
      if (this.detached || ticket !== this.generation) throw new Error('已取消录音');
      await this.stopPlayback();
      recorder = await media.createAVRecorder();
      recorder.on('error', (error: Error) => {
        if (this.generation !== ticket) return;
        this.emit('audio', data(['event', 'error'], ['error', error.message]));
        this.stop(true).catch(() => {});
      });
      file = fs.openSync(path, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE);
      const config: media.AVRecorderConfig = {
        audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC,
        profile: { audioBitrate: 96000, audioChannels: 1, audioCodec: media.CodecMimeType.AUDIO_AAC,
          audioSampleRate: 44100, fileFormat: media.ContainerFormatType.CFT_MPEG_4A },
        url: 'fd://' + file.fd
      };
      await recorder.prepare(config);
      if (this.detached || ticket !== this.generation) throw new Error('已取消录音');
      await recorder.start();
      if (this.detached || ticket !== this.generation) throw new Error('已取消录音');
      this.output = file;
      this.recorder = recorder;
      this.activeName = name;
      this.meter = setInterval(() => {
        this.recorder?.getAudioCapturerMaxAmplitude().then((power: number) => {
          if (this.recorder && ticket === this.generation) {
            this.emit('audio', data(['event', 'meter'], ['recording', true], ['power', power]));
          }
        }).catch(() => {});
      }, 200);
      if (seconds > 0) {
        this.deadline = setTimeout(() => {
          this.stop(false).catch((error: Error) => this.emit('audio', data(['event', 'error'], ['error', error.message])));
        }, seconds * 1000);
      }
      return data(['name', name]);
    } catch (error) {
      if (recorder) await recorder.release().catch(() => {});
      if (file) {
        fs.closeSync(file);
        if (fs.accessSync(path)) fs.unlinkSync(path);
      }
      throw error as Error;
    } finally {
      this.preparing = false;
    }
  }

  private async stop(cancel: boolean): Promise<LabData> {
    ++this.generation;
    clearTimeout(this.deadline);
    clearInterval(this.meter);
    const recorder = this.recorder;
    const output = this.output;
    const name = this.activeName;
    if (!recorder || !output) return data(['name', '']);
    this.recorder = undefined;
    this.output = undefined;
    this.activeName = '';
    let saved = false;
    try {
      await recorder.stop();
      saved = !cancel && fs.statSync(output.fd).size > 0;
    } finally {
      await recorder.release().catch(() => {});
      fs.closeSync(output);
      if (!saved && fs.accessSync(this.folder + '/' + name)) fs.unlinkSync(this.folder + '/' + name);
      this.emit('audio', data(['event', 'finished'], ['saved', saved], ['name', name]));
    }
    return data(['name', name], ['saved', saved]);
  }

  private async play(path: string): Promise<void> {
    const player = await media.createAVPlayer();
    if (this.detached || this.player) {
      await player.release();
      throw new Error('播放请求已失效');
    }
    this.player = player;
    try {
      const input = fs.openSync(path, fs.OpenMode.READ_ONLY);
      this.input = input;
      await new Promise<void>((resolve, reject) => {
        const timer = setTimeout(() => reject(new Error('回放启动超时')), 10000);
        player.on('error', (error: Error) => {
          clearTimeout(timer);
          reject(error);
          if (this.player === player) {
            this.emit('audio', data(['event', 'error'], ['error', error.message]));
            this.stopPlayback().catch(() => {});
          }
        });
        player.on('stateChange', (state: media.AVPlayerState) => {
          if (state === 'initialized') player.prepare().catch(reject);
          if (state === 'prepared') player.play().catch(reject);
          if (state === 'playing') {
            clearTimeout(timer);
            resolve();
          }
          if (state === 'completed' && this.player === player) this.stopPlayback().catch(() => {});
          if (state === 'released') {
            clearTimeout(timer);
            reject(new Error('回放已终止'));
          }
        });
        player.fdSrc = { fd: input.fd };
      });
    } catch (error) {
      if (this.player === player) await this.stopPlayback();
      throw error as Error;
    }
  }

  private async stopPlayback(): Promise<void> {
    const player = this.player;
    const input = this.input;
    this.player = undefined;
    this.input = undefined;
    try {
      if (player) await player.release();
    } finally {
      if (input) fs.closeSync(input);
    }
  }

  dispose(): void {
    this.detached = true;
    this.stop(true).catch(() => {});
    this.stopPlayback().catch(() => {});
  }
}
