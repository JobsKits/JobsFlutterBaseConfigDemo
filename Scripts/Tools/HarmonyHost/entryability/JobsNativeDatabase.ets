import { common } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import MethodCall from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodCall';
import { MethodResult } from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';

const table = 'users';
const schema = 'CREATE TABLE IF NOT EXISTS users (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, ' +
  'age INTEGER NOT NULL CHECK (age BETWEEN 0 AND 150))';

export default class JobsNativeDatabase {
  private readonly context: common.UIAbilityContext;
  private store?: Promise<relationalStore.RdbStore>;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  handle(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'list':
        this.list().then((rows) => result.success(rows)).catch((error: BusinessError) => this.fail(result, error));
        return;
      case 'clear':
        this.clear().then(() => result.success(null)).catch((error: BusinessError) => this.fail(result, error));
        return;
      case 'add':
      case 'update':
      case 'delete':
        this.mutate(call, result);
        return;
      default:
        result.notImplemented();
    }
  }

  private mutate(call: MethodCall, result: MethodResult): void {
    const id = call.argument('id') as string | undefined;
    const numericId = typeof id === 'string' && /^[1-9][0-9]*$/.test(id) ? Number(id) : 0;
    if (call.method !== 'add' && (!Number.isSafeInteger(numericId) || numericId < 1)) {
      result.error('invalid_arguments', 'Invalid record ID', null);
      return;
    }
    if (call.method === 'delete') {
      this.change(undefined, numericId)
        .then(() => result.success(null))
        .catch((error: BusinessError) => this.fail(result, error));
      return;
    }

    const nameArg = call.argument('name') as string | undefined;
    const age = call.argument('age') as number | undefined;
    const name = typeof nameArg === 'string' ? nameArg.trim() : '';
    if (name.length === 0 || typeof age !== 'number' || !Number.isInteger(age) || age < 0 || age > 150) {
      result.error('invalid_arguments', 'Invalid name or age', null);
      return;
    }
    const values: relationalStore.ValuesBucket = { name: name, age: age };
    this.change(values, call.method === 'update' ? numericId : undefined)
      .then(() => result.success(null))
      .catch((error: BusinessError) => this.fail(result, error));
  }

  private open(): Promise<relationalStore.RdbStore> {
    if (!this.store) {
      const config: relationalStore.StoreConfig = {
        name: 'jobs_flutter_native_demo.db',
        securityLevel: relationalStore.SecurityLevel.S1,
      };
      this.store = relationalStore.getRdbStore(this.context, config)
        .then(async (store) => {
          await store.executeSql(schema);
          return store;
        })
        .catch((error: BusinessError) => {
          this.store = undefined;
          throw new Error(error.message);
        });
    }
    return this.store;
  }

  private async list(): Promise<Array<Map<string, string | number>>> {
    const store = await this.open();
    const predicates = new relationalStore.RdbPredicates(table).orderByAsc('id');
    const cursor = await store.query(predicates, ['id', 'name', 'age']);
    const rows: Array<Map<string, string | number>> = [];
    try {
      const idColumn = cursor.getColumnIndex('id');
      const nameColumn = cursor.getColumnIndex('name');
      const ageColumn = cursor.getColumnIndex('age');
      while (cursor.goToNextRow()) {
        const row = new Map<string, string | number>();
        row.set('id', cursor.getLong(idColumn).toString());
        row.set('name', cursor.getString(nameColumn));
        row.set('age', cursor.getLong(ageColumn));
        rows.push(row);
      }
      return rows;
    } finally {
      cursor.close();
    }
  }

  private async change(values?: relationalStore.ValuesBucket, id?: number): Promise<void> {
    const store = await this.open();
    if (id === undefined && values !== undefined) {
      await store.insert(table, values);
      return;
    }
    if (id === undefined) return;
    const match = new relationalStore.RdbPredicates(table).equalTo('id', id);
    const count = values === undefined ? await store.delete(match) : await store.update(values, match);
    if (count !== 1) {
      throw new Error('Record no longer exists');
    }
  }

  private async clear(): Promise<void> {
    const store = await this.open();
    await store.delete(new relationalStore.RdbPredicates(table));
  }

  private fail(result: MethodResult, error: BusinessError): void {
    result.error('native_database', error.message, null);
  }
}
