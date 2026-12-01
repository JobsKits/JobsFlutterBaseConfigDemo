import { FlutterAbility } from '@ohos/flutter_ohos';
import FlutterEngine from '@ohos/flutter_ohos/src/main/ets/embedding/engine/FlutterEngine';
import { GeneratedPluginRegistrant } from '../plugins/GeneratedPluginRegistrant';
import JobsNativeDemoPlugin from './JobsNativeDemoPlugin';

export default class EntryAbility extends FlutterAbility {
  configureFlutterEngine(engine: FlutterEngine): void {
    super.configureFlutterEngine(engine);
    GeneratedPluginRegistrant.registerWith(engine);
    this.addPlugin(new JobsNativeDemoPlugin(this.context));
  }
}
