//
//  DemoCoreDataChannel.swift
//  Runner
//
//  Created by Jobs on 2026年11月30日，星期一.
//

import CoreData
import Flutter
import Foundation

final class DemoCoreDataChannel {

  private static let shared = DemoCoreDataChannel()
  private var container: NSPersistentContainer?

  static func register(in registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "DemoCoreDataChannel") else {
      return
    }
    FlutterMethodChannel(name: "com.jobs.demo/native_database",
                         binaryMessenger: registrar.messenger())
      .setMethodCallHandler { call, result in
        shared.handle(call,
                      result: result)
      }
  }

  private func context() throws -> NSManagedObjectContext {
    if let container {
      return container.viewContext
    }
    let entity = NSEntityDescription()
    entity.name = "DemoUser"
    entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
    entity.properties = [
      attribute("id", type: .stringAttributeType),
      attribute("name", type: .stringAttributeType),
      attribute("age", type: .integer32AttributeType),
      attribute("created", type: .dateAttributeType),
    ]
    let model = NSManagedObjectModel()
    model.entities = [entity]
    let store = NSPersistentContainer(name: "JobsFlutterCoreDataDemo",
                                      managedObjectModel: model)
    store.persistentStoreDescriptions.first?.shouldAddStoreAsynchronously = false
    var failure: Error?
    store.loadPersistentStores { _, error in
      failure = error
    }
    if let failure {
      throw failure
    }
    container = store
    return store.viewContext
  }

  private func attribute(_ name: String,
                         type: NSAttributeType) -> NSAttributeDescription {
    let attribute = NSAttributeDescription()
    attribute.name = name
    attribute.attributeType = type
    return attribute
  }

  private func handle(_ call: FlutterMethodCall,
                      result: @escaping FlutterResult) {
    let context: NSManagedObjectContext
    do {
      context = try self.context()
    } catch {
      result(FlutterError(code: "database_open_failed", message: error.localizedDescription, details: nil))
      return
    }
    let args = call.arguments as? [String: Any] ?? [:]
    do {
      switch call.method {
      /// 列出 Core Data 中的记录，按创建时间降序显示。
      case "list":
        let request = NSFetchRequest<NSManagedObject>(entityName: "DemoUser")
        request.sortDescriptors = [NSSortDescriptor(key: "created", ascending: false)]
        result(try context.fetch(request).compactMap { row -> [String: Any]? in
          guard let id = row.value(forKey: "id") as? String,
                let name = row.value(forKey: "name") as? String,
                let age = row.value(forKey: "age") as? NSNumber else {
            return nil
          }
          return ["id": id, "name": name, "age": age.intValue]
        })
      /// 插入新记录，或按主键更新选中的记录。
      case "add", "update":
        guard let rawName = args["name"] as? String,
              let age = args["age"] as? Int,
              (0...150).contains(age) else {
          throw DemoDatabaseError.invalidInput
        }
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
          throw DemoDatabaseError.invalidInput
        }
        let row: NSManagedObject
        if call.method == "add" {
          row = NSEntityDescription.insertNewObject(forEntityName: "DemoUser", into: context)
          row.setValue(UUID().uuidString, forKey: "id")
          row.setValue(Date(), forKey: "created")
        } else {
          row = try existingRecord(args["id"], in: context)
        }
        row.setValue(name, forKey: "name")
        row.setValue(NSNumber(value: age), forKey: "age")
        try context.save()
        result(nil)
      /// 删除选中记录并保存。
      case "delete":
        context.delete(try existingRecord(args["id"], in: context))
        try context.save()
        result(nil)
      /// 清除该演示的独立数据库内容。
      case "clear":
        let request = NSFetchRequest<NSManagedObject>(entityName: "DemoUser")
        for row in try context.fetch(request) {
          context.delete(row)
        }
        try context.save()
        result(nil)
      /// 交回 Flutter 的未实现分支。
      default:
        result(FlutterMethodNotImplemented)
      }
    } catch {
      context.rollback()
      result(FlutterError(code: "database_operation_failed", message: error.localizedDescription, details: nil))
    }
  }

  private func existingRecord(_ identifier: Any?,
                              in context: NSManagedObjectContext) throws -> NSManagedObject {
    guard let id = identifier as? String else {
      throw DemoDatabaseError.missingRecord
    }
    let request = NSFetchRequest<NSManagedObject>(entityName: "DemoUser")
    request.predicate = NSPredicate(format: "id == %@", id)
    request.fetchLimit = 1
    guard let record = try context.fetch(request).first else {
      throw DemoDatabaseError.missingRecord
    }
    return record
  }

  private enum DemoDatabaseError: LocalizedError {
    case invalidInput
    case missingRecord

    var errorDescription: String? {
      switch self {
      /// 提示姓名与年龄的有效范围。
      case .invalidInput:
        return "Name is required and age must be an integer from 0 to 150."
      /// 提示指定 ID 已经不存在。
      case .missingRecord:
        return "The selected record no longer exists."
      }
    }
  }
}
