import { sensor } from '@kit.SensorServiceKit';
import { data, Emit } from './LabChannel';

export default class LabMotion {
  private emit: Emit;
  private kind: string = '';
  private shaking: boolean = false;
  private lastShake: number = 0;

  constructor(emit: Emit) {
    this.emit = emit;
  }

  private acceleration = (v: sensor.AccelerometerResponse): void => {
    this.emit('motion', data(['kind', 'accelerometer'], ['x', v.x], ['y', v.y], ['z', v.z]));
  };
  private gyroscope = (v: sensor.GyroscopeResponse): void => {
    this.emit('motion', data(['kind', 'gyroscope'], ['x', v.x], ['y', v.y], ['z', v.z]));
  };
  private magnetic = (v: sensor.MagneticFieldResponse): void => {
    this.emit('motion', data(['kind', 'magnetometer'], ['x', v.x], ['y', v.y], ['z', v.z]));
  };
  private orientation = (v: sensor.OrientationResponse): void => {
    const radians = Math.PI / 180;
    this.emit('motion', data(['kind', 'device'], ['yaw', v.alpha * radians], ['pitch', v.beta * radians], ['roll', v.gamma * radians]));
  };
  private shake = (v: sensor.AccelerometerResponse): void => {
    const now = Date.now();
    if (Math.hypot(v.x, v.y, v.z) > 2.2 * 9.80665 && now - this.lastShake > 1000) {
      this.lastShake = now;
      this.emit('shake', data(['event', 'shake']));
    }
  };

  start(kind: string): void {
    this.stop();
    const options: sensor.Options = { interval: 100000000 };
    switch (kind) {
      case 'device': sensor.on(sensor.SensorId.ORIENTATION, this.orientation, options); break;
      case 'accelerometer': sensor.on(sensor.SensorId.ACCELEROMETER, this.acceleration, options); break;
      case 'gyroscope': sensor.on(sensor.SensorId.GYROSCOPE, this.gyroscope, options); break;
      case 'magnetometer': sensor.on(sensor.SensorId.MAGNETIC_FIELD, this.magnetic, options); break;
      default: throw new Error('未知传感器 ' + kind);
    }
    this.kind = kind;
  }

  stop(): void {
    switch (this.kind) {
      case 'device': sensor.off(sensor.SensorId.ORIENTATION, this.orientation); break;
      case 'accelerometer': sensor.off(sensor.SensorId.ACCELEROMETER, this.acceleration); break;
      case 'gyroscope': sensor.off(sensor.SensorId.GYROSCOPE, this.gyroscope); break;
      case 'magnetometer': sensor.off(sensor.SensorId.MAGNETIC_FIELD, this.magnetic); break;
    }
    this.kind = '';
  }

  watchShake(enabled: boolean): void {
    if (this.shaking === enabled) return;
    if (enabled) {
      sensor.on(sensor.SensorId.ACCELEROMETER, this.shake, { interval: 50000000 });
    } else {
      sensor.off(sensor.SensorId.ACCELEROMETER, this.shake);
    }
    this.shaking = enabled;
  }
}
