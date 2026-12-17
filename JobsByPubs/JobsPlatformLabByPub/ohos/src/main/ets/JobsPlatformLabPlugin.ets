import { common } from '@kit.AbilityKit';
import { uniformTypeDescriptor } from '@kit.ArkData';
import { window } from '@kit.ArkUI';
import { deviceInfo, pasteboard } from '@kit.BasicServicesKit';
import { audio } from '@kit.AudioKit';
import { sensor } from '@kit.SensorServiceKit';
import { systemShare } from '@kit.ShareKit';
import { AbilityAware, AbilityPluginBinding, EventChannel, EventSink, FlutterPlugin, FlutterPluginBinding,
  MethodCall, MethodCallHandler, MethodChannel, MethodResult, StreamHandler } from '@ohos/flutter_ohos';
import { authorize, data, LabData, text } from './LabChannel';
import LabBluetooth from './LabBluetooth';
import LabAudio from './LabAudio';
import LabMotion from './LabMotion';
import LabPdf from './LabPdf';

export default class JobsPlatformLabPlugin implements FlutterPlugin, AbilityAware, MethodCallHandler, StreamHandler {
  private methods?: MethodChannel;
  private events?: EventChannel;
  private sink?: EventSink;
  private context?: common.UIAbilityContext;
  private screen?: window.Window;
  private resetPrivacy: boolean = false;
  private emit = (topic: string, value: LabData): void => {
    this.sink?.success(data(['topic', topic], ['time', Date.now() / 1000], ['data', value]));
  };
  private bluetooth?: LabBluetooth;
  private audioLab?: LabAudio;
  private pdf: LabPdf = new LabPdf();
  private motion: LabMotion = new LabMotion(this.emit);
  private screenshot = (): void => {
    this.emit('screen', data(['event', 'screenshot']));
  };

  getUniqueClassName(): string {
    return 'JobsPlatformLabPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.methods = new MethodChannel(binding.getBinaryMessenger(), 'jobs_platform_lab/methods');
    this.methods.setMethodCallHandler(this);
    this.events = new EventChannel(binding.getBinaryMessenger(), 'jobs_platform_lab/events');
    this.events.setStreamHandler(this);
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.onDetachedFromAbility();
    this.methods?.setMethodCallHandler(null);
    binding.getBinaryMessenger().setMessageHandler('jobs_platform_lab/events', null);
    this.methods = undefined;
    this.events = undefined;
    this.sink = undefined;
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.context = binding.getAbility().context;
    this.bluetooth = new LabBluetooth(this.emit);
    this.audioLab = new LabAudio(this.context, this.emit);
  }

  onDetachedFromAbility(): void {
    this.context = undefined;
    this.bluetooth?.dispose();
    this.bluetooth = undefined;
    this.audioLab?.dispose();
    this.audioLab = undefined;
    try { this.pdf.close(); } catch (_) {}
    try { this.motion.stop(); } catch (_) {}
    try { this.motion.watchShake(false); } catch (_) {}
    try { this.screen?.off('screenshot', this.screenshot); } catch (_) {}
    if (this.resetPrivacy) {
      this.screen?.setWindowPrivacyMode(false).catch(() => {});
    }
    this.screen = undefined;
    this.resetPrivacy = false;
  }

  onListen(_args: Object | null, events: EventSink): void {
    this.sink = events;
  }

  onCancel(_args: Object | null): void {
    this.sink = undefined;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    this.dispatch(call).then((value: Object | undefined) => {
      if (value === undefined) {
        result.error('unsupported', '当前鸿蒙宿主没有此能力：' + call.method, null);
      } else {
        result.success(value);
      }
    }).catch((error: Error) => {
      result.error('platform_lab', call.method + ' · ' + error.message, null);
    });
  }

  private capabilities(): LabData {
    let hasMotion = false;
    let hasMic = false;
    try {
      hasMotion = sensor.getSensorListSync().some((item: sensor.Sensor) => item.sensorId === sensor.SensorId.ORIENTATION);
    } catch (_) {}
    try {
      hasMic = audio.getAudioManager().getRoutingManager().getDevicesSync(audio.DeviceFlag.INPUT_DEVICES_FLAG).length > 0;
    } catch (_) {}
    return data(['platform', 'ohos'], ['arkit', false], ['multipleScenes', false],
      ['motion', hasMotion], ['recording', hasMic], ['ble', canIUse('SystemCapability.Communication.Bluetooth.Core')]);
  }

