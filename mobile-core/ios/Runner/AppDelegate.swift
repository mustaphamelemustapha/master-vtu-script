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

      case "showFundWalletSheet":
        let args = call.arguments as? [String: Any] ?? [:]
        let appName = args["appName"] as? String ?? "VTU"
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        let accounts = args["accounts"] as? [[String: Any]] ?? []
        DispatchQueue.main.async {
          let shown = self?.presentSwiftUIFundWalletSheet(
            appName: appName,
            primaryHex: primaryHex,
            accounts: accounts
          ) ?? false
          result(shown)
        }

      case "showPurchaseConfirmSheet":
        let args = call.arguments as? [String: Any] ?? [:]
        let title = args["title"] as? String ?? "Confirm Purchase"
        let amount = args["amount"] as? String ?? ""
        let subtitle = args["subtitle"] as? String ?? ""
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        let rows = args["rows"] as? [[String: String]] ?? []
        let useBiometricLabel = args["biometricLabel"] as? String ?? ""
        DispatchQueue.main.async {
          self?.presentSwiftUIPurchaseConfirmSheet(
            title: title,
            amount: amount,
            subtitle: subtitle,
            primaryHex: primaryHex,
            rows: rows,
            biometricLabel: useBiometricLabel,
            completion: { confirmed in
              result(confirmed)
            }
          )
        }

      case "showStatePickerSheet":
        let args = call.arguments as? [String: Any] ?? [:]
        let states = args["states"] as? [String] ?? []
        let selected = args["selected"] as? String
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        DispatchQueue.main.async {
          self?.presentSwiftUIStatePickerSheet(
            states: states,
            selected: selected,
            primaryHex: primaryHex,
            completion: { picked in
              result(picked)
            }
          )
        }

      case "showSecuritySheet":
        let args = call.arguments as? [String: Any] ?? [:]
        let appLock = args["appLock"] as? Bool ?? false
        let txAuth = args["txAuth"] as? Bool ?? false
        let biometricLabel = args["biometricLabel"] as? String ?? "Face ID"
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        DispatchQueue.main.async {
          self?.presentSwiftUISecuritySheet(
            appLock: appLock,
            txAuth: txAuth,
            biometricLabel: biometricLabel,
            primaryHex: primaryHex,
            completion: { updated in
              result(updated)
            }
          )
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

  private func presentSwiftUIFundWalletSheet(
    appName: String,
    primaryHex: String,
    accounts: [[String: Any]]
  ) -> Bool {
    guard let root = activeViewController(), !accounts.isEmpty else { return false }
    let parsed: [NativeBankAccount] = accounts.compactMap { dict in
      let bank = (dict["bank_name"] as? String ?? "Bank").trimmingCharacters(in: .whitespacesAndNewlines)
      let num = (dict["account_number"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
      let name = (dict["account_name"] as? String ?? appName).trimmingCharacters(in: .whitespacesAndNewlines)
      guard !num.isEmpty else { return nil }
      return NativeBankAccount(bankName: bank, accountNumber: num, accountName: name)
    }
    guard !parsed.isEmpty else { return false }
    let view = NativeFundWalletSheetView(
      appName: appName,
      accent: Color(hexString: primaryHex),
      accounts: parsed,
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

  private func presentSwiftUIPurchaseConfirmSheet(
    title: String,
    amount: String,
    subtitle: String,
    primaryHex: String,
    rows: [[String: String]],
    biometricLabel: String,
    completion: @escaping (Bool) -> Void
  ) {
    guard let root = activeViewController() else {
      completion(false)
      return
    }
    var finished = false
    let finish: (Bool) -> Void = { [weak root] confirmed in
      guard !finished else { return }
      finished = true
      root?.dismiss(animated: true) {
        completion(confirmed)
      }
    }
    let parsedRows = rows.compactMap { row -> (String, String)? in
      guard let k = row["label"], let v = row["value"], !v.isEmpty else { return nil }
      return (k, v)
    }
    let view = NativePurchaseConfirmSheetView(
      title: title,
      amount: amount,
      subtitle: subtitle,
      accent: Color(hexString: primaryHex),
      rows: parsedRows,
      biometricLabel: biometricLabel,
      onConfirm: { finish(true) },
      onCancel: { finish(false) }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .pageSheet
    if #available(iOS 15.0, *), let sheet = hosting.sheetPresentationController {
      sheet.detents = [.medium(), .large()]
      sheet.prefersGrabberVisible = true
    }
    root.present(hosting, animated: true)
  }

  private func presentSwiftUIStatePickerSheet(
    states: [String],
    selected: String?,
    primaryHex: String,
    completion: @escaping (String?) -> Void
  ) {
    guard let root = activeViewController(), !states.isEmpty else {
      completion(nil)
      return
    }
    var finished = false
    let finish: (String?) -> Void = { [weak root] picked in
      guard !finished else { return }
      finished = true
      root?.dismiss(animated: true) {
        completion(picked)
      }
    }
    let view = NativeStatePickerSheetView(
      states: states,
      selected: selected,
      accent: Color(hexString: primaryHex),
      onSelect: { stateName in finish(stateName) },
      onCancel: { finish(nil) }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .pageSheet
    if #available(iOS 15.0, *), let sheet = hosting.sheetPresentationController {
      sheet.detents = [.medium(), .large()]
      sheet.prefersGrabberVisible = true
    }
    root.present(hosting, animated: true)
  }

  private func presentSwiftUISecuritySheet(
    appLock: Bool,
    txAuth: Bool,
    biometricLabel: String,
    primaryHex: String,
    completion: @escaping ([String: Bool]?) -> Void
  ) {
    guard let root = activeViewController() else {
      completion(nil)
      return
    }
    var finished = false
    let finish: ([String: Bool]?) -> Void = { [weak root] payload in
      guard !finished else { return }
      finished = true
      root?.dismiss(animated: true) {
        completion(payload)
      }
    }
    let view = NativeSecuritySheetView(
      initialAppLock: appLock,
      initialTxAuth: txAuth,
      biometricLabel: biometricLabel,
      accent: Color(hexString: primaryHex),
      onSave: { newAppLock, newTxAuth in
        finish(["appLock": newAppLock, "txAuth": newTxAuth])
      },
      onCancel: { finish(nil) }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .pageSheet
    if #available(iOS 15.0, *), let sheet = hosting.sheetPresentationController {
      sheet.detents = [.medium()]
      sheet.prefersGrabberVisible = true
    }
    root.present(hosting, animated: true)
  }
}

private struct NativeBankAccount: Identifiable {
  let id = UUID()
  let bankName: String
  let accountNumber: String
  let accountName: String
}

private extension Color {
  init(hexString: String) {
    let cleaned = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
    var int: UInt64 = 0
    Scanner(string: cleaned).scanHexInt64(&int)
    let r, g, b: UInt64
    if cleaned.count == 6 {
      (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
    } else {
      (r, g, b) = (11, 79, 210)
    }
    self.init(
      .sRGB,
      red: Double(r) / 255.0,
      green: Double(g) / 255.0,
      blue: Double(b) / 255.0,
      opacity: 1.0
    )
  }
}

private struct NativeFundWalletSheetView: View {
  let appName: String
  let accent: Color
  let accounts: [NativeBankAccount]
  let onDismiss: () -> Void
  @State private var copiedAccount: String?

  var body: some View {
    NavigationView {
      ScrollView {
        VStack(spacing: 16) {
          HStack(spacing: 14) {
            ZStack {
              RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(accent.opacity(0.14))
                .frame(width: 48, height: 48)
              Image(systemName: "building.columns.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(accent)
            }
            VStack(alignment: .leading, spacing: 3) {
              Text("Instant Bank Transfer")
                .font(.headline)
              Text("Transfer to any account below to fund your \(appName) wallet automatically.")
                .font(.caption)
                .foregroundColor(.secondary)
            }
            Spacer()
          }
          .padding(14)
          .background(Color(.secondarySystemGroupedBackground))
          .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

          ForEach(accounts) { acc in
            VStack(alignment: .leading, spacing: 12) {
              HStack {
                Text(acc.bankName.uppercased())
                  .font(.caption.weight(.bold))
                  .tracking(0.6)
                  .foregroundColor(accent)
                  .padding(.horizontal, 10)
                  .padding(.vertical, 4)
                  .background(accent.opacity(0.12))
                  .clipShape(Capsule())
                Spacer()
                Text("Zero-Fee Auto Credit")
                  .font(.caption2.weight(.semibold))
                  .foregroundColor(.green)
              }

              HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                  Text(acc.accountNumber)
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .tracking(1.0)
                  Text(acc.accountName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                Spacer()
                Button {
                  UIPasteboard.general.string = acc.accountNumber
                  UINotificationFeedbackGenerator().notificationOccurred(.success)
                  withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    copiedAccount = acc.accountNumber
                  }
                  DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    if copiedAccount == acc.accountNumber {
                      withAnimation { copiedAccount = nil }
                    }
                  }
                } label: {
                  HStack(spacing: 5) {
                    Image(systemName: copiedAccount == acc.accountNumber ? "checkmark.circle.fill" : "doc.on.doc.fill")
                    Text(copiedAccount == acc.accountNumber ? "Copied" : "Copy")
                      .font(.subheadline.weight(.bold))
                  }
                  .foregroundColor(.white)
                  .padding(.horizontal, 14)
                  .padding(.vertical, 9)
                  .background(copiedAccount == acc.accountNumber ? Color.green : accent)
                  .clipShape(Capsule())
                }
              }
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
              RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            )
          }
        }
        .padding(16)
      }
      .background(Color(.systemGroupedBackground).ignoresSafeArea())
      .navigationTitle("Add Money")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Done", action: onDismiss)
        }
      }
    }
  }
}

private struct NativePurchaseConfirmSheetView: View {
  let title: String
  let amount: String
  let subtitle: String
  let accent: Color
  let rows: [(String, String)]
  let biometricLabel: String
  let onConfirm: () -> Void
  let onCancel: () -> Void

  var body: some View {
    NavigationView {
      VStack(spacing: 18) {
        VStack(spacing: 6) {
          Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.secondary)
          Text(amount)
            .font(.system(size: 34, weight: .heavy, design: .rounded))
          if !subtitle.isEmpty {
            Text(subtitle)
              .font(.caption)
              .foregroundColor(.secondary)
          }
        }
        .padding(.top, 8)

        if !rows.isEmpty {
          VStack(spacing: 12) {
            ForEach(Array(rows.enumerated()), id: \.offset) { idx, item in
              HStack {
                Text(item.0)
                  .font(.subheadline)
                  .foregroundColor(.secondary)
                Spacer()
                Text(item.1)
                  .font(.subheadline.weight(.bold))
              }
              if idx < rows.count - 1 {
                Divider()
              }
            }
          }
          .padding(16)
          .background(Color(.secondarySystemGroupedBackground))
          .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }

        Spacer()

        Button {
          UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          onConfirm()
        } label: {
          HStack(spacing: 8) {
            if !biometricLabel.isEmpty {
              Image(systemName: biometricLabel.lowercased().contains("face") ? "faceid" : "touchid")
                .font(.system(size: 18, weight: .semibold))
            }
            Text(biometricLabel.isEmpty ? "Confirm Purchase" : "Pay with \(biometricLabel)")
              .font(.headline.weight(.bold))
          }
          .foregroundColor(.white)
          .frame(maxWidth: .infinity)
          .frame(height: 54)
          .background(accent)
          .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
      }
      .padding(18)
      .background(Color(.systemGroupedBackground).ignoresSafeArea())
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel", action: onCancel)
        }
      }
    }
  }
}

