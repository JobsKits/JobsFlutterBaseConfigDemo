import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { MethodCall } from '@ohos/flutter_ohos';

export type LabData = Map<string, Object>;
export type Emit = (topic: string, data: LabData) => void;

// StandardMessageCodec 在鸿蒙侧使用 Map 编解码 Dart Map。
export function data(...entries: [string, Object][]): LabData {
  return new Map<string, Object>(entries);
}

export function text(call: MethodCall, key: string): string {
  const value = call.argument(key) as string | undefined;
  return typeof value === 'string' ? value : '';
}

export function limit(call: MethodCall, key: string, fallback: number, min: number, max: number): number {
  const value = call.argument(key) as number | undefined;
  return typeof value === 'number' && Number.isFinite(value) ? Math.min(max, Math.max(min, value)) : fallback;
}

export async function authorize(context: common.UIAbilityContext, permission: Permissions): Promise<void> {
  const manager = abilityAccessCtrl.createAtManager();
  if (manager.checkAccessTokenSync(context.applicationInfo.accessTokenId, permission) ===
    abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
    return;
  }
  const reply = await manager.requestPermissionsFromUser(context, [permission]);
  if (reply.authResults[0] !== abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
    throw new Error('权限未授予，请在系统设置中检查 ' + permission);
  }
}
