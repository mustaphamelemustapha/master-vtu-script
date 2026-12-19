import Flutter
import SwiftUI
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()
    let channel = FlutterMethodChannel(
      name: "com.vtu.native_ios/swiftui",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "haptic":
        let style = (call.arguments as? [String: Any])?["style"] as? String ?? "light"
        DispatchQueue.main.async {
          switch style {
          case "success":
            UINotificationFeedbackGenerator().notificationOccurred(.success)
          case "error":
            UINotificationFeedbackGenerator().notificationOccurred(.error)
          case "heavy":
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
          case "medium":
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          default:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
          }
        }
        result(true)

      case "showSupportSheet":
        let args = call.arguments as? [String: Any] ?? [:]
        let appName = args["appName"] as? String ?? "VTU Support"
        let whatsapp = args["whatsapp"] as? String ?? ""
        let email = args["email"] as? String ?? ""
        let phone = args["phone"] as? String ?? ""
        DispatchQueue.main.async {
          let shown = self?.presentSwiftUISupportSheet(
            appName: appName,
            whatsapp: whatsapp,
            email: email,
            phone: phone
          ) ?? false
          result(shown)
        }

      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func activeViewController() -> UIViewController? {
    let sceneRoot = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first(where: { $0.isKeyWindow })?
      .rootViewController
    var top = sceneRoot ?? window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }

  private func presentSwiftUISupportSheet(
    appName: String,
    whatsapp: String,
    email: String,
    phone: String
  ) -> Bool {
    guard let root = activeViewController() else { return false }
    let view = NativeSupportSheetView(
      appName: appName,
      whatsapp: whatsapp,
      email: email,
      phone: phone,
      onDismiss: { [weak root] in
        root?.dismiss(animated: true)
      }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .pageSheet
    if #available(iOS 15.0, *), let sheet = hosting.sheetPresentationController {
      sheet.detents = [.medium(), .large()]
      sheet.prefersGrabberVisible = true
    }
    root.present(hosting, animated: true)
    return true
  }
}

private struct NativeSupportSheetView: View {
  let appName: String
  let whatsapp: String
  let email: String
  let phone: String
  let onDismiss: () -> Void

  var body: some View {
    NavigationView {
      List {
        Section {
          HStack(spacing: 14) {
            Image(systemName: "bubble.left.and.bubble.right.fill")
              .font(.system(size: 28))
              .foregroundColor(.green)
            VStack(alignment: .leading, spacing: 4) {
              Text("\(appName) Support")
                .font(.headline)
              Text("Fast assistance via WhatsApp, phone, or email")
                .font(.caption)
                .foregroundColor(.secondary)
            }
          }
          .padding(.vertical, 6)
        }

        Section("Contact Channels") {
          if !whatsapp.isEmpty {
            Button {
              let digits = whatsapp.filter { $0.isNumber }
              let normalized = digits.hasPrefix("0") ? "234" + digits.dropFirst() : digits
              if let url = URL(string: "https://wa.me/\(normalized)") {
                UIApplication.shared.open(url)
              }
            } label: {
              Label("Chat on WhatsApp", systemImage: "message.fill")
                .foregroundColor(.green)
            }
          }

          if !phone.isEmpty {
            Button {
              let digits = phone.filter { $0.isNumber || $0 == "+" }
              if let url = URL(string: "tel://\(digits)") {
                UIApplication.shared.open(url)
              }
            } label: {
              Label("Call \(phone)", systemImage: "phone.fill")
            }
          }

          if !email.isEmpty {
            Button {
              if let url = URL(string: "mailto:\(email)") {
                UIApplication.shared.open(url)
              }
            } label: {
              Label(email, systemImage: "envelope.fill")
            }
          }
        }
      }
      .navigationTitle("Help & Support")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Done", action: onDismiss)
        }
      }
    }
  }
}
