//
//  JobsNativeChannelBridge.swift
//  Runner
//
//  Created by Jobs on 2026年12月10日，星期四.
//

import Flutter
import UIKit

enum JobsNativeChannelBridge {
    static func register(with registry: FlutterPluginRegistry) {
        guard let registrar = registry.registrar(forPlugin: "JobsNativeChannelBridge") else {
            return
        }
        JobsNativeChannelSession().register(messenger: registrar.messenger())
    }
}

private enum JobsNativeChannelKind: String {
    case basic
    case event
    case method

    var title: String {
        switch self {
        case .basic:
            return "BasicMessageChannel"
        case .event:
            return "EventChannel"
        case .method:
            return "MethodChannel"
        }
    }
}

private enum JobsNativeChannelScenario: String {
    case nativePage
    case flutterPage
    case embedded
}

private enum JobsNativeChannelPath {
    static let root = "com.jobs.demo/native_channels/root"
    static let hosted = "com.jobs.demo/native_channels/hosted"
}

private enum JobsNativeChannelColors {
    static let action = UIColor { traits in
        if traits.userInterfaceStyle == .dark {
            return UIColor(red: 0.48, green: 0.74, blue: 1, alpha: 1)
        }
        return UIColor(red: 0, green: 0.34, blue: 0.64, alpha: 1)
    }
}

private struct JobsNativeChannelRequest {
    let scenario: JobsNativeChannelScenario
    let text: String
    let locale: String
    let theme: String

    init?(_ values: [String: Any]) {
        guard let rawScenario = values["scenario"] as? String,
              let scenario = JobsNativeChannelScenario(rawValue: rawScenario),
              let text = values["text"] as? String,
              text.utf8.count <= 4_096 else {
            return nil
        }
        self.scenario = scenario
        self.text = text
        locale = values["locale"] as? String ?? "zh"
        theme = values["theme"] as? String ?? "system"
    }

    func label(_ chinese: String, _ english: String) -> String {
        return locale.hasPrefix("zh") ? chinese : english
    }

    func route(for kind: JobsNativeChannelKind) -> String? {
        var route = URLComponents()
        route.path = "/jobs-native-channel/\(kind.rawValue)/\(scenario.rawValue)"
        route.queryItems = [
            URLQueryItem(name: "locale", value: locale),
            URLQueryItem(name: "theme", value: theme)
        ]
        return route.string
    }

    var interfaceStyle: UIUserInterfaceStyle {
        switch theme {
        case "light":
            return .light
        case "dark":
            return .dark
        default:
            return .unspecified
        }
    }
}

private final class JobsNativeChannelEvents: NSObject, FlutterStreamHandler {
    var initialValue: (() -> [String: Any])?
    private var send: FlutterEventSink?

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        send = events
        if let value = initialValue?() {
            events(value)
        }
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        send = nil
        return nil
    }

    func emit(_ value: [String: Any]) {
        send?(value)
    }
}

private final class JobsNativeChannelSession {
    private let events = JobsNativeChannelEvents()
    private weak var activeHost: JobsNativeChannelHost?

    func register(messenger: FlutterBinaryMessenger) {
        let path = JobsNativeChannelPath.root
        FlutterEventChannel(name: "\(path)/event", binaryMessenger: messenger).setStreamHandler(events)

        FlutterBasicMessageChannel(name: "\(path)/basic", binaryMessenger: messenger).setMessageHandler { [self] message, reply in
            guard let values = message as? [String: Any], values["action"] as? String == "open" else {
                reply(["error": "invalid_action"])
                return
            }
            open(.basic, values: values) { reply($0) }
        }

        registerMethod(.event, name: "\(path)/event_control", messenger: messenger)
        registerMethod(.method, name: "\(path)/method", messenger: messenger)
    }

    private func registerMethod(
        _ kind: JobsNativeChannelKind,
        name: String,
        messenger: FlutterBinaryMessenger
    ) {
        FlutterMethodChannel(name: name, binaryMessenger: messenger).setMethodCallHandler { [self] call, reply in
            guard call.method == "open" else {
                reply(FlutterMethodNotImplemented)
                return
            }
            open(kind, values: call.arguments as? [String: Any]) { answer in
                if let error = answer["error"] as? String {
                    reply(FlutterError(code: error, message: nil, details: nil))
                } else {
                    reply(answer)
                }
            }
        }
    }

