//
//  JobsNativeCallBridge.swift
//  Runner
//
//  Created by Jobs on 2026年11月30日，星期一.
//

import Flutter
import UIKit

enum JobsNativeCallBridge {

    static func register(with registry: FlutterPluginRegistry) {
        guard let registrar = registry.registrar(forPlugin: "JobsNativeCallBridge") else {
            return
        }
        let channel = FlutterMethodChannel(name: "com.jobs.demo/flutter_calls_native",
                                           binaryMessenger: registrar.messenger())
        channel.setMethodCallHandler { call, result in
            guard call.method == "processText" else {
                result(FlutterMethodNotImplemented)
                return
            }
            guard let arguments = call.arguments as? [String: Any],
                  arguments["implementation"] as? String == "swift",
                  let text = arguments["text"] as? String,
                  text.utf8.count <= 4_096 else {
                result(FlutterError(code: "invalid_arguments",
                                    message: nil,
                                    details: nil))
                return
            }
            result([
                "language": "Swift",
                "system": "iOS \(UIDevice.current.systemVersion)",
                "uppercase": text.uppercased(),
                "utf8Bytes": text.utf8.count
            ])
        }
    }
}
