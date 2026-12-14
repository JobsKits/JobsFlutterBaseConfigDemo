//
//  AppDelegate.swift
//  Runner
//
//  Created by Jobs on 2026年10月21日，星期三.
//

import Flutter
import jobs_platform_lab
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static let appLaunchHandler = AppLaunchSceneHandler()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    JobsPlatformLabPlugin.registerSecondaryEngine = { engine in
      Self.registerPlugins(in: engine)
    }
    configureUmengApm()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    Self.registerPlugins(in: engineBridge.pluginRegistry)
    JobsNativeChannelBridge.register(with: engineBridge.pluginRegistry)
  }

  private static func registerPlugins(in registry: FlutterPluginRegistry) {
    JobsNativeCallBridge.register(with: registry)
    GeneratedPluginRegistrant.register(with: registry)
    DemoCoreDataChannel.register(in: registry)
    registry.registrar(forPlugin: "JobsAppLaunchSceneHandler")?
      .addSceneDelegate(appLaunchHandler)
  }

  private func configureUmengApm() {
    // 此处只设置采集范围，正式初始化由 Flutter 页面的同意操作触发。
    let config = UMAPMConfig.default()
    config.crashAndBlockMonitorEnable = true
    config.launchMonitorEnable = false
    config.memMonitorEnable = false
    config.oomMonitorEnable = false
    config.networkEnable = false
    config.javaScriptBridgeEnable = false
    config.pageMonitorEnable = false
    config.logCollectEnable = false
    UMCrashConfigure.setAPMConfig(config)
  }
}

private final class AppLaunchSceneHandler: NSObject, FlutterSceneLifeCycleDelegate {
  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options: UIScene.ConnectionOptions?
  ) -> Bool {
    handlesLaunch(options?.urlContexts ?? [])
  }

  func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) -> Bool {
    handlesLaunch(contexts)
  }

  private func handlesLaunch(_ contexts: Set<UIOpenURLContext>) -> Bool {
    // 只接管跨 App 唤起，既有 Widget URL 继续交给 Flutter 路由。
    !contexts.isEmpty && contexts.allSatisfy { context in
      context.url.scheme?.lowercased() == "jobsflutterdemo" &&
        context.url.host?.lowercased() == "launch"
    }
  }
}
