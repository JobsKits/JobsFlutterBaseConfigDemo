import { access, ble, constant } from '@kit.ConnectivityKit';
import { MethodCall } from '@ohos/flutter_ohos';
import { data, Emit, LabData, limit, text } from './LabChannel';

class Peer {
  client: ble.GattClientDevice;
  services: ble.GattService[] = [];
  connected: boolean = false;
  mtu: number = 23;
  cancel?: (reason: Error) => void;
  mtuPending: boolean = false;

  constructor(id: string) {
    this.client = ble.createGattClientDevice(id);
  }

  close(): void {
    this.connected = false;
    this.cancel?.(new Error('蓝牙连接已取消'));
    try { this.client.disconnect(); } catch (_) {}
    try { this.client.close(); } catch (_) {}
  }
}

export default class LabBluetooth {
  private emit: Emit;
  private scanner?: ble.BleScanner;
  private scanTimer: number = -1;
  private discoveries: Map<string, ble.ScanResult> = new Map();
  private peers: Map<string, Peer> = new Map();
  private retries: Map<string, number> = new Map();
  private disposed: boolean = false;

  constructor(emit: Emit) {
    this.emit = emit;
  }

  private info(id: string): LabData {
    const found = this.discoveries.get(id);
    const info = data(['id', id], ['name', found?.deviceName ?? ''], ['state', this.peers.get(id)?.connected ? 2 : 0]);
    if (found) info.set('rssi', found.rssi);
    return info;
  }

  private async scan(call: MethodCall): Promise<boolean> {
    if (access.getState() !== access.BluetoothState.STATE_ON) throw new Error('蓝牙未打开');
    await this.stopScan();
    if (this.disposed) throw new Error('当前窗口已离开');
    const scanner = ble.createBleScanner();
    const name = text(call, 'name').trim().toLowerCase();
    const duplicates = call.argument('duplicates') === true;
    const services = call.argument('services') as string[] | undefined;
    const filters: ble.ScanFilter[] = [];
    services?.forEach((uuid: string) => filters.push({ serviceUuid: uuid }));
    if (filters.length === 0) filters.push({});
    this.discoveries.clear();
    this.scanner = scanner;
    scanner.on('BLEDeviceFind', (report: ble.ScanReport) => {
      if (this.scanner !== scanner) return;
      report.scanResult.forEach((found: ble.ScanResult) => {
        if (name && !found.deviceName.toLowerCase().includes(name)) return;
        const known = this.discoveries.has(found.deviceId);
        this.discoveries.set(found.deviceId, found);
        if (!known || duplicates) this.emit('ble', data(['event', 'discovered'], ['device', this.info(found.deviceId)]));
      });
    });
    try {
      await scanner.startScan(filters);
      if (this.scanner !== scanner) {
        await scanner.stopScan();
        throw new Error('扫描已取消');
      }
      this.scanTimer = setTimeout(() => {
        this.stopScan().catch((error: Error) => this.emit('ble', data(['error', error.message])));
      }, limit(call, 'seconds', 10, 1, 120) * 1000);
      return true;
    } catch (error) {
      if (this.scanner === scanner) this.scanner = undefined;
      scanner.off('BLEDeviceFind');
      throw error as Error;
    }
  }

  private async stopScan(): Promise<void> {
    clearTimeout(this.scanTimer);
    const scanner = this.scanner;
    if (!scanner) return;
    this.scanner = undefined;
    scanner.off('BLEDeviceFind');
    await scanner.stopScan();
    this.emit('ble', data(['event', 'scanStopped']));
  }

  private disconnect(id: string): void {
    const retry = this.retries.get(id);
    if (retry !== undefined) clearTimeout(retry);
    this.retries.delete(id);
    const peer = this.peers.get(id);
    this.peers.delete(id);
    peer?.close();
  }

  private async connect(id: string, retry: boolean): Promise<LabData> {
    if (!id) throw new Error('请选择蓝牙设备');
    const existing = this.peers.get(id);
    if (existing?.connected) return this.info(id);
    if (existing) throw new Error('蓝牙正在连接');
    this.disconnect(id);
    const peer = new Peer(id);
    this.peers.set(id, peer);
    try {
      await new Promise<void>((resolve, reject) => {
        const timer = setTimeout(() => reject(new Error('蓝牙连接超时')), 12000);
        peer.cancel = (reason: Error): void => {
          clearTimeout(timer);
          reject(reason);
        };
        peer.client.on('BLECharacteristicChange', (value: ble.BLECharacteristic) => {
          if (this.peers.get(id) === peer) this.emit('ble', this.value(id, value));
        });
        peer.client.on('BLEMtuChange', (mtu: number) => { peer.mtu = mtu; });
        peer.client.on('BLEConnectionStateChange', (change: ble.BLEConnectionChangeState) => {
          if (this.peers.get(id) !== peer) return;
          if (change.state === constant.ProfileConnectionState.STATE_CONNECTED) {
            clearTimeout(timer);
            peer.connected = true;
            peer.cancel = undefined;
            this.emit('ble', data(['event', 'connected'], ['device', this.info(id)]));
            resolve();
          } else if (change.state === constant.ProfileConnectionState.STATE_DISCONNECTED) {
            const reconnect = retry && peer.connected;
            this.disconnect(id);
            this.emit('ble', data(['event', 'disconnected'], ['device', this.info(id)]));
            // 仅异常掉线时重连一次，手动断开和离开宿主均撤销重试。
            if (reconnect && !this.disposed) {
              this.retries.set(id, setTimeout(() => {
                this.retries.delete(id);
                this.connect(id, false).catch((error: Error) => this.emit('ble', data(['id', id], ['error', error.message])));
              }, 1000));
            }
          }
        });
        peer.client.connect();
      });
      return this.info(id);
    } catch (error) {
      if (this.peers.get(id) === peer) this.disconnect(id);
      throw error as Error;
    }
  }