    private func open(
        _ kind: JobsNativeChannelKind,
        values: [String: Any]?,
        reply: @escaping ([String: Any]) -> Void
    ) {
        guard let values, let request = JobsNativeChannelRequest(values) else {
            reply(["error": "invalid_arguments"])
            return
        }
        guard activeHost == nil,
              let root = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .filter({ $0.activationState == .foregroundActive })
                .flatMap(\.windows)
                .first(where: \.isKeyWindow)?
                .rootViewController else {
            reply(["error": "native_host_unavailable"])
            return
        }

        var presenter = root
        while let presented = presenter.presentedViewController, !presented.isBeingDismissed {
            presenter = presented
        }
        let host = JobsNativeChannelHost(
            request: request,
            kind: kind,
            emit: { [weak events] data in
                if kind == .event {
                    events?.emit(data)
                }
            },
            reply: reply
        )
        activeHost = host
        let navigation = UINavigationController(rootViewController: host)
        navigation.modalPresentationStyle = .fullScreen
        navigation.overrideUserInterfaceStyle = request.interfaceStyle
        navigation.view.tintColor = JobsNativeChannelColors.action
        presenter.present(navigation, animated: true)
    }
}

private final class JobsNativeChannelHost: UIViewController, UINavigationControllerDelegate {
    private let request: JobsNativeChannelRequest
    private let kind: JobsNativeChannelKind
    private let emit: ([String: Any]) -> Void
    private var reply: (([String: Any]) -> Void)?
    private var engine: FlutterEngine?
    private var flutter: FlutterViewController?
    private var basic: FlutterBasicMessageChannel?
    private var method: FlutterMethodChannel?
    private var event: FlutterEventChannel?
    private let stream = JobsNativeChannelEvents()
    private var nativeCount = 0
    private var hasAppeared = false
    private lazy var nativeValue = request.text

    private let stack = UIStackView()
    private let embeddedSlot = UIView()
    private lazy var nativeStatus = makeLabel("", style: .body)
    private lazy var flutterStatus = makeLabel(
        request.label("等待 Flutter 回传", "Waiting for Flutter response"),
        style: .body
    )

    init(
        request: JobsNativeChannelRequest,
        kind: JobsNativeChannelKind,
        emit: @escaping ([String: Any]) -> Void,
        reply: @escaping ([String: Any]) -> Void
    ) {
        self.request = request
        self.kind = kind
        self.emit = emit
        self.reply = reply
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureNavigation()
        buildContent()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !hasAppeared else {
            return
        }
        hasAppeared = true
        emit(nativePayload)
        if request.scenario == .embedded {
            openFlutter()
        }
    }

    func navigationController(
        _ navigationController: UINavigationController,
        didShow viewController: UIViewController,
        animated: Bool
    ) {
        if request.scenario == .flutterPage, viewController === self, flutter?.parent == nil {
            releaseFlutter()
        }
    }