private struct NativeStatePickerSheetView: View {
  let states: [String]
  let selected: String?
  let accent: Color
  let onSelect: (String) -> Void
  let onCancel: () -> Void
  @State private var query = ""

  private var filtered: [String] {
    let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
    if q.isEmpty { return states }
    return states.filter { $0.localizedCaseInsensitiveContains(q) }
  }

  var body: some View {
    NavigationView {
      List(filtered, id: \.self) { stateName in
        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          onSelect(stateName)
        } label: {
          HStack {
            Text(stateName)
              .foregroundColor(.primary)
              .fontWeight(stateName == selected ? .bold : .regular)
            Spacer()
            if stateName == selected {
              Image(systemName: "checkmark.circle.fill")
                .foregroundColor(accent)
            }
          }
        }
      }
      .searchable(text: $query, prompt: "Search Nigerian state")
      .navigationTitle("Select State")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel", action: onCancel)
        }
      }
    }
  }
}

private struct NativeSecuritySheetView: View {
  @State private var appLock: Bool
  @State private var txAuth: Bool
  let biometricLabel: String
  let accent: Color
  let onSave: (Bool, Bool) -> Void
  let onCancel: () -> Void

  init(
    initialAppLock: Bool,
    initialTxAuth: Bool,
    biometricLabel: String,
    accent: Color,
    onSave: @escaping (Bool, Bool) -> Void,
    onCancel: @escaping () -> Void
  ) {
    _appLock = State(initialValue: initialAppLock)
    _txAuth = State(initialValue: initialTxAuth)
    self.biometricLabel = biometricLabel
    self.accent = accent
    self.onSave = onSave
    self.onCancel = onCancel
  }

  var body: some View {
    NavigationView {
      Form {
        Section {
          Toggle(isOn: $appLock) {
            Label("Unlock App with \(biometricLabel)", systemImage: biometricLabel.lowercased().contains("face") ? "faceid" : "touchid")
          }
          .tint(accent)

          Toggle(isOn: $txAuth) {
            Label("Pay with \(biometricLabel)", systemImage: "checkmark.shield.fill")
          }
          .tint(accent)
        } header: {
          Text("Biometric Security")
        } footer: {
          Text("When enabled, \(biometricLabel) triggers directly on launch and before every purchase without extra popups.")
        }
      }
      .navigationTitle("Security Settings")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel", action: onCancel)
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Save") {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            onSave(appLock, txAuth)
          }
          .font(.body.weight(.bold))
        }
      }
    }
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