  private value(id: string, item: ble.BLECharacteristic): LabData {
    return data(['event', 'value'], ['id', id], ['service', item.serviceUuid],
      ['characteristic', item.characteristicUuid], ['bytes', Array.from(new Uint8Array(item.characteristicValue))], ['status', 0]);
  }

  private async requestMtu(peer: Peer, mtu: number): Promise<LabData> {
    if (peer.mtuPending) throw new Error('MTU 协商进行中');
    peer.mtuPending = true;
    let timer = -1;
    const changed = (size: number): void => {
      peer.mtu = size;
      done?.(data(['mtu', size], ['payload', size - 3]));
    };
    let done: ((value: LabData) => void) | undefined = undefined;
    try {
      return await new Promise<LabData>((resolve, reject) => {
        done = resolve;
        timer = setTimeout(() => reject(new Error('MTU 协商超时')), 8000);
        peer.client.on('BLEMtuChange', changed);
        peer.client.setBLEMtuSize(mtu);
      });
    } finally {
      clearTimeout(timer);
      peer.mtuPending = false;
      if (peer.connected) peer.client.off('BLEMtuChange', changed);
    }
  }

  async handle(call: MethodCall): Promise<Object | undefined> {
    if (this.disposed) throw new Error('当前窗口已离开');
    const id = text(call, 'id');
    switch (call.method) {
      case 'ble.state': return data(['state', access.getState()], ['scanning', !!this.scanner]);
      case 'ble.scan': return this.scan(call);
      case 'ble.stopScan':
        await this.stopScan();
        return true;
      case 'ble.devices': return Array.from(this.discoveries.keys()).map((key: string) => this.info(key));
      case 'ble.connect': return this.connect(id, call.argument('autoReconnect') === true);
      case 'ble.disconnect':
        this.disconnect(id);
        return true;
    }
    const peer = this.peers.get(id);
    if (!peer?.connected) throw new Error('蓝牙外设未连接');
    switch (call.method) {
      case 'ble.discover':
        peer.services = await peer.client.getServices();
        return peer.services.map((service: ble.GattService) => {
          const list = service.characteristics.map((c: ble.BLECharacteristic) =>
            data(['uuid', c.characteristicUuid], ['read', !!c.properties?.read], ['write', !!c.properties?.write],
              ['notify', !!c.properties?.notify], ['indicate', !!c.properties?.indicate]));
          return data(['uuid', service.serviceUuid], ['characteristics', list]);
        });
      case 'ble.rssi': {
        const rssi = await peer.client.getRssiValue();
        const result = this.info(id);
        result.set('rssi', rssi);
        this.emit('ble', data(['event', 'rssi'], ['device', result]));
        return rssi;
      }
      case 'ble.mtu': return data(['withResponse', peer.mtu - 3], ['withoutResponse', peer.mtu - 3]);
      case 'ble.requestMtu': return this.requestMtu(peer, Math.floor(limit(call, 'mtu', 185, 23, 517)));
    }
    if (!peer.services.length) peer.services = await peer.client.getServices();
    const service = peer.services.find((s: ble.GattService) => s.serviceUuid.toLowerCase() === text(call, 'service').toLowerCase());
    const item = service?.characteristics.find((c: ble.BLECharacteristic) =>
      c.characteristicUuid.toLowerCase() === text(call, 'characteristic').toLowerCase());
    if (!item) throw new Error('请先选择有效服务和特征');
    switch (call.method) {
      case 'ble.read': {
        const reply = this.value(id, await peer.client.readCharacteristicValue(item));
        this.emit('ble', reply);
        return reply;
      }
      case 'ble.write': {
        const bytes = call.argument('bytes') as number[];
        if (!bytes?.length || bytes.length > peer.mtu - 3 ||
          bytes.some((v: number) => !Number.isInteger(v) || v < 0 || v > 255)) throw new Error('字节或 ATT 长度无效');
        const payload = new ArrayBuffer(bytes.length);
        new Uint8Array(payload).set(bytes);
        item.characteristicValue = payload;
        const mode = call.argument('response') === false ? ble.GattWriteType.WRITE_NO_RESPONSE : ble.GattWriteType.WRITE;
        await peer.client.writeCharacteristicValue(item, mode);
        return data(['written', bytes.length]);
      }
      case 'ble.notify': {
        const enabled = call.argument('enabled') !== false;
        if (item.properties?.indicate && !item.properties.notify) {
          await peer.client.setCharacteristicChangeIndication(item, enabled);
        } else {
          await peer.client.setCharacteristicChangeNotification(item, enabled);
        }
        return true;
      }
      case 'ble.descriptorRead': {
        const descriptor = item.descriptors[0];
        if (!descriptor) throw new Error('该特征没有描述符');
        const reply = await peer.client.readDescriptorValue(descriptor);
        const result = data(['event', 'descriptor'], ['uuid', reply.descriptorUuid],
          ['bytes', Array.from(new Uint8Array(reply.descriptorValue))], ['status', 0]);
        this.emit('ble', result);
        return result;
      }
      default: return undefined;
    }
  }

  dispose(): void {
    this.disposed = true;
    this.stopScan().catch(() => {});
    this.retries.forEach((timer: number) => clearTimeout(timer));
    this.retries.clear();
    Array.from(this.peers.keys()).forEach((key: string) => this.disconnect(key));
    this.discoveries.clear();
  }
}