    private func configureNavigation() {
        title = kind.title
        navigationController?.delegate = self
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: request.label("完成", "Done"),
            style: .plain,
            target: self,
            action: #selector(closeHost)
        )
        navigationItem.rightBarButtonItem?.accessibilityIdentifier = "native-channel-done"
    }

    private func buildContent() {
        view.backgroundColor = .systemGroupedBackground
        let scroll = UIScrollView()
        stack.axis = .vertical
        stack.spacing = 16
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -20),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -40)
        ])

        stack.addArrangedSubview(makeLabel(request.label("iOS 原生页面", "Native iOS screen"), style: .title2))
        nativeStatus.text = "\(request.label("来自 Flutter 的参数", "Input from Flutter"))\n\(request.text)"
        stack.addArrangedSubview(nativeStatus)
        stack.addArrangedSubview(makeButton(
            request.label("发送原生数据", "Send native data"),
            id: "native-channel-update"
        ) { [weak self] in
            self?.sendNativeUpdate()
        })

        switch request.scenario {
        case .nativePage:
            break
        case .flutterPage:
            stack.addArrangedSubview(makeButton(
                request.label("推入整页 Flutter", "Push full Flutter screen"),
                id: "native-channel-push"
            ) { [weak self] in
                self?.openFlutter()
            })
            stack.addArrangedSubview(flutterStatus)
        case .embedded:
            embeddedSlot.layer.cornerRadius = 14
            embeddedSlot.clipsToBounds = true
            embeddedSlot.heightAnchor.constraint(greaterThanOrEqualToConstant: 230).isActive = true
            stack.addArrangedSubview(embeddedSlot)
            stack.addArrangedSubview(flutterStatus)
        }
    }

    private func makeLabel(_ text: String, style: UIFont.TextStyle) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = .label
        label.numberOfLines = 0
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        return label
    }

    private func makeButton(_ title: String, id: String, action: @escaping () -> Void) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.accessibilityIdentifier = id
        button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        button.titleLabel?.numberOfLines = 0
        button.contentHorizontalAlignment = .leading
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        button.addAction(UIAction { _ in action() }, for: .touchUpInside)
        return button
    }

    private var nativePayload: [String: Any] {
        return ["value": nativeValue, "sequence": nativeCount, "scenario": request.scenario.rawValue]
    }

    @objc private func sendNativeUpdate() {
        nativeCount += 1
        nativeValue = "\(request.label("来自 iOS 原生", "From native iOS")) · \(nativeCount)"
        nativeStatus.text = nativeValue
        let payload = nativePayload
        emit(payload)
        basic?.sendMessage(payload)
        if kind == .method {
            method?.invokeMethod("nativeUpdate", arguments: payload)
        }
        stream.emit(payload)
    }

    private func openFlutter() {
        guard engine == nil, let route = request.route(for: kind) else {
            return
        }
        let nextEngine = FlutterEngine(
            name: "jobs-native-channel-\(kind.rawValue)-\(UUID().uuidString)",
            project: nil,
            allowHeadlessExecution: false
        )
        guard nextEngine.run(withEntrypoint: nil, initialRoute: route) else {
            flutterStatus.text = request.label("Flutter 引擎启动失败", "Flutter engine failed to start")
            return
        }

        engine = nextEngine
        registerHostedChannels(nextEngine.binaryMessenger)
        let controller = FlutterViewController(engine: nextEngine, nibName: nil, bundle: nil)
        flutter = controller
        if request.scenario == .embedded {
            addChild(controller)
            let surface = controller.view!
            surface.translatesAutoresizingMaskIntoConstraints = false
            embeddedSlot.addSubview(surface)
            NSLayoutConstraint.activate([
                surface.topAnchor.constraint(equalTo: embeddedSlot.topAnchor),
                surface.leadingAnchor.constraint(equalTo: embeddedSlot.leadingAnchor),
                surface.trailingAnchor.constraint(equalTo: embeddedSlot.trailingAnchor),
                surface.bottomAnchor.constraint(equalTo: embeddedSlot.bottomAnchor)
            ])
            controller.didMove(toParent: self)
        } else {
            controller.title = "Flutter"
            controller.navigationItem.rightBarButtonItem = UIBarButtonItem(
                title: request.label("发送原生数据", "Send native data"),
                style: .plain,
                target: self,
                action: #selector(sendNativeUpdate)
            )
            controller.navigationItem.rightBarButtonItem?.accessibilityIdentifier = "native-channel-update"
            navigationController?.pushViewController(controller, animated: true)
        }
    }

    private func registerHostedChannels(_ messenger: FlutterBinaryMessenger) {
        let path = JobsNativeChannelPath.hosted
        if kind == .basic {
            let channel = FlutterBasicMessageChannel(name: "\(path)/basic", binaryMessenger: messenger)
            channel.setMessageHandler { [weak self] message, reply in
                guard let self, let values = message as? [String: Any], let action = values["action"] as? String else {
                    reply(["error": "invalid_arguments"])
                    return
                }
                reply(handleHosted(action, values: values))
            }
            basic = channel
            return
        }

        let suffix = kind == .event ? "event_control" : "method"
        let control = FlutterMethodChannel(name: "\(path)/\(suffix)", binaryMessenger: messenger)
        control.setMethodCallHandler { [weak self] call, reply in
            guard let self else {
                reply(FlutterError(code: "bridge_closed", message: nil, details: nil))
                return
            }
            reply(handleHosted(call.method, values: call.arguments as? [String: Any] ?? [:]))
        }
        method = control

        if kind == .event {
            let channel = FlutterEventChannel(name: "\(path)/event", binaryMessenger: messenger)
            stream.initialValue = { [weak self] in self?.nativePayload ?? [:] }
            channel.setStreamHandler(stream)
            event = channel
        }
    }

    private func handleHosted(_ action: String, values: [String: Any]) -> [String: Any] {
        switch action {
        case "load":
            return kind == .event ? ["ready": true] : nativePayload
        case "send":
            guard let value = values["value"] as? String else {
                return ["error": "invalid_value"]
            }
            flutterStatus.text = value
            return ["received": true]
        default:
            return ["error": "invalid_action"]
        }
    }

    @objc private func closeHost() {
        guard let callback = reply else {
            return
        }
        let payload = nativePayload
        reply = nil
        dismiss(animated: true) {
            self.releaseFlutter()
            callback(payload)
        }
    }

    private func releaseFlutter() {
        basic?.setMessageHandler(nil)
        method?.setMethodCallHandler(nil)
        event?.setStreamHandler(nil)
        _ = stream.onCancel(withArguments: nil)
        basic = nil
        method = nil
        event = nil

        if let controller = flutter, controller.parent === self {
            controller.willMove(toParent: nil)
            controller.view.removeFromSuperview()
            controller.removeFromParent()
        }
        flutter = nil
        engine?.destroyContext()
        engine = nil
    }
}