  private async screenStatus(context: common.UIAbilityContext, call: MethodCall): Promise<LabData> {
    const current = await window.getLastWindow(context);
    if (this.context !== context) throw new Error('窗口已离开');
    if (call.method === 'scenes.list') {
      return data(['id', current.getWindowProperties().id], ['state', current.isWindowShowing()]);
    }
    if (this.screen?.getWindowProperties().id !== current.getWindowProperties().id) {
      if (this.screen) {
        this.screen.off('screenshot', this.screenshot);
        if (this.resetPrivacy) await this.screen.setWindowPrivacyMode(false);
        this.resetPrivacy = false;
      }
      current.on('screenshot', this.screenshot);
      this.screen = current;
    }
    if (call.method === 'screen.protect') {
      const enabled = call.argument('enabled') === true;
      const previous = current.getWindowProperties().isPrivacyMode;
      // 页面销毁会发出关闭请求，保留宿主原本开启的隐私模式。
      if (enabled !== previous && (enabled || this.resetPrivacy)) {
        await current.setWindowPrivacyMode(enabled);
        this.resetPrivacy = enabled;
      }
    }
    return data(['screenshotBlocking', true], ['enabled', current.getWindowProperties().isPrivacyMode]);
  }

  private async dispatch(call: MethodCall): Promise<Object | undefined> {
    const context = this.context;
    if (!context) throw new Error('需要前台 UIAbility');
    if (call.method.startsWith('ble.')) {
      if (call.method !== 'ble.stopScan' && call.method !== 'ble.disconnect') {
        await authorize(context, 'ohos.permission.ACCESS_BLUETOOTH');
      }
      if (this.context !== context) throw new Error('窗口已离开');
      return this.bluetooth?.handle(call);
    }
    if (call.method.startsWith('audio.')) return this.audioLab?.handle(context, call);
    switch (call.method) {
      case 'capabilities': return this.capabilities();
      case 'pdf.open': return this.pdf.open(context, call);
      case 'pdf.page': return this.pdf.page(call);
      case 'pdf.close':
        this.pdf.close();
        return true;
      case 'motion.start':
        this.motion.start(text(call, 'kind') || 'device');
        return true;
      case 'motion.stop':
        this.motion.stop();
        return true;
      case 'shake.start':
      case 'shake.stop':
        this.motion.watchShake(call.method === 'shake.start');
        return true;
      case 'clipboard.write':
        await pasteboard.getSystemPasteboard().setData(pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text(call, 'text')));
        return true;
      case 'clipboard.read':
        await authorize(context, 'ohos.permission.READ_PASTEBOARD');
        return (await pasteboard.getSystemPasteboard().getData()).getPrimaryText() ?? '';
      case 'screen.protect':
      case 'screen.status':
        return this.screenStatus(context, call);
      case 'scenes.list':
        return [await this.screenStatus(context, call)];
      case 'device.risk': {
        const indicators: string[] = [];
        if (['debug', 'userdebug', 'eng'].includes(deviceInfo.buildType)) indicators.push(deviceInfo.buildType);
        return data(['indicators', indicators], ['riskDetected', indicators.length > 0], ['buildTags', deviceInfo.buildType]);
      }
      case 'url.open': {
        const target = text(call, 'url');
        if (!/^https?:\/\/[^\s/?#]+(?:[/?#][^\s]*)?$/i.test(target)) throw new Error('仅支持 HTTP(S) 网址');
        await context.openLink(target);
        return true;
      }
      case 'system.share': {
        const url = text(call, 'url').trim();
        if (url && !/^https?:\/\/[^\s/?#]+(?:[/?#][^\s]*)?$/i.test(url)) throw new Error('分享链接仅支持 HTTP(S)');
        const content = [text(call, 'text').trim(), url].filter((part: string) => part.length > 0).join('\n');
        if (!content) throw new Error('缺少分享文字或链接');
        const shared = new systemShare.SharedData({
          utd: uniformTypeDescriptor.UniformDataType.PLAIN_TEXT,
          content: content,
          title: text(call, 'title')
        });
        await new systemShare.ShareController(shared).show(context, {});
        return data(['presented', true]);
      }
      default: return undefined;
    }
  }
}
