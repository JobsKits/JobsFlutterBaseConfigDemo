import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { deviceInfo } from '@kit.BasicServicesKit';
import { FlutterPlugin, FlutterPluginBinding } from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/FlutterPlugin';
import MethodCall from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodCall';
import MethodChannel, { MethodResult } from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import JobsNativeDatabase from './JobsNativeDatabase';

export default class JobsNativeDemoPlugin implements FlutterPlugin {
  private textChannel?: MethodChannel;
  private databaseChannel?: MethodChannel;
  private readonly database: JobsNativeDatabase;
  private readonly encoder: util.TextEncoder = new util.TextEncoder();

  constructor(context: common.UIAbilityContext) {
    this.database = new JobsNativeDatabase(context);
  }

  getUniqueClassName(): string {
    return 'JobsNativeDemoPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    const messenger = binding.getBinaryMessenger();
    const text = new MethodChannel(messenger, 'com.jobs.demo/flutter_calls_native');
    text.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult): void => {
        this.processText(call, result);
      },
    });
    this.textChannel = text;

    const database = new MethodChannel(messenger, 'com.jobs.demo/native_database');
    database.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult): void => {
        this.database.handle(call, result);
      },
    });
    this.databaseChannel = database;
  }

  onDetachedFromEngine(_binding: FlutterPluginBinding): void {
    this.textChannel?.setMethodCallHandler(null);
    this.databaseChannel?.setMethodCallHandler(null);
    this.textChannel = undefined;
    this.databaseChannel = undefined;
  }

  private processText(call: MethodCall, result: MethodResult): void {
    if (call.method !== 'processText') {
      result.notImplemented();
      return;
    }
    const implementation = call.argument('implementation') as string | undefined;
    const text = call.argument('text') as string | undefined;
    if (implementation !== 'arkts' || typeof text !== 'string') {
      result.error('invalid_arguments', 'Invalid implementation or text', null);
      return;
    }
    const byteCount = this.encoder.encodeInto(text).length;
    if (byteCount > 4096) {
      result.error('invalid_arguments', 'Text exceeds 4096 UTF-8 bytes', null);
      return;
    }

    const reply = new Map<string, string | number>();
    reply.set('language', 'ArkTS');
    reply.set('system', deviceInfo.osFullName);
    reply.set('uppercase', text.toUpperCase());
    reply.set('utf8Bytes', byteCount);
    result.success(reply);
  }
}
