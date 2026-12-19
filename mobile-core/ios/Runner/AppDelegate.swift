import Flutter
import LocalAuthentication
import SwiftUI
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var nativeChannel: FlutterMethodChannel?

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
    self.nativeChannel = channel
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

      case "showPinEntrySheet":
        let args = call.arguments as? [String: Any] ?? [:]
        let title = args["title"] as? String ?? "Enter Purchase PIN"
        let subtitle = args["subtitle"] as? String ?? ""
        let pinLength = args["pinLength"] as? Int ?? 4
        let showForgot = args["showForgot"] as? Bool ?? false
        let errorMessage = args["errorMessage"] as? String ?? ""
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        let logoAsset = args["logoAsset"] as? String ?? ""
        DispatchQueue.main.async {
          self?.presentSwiftUIPinEntrySheet(
            title: title,
            subtitle: subtitle,
            pinLength: pinLength,
            showForgot: showForgot,
            errorMessage: errorMessage,
            primaryHex: primaryHex,
            logoAsset: logoAsset,
            completion: { pin in
              result(pin)
            }
          )
        }

      case "showAppLock":
        let args = call.arguments as? [String: Any] ?? [:]
        let appName = args["appName"] as? String ?? "App"
        let hasBiometrics = args["hasBiometrics"] as? Bool ?? false
        let biometricLabel = args["biometricLabel"] as? String ?? "Face ID"
        let errorMessage = args["errorMessage"] as? String ?? ""
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        let logoAsset = args["logoAsset"] as? String ?? ""
        DispatchQueue.main.async {
          self?.presentSwiftUIAppLock(
            appName: appName,
            hasBiometrics: hasBiometrics,
            biometricLabel: biometricLabel,
            errorMessage: errorMessage,
            primaryHex: primaryHex,
            logoAsset: logoAsset,
            completion: { output in
              result(output)
            }
          )
        }

      case "showOnboarding":
        let args = call.arguments as? [String: Any] ?? [:]
        let appName = args["appName"] as? String ?? "VTU"
        let tagline = args["tagline"] as? String ?? "Buy data. Pay bills. Instantly."
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        let logoAsset = args["logoAsset"] as? String ?? ""
        DispatchQueue.main.async {
          self?.presentSwiftUIOnboarding(
            appName: appName,
            tagline: tagline,
            primaryHex: primaryHex,
            logoAsset: logoAsset,
            completion: { action in
              result(action)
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

  private func loadFlutterLogo(logoAsset: String) -> UIImage? {
    if !logoAsset.isEmpty {
      let key = FlutterDartProject.lookupKey(forAsset: logoAsset)
      if let path = Bundle.main.path(forResource: key, ofType: nil),
         let img = UIImage(contentsOfFile: path) {
        return img
      }
    }
    return UIImage(named: "AppIcon")
  }

  private func presentSwiftUIPinEntrySheet(
    title: String,
    subtitle: String,
    pinLength: Int,
    showForgot: Bool,
    errorMessage: String,
    primaryHex: String,
    logoAsset: String,
    completion: @escaping (String?) -> Void
  ) {
    guard let root = activeViewController() else {
      completion(nil)
      return
    }
    var finished = false
    let finish: (String?) -> Void = { [weak root] output in
      guard !finished else { return }
      finished = true
      root?.dismiss(animated: true) {
        completion(output)
      }
    }
    let view = NativePinEntrySheetView(
      title: title,
      subtitle: subtitle,
      pinLength: max(4, pinLength),
      showForgot: showForgot,
      initialError: errorMessage,
      accent: Color(hexString: primaryHex),
      logoImage: loadFlutterLogo(logoAsset: logoAsset),
      onComplete: { pin in finish(pin) },
      onForgot: { finish("__FORGOT_PIN__") },
      onCancel: { finish(nil) }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .pageSheet
    if #available(iOS 15.0, *), let sheet = hosting.sheetPresentationController {
      sheet.detents = [.large()]
      sheet.prefersGrabberVisible = true
    }
    root.present(hosting, animated: true)
  }

  private func presentSwiftUIAppLock(
    appName: String,
    hasBiometrics: Bool,
    biometricLabel: String,
    errorMessage: String,
    primaryHex: String,
    logoAsset: String,
    completion: @escaping (String?) -> Void
  ) {
    guard let root = activeViewController() else {
      completion(nil)
      return
    }
    var finished = false
    let finish: (String?) -> Void = { [weak root] output in
      guard !finished else { return }
      finished = true
      root?.dismiss(animated: true) {
        completion(output)
      }
    }
    let view = NativeAppLockView(
      appName: appName,
      hasBiometrics: hasBiometrics,
      biometricLabel: biometricLabel,
      initialError: errorMessage,
      accent: Color(hexString: primaryHex),
      logoImage: loadFlutterLogo(logoAsset: logoAsset),
      onVerifyPin: { [weak self] pin, done in
        guard let ch = self?.nativeChannel else {
          done(false)
          return
        }
        ch.invokeMethod("verifyAppLockPin", arguments: ["pin": pin]) { res in
          DispatchQueue.main.async {
            if let ok = res as? Bool {
              done(ok)
            } else {
              done(false)
            }
          }
        }
      },
      onCompletePin: { pin in finish(pin) },
      onBiometricSuccess: { finish("__BIOMETRIC_OK__") },
      onSignOut: { finish("__SIGN_OUT__") }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .fullScreen
    hosting.isModalInPresentation = true
    root.present(hosting, animated: true)
  }

  private func presentSwiftUIOnboarding(
    appName: String,
    tagline: String,
    primaryHex: String,
    logoAsset: String,
    completion: @escaping (String?) -> Void
  ) {
    guard let root = activeViewController() else {
      completion(nil)
      return
    }
    var finished = false
    let finish: (String?) -> Void = { [weak root] action in
      guard !finished else { return }
      finished = true
      root?.dismiss(animated: true) {
        completion(action)
      }
    }
    let view = NativeOnboardingView(
      appName: appName,
      tagline: tagline,
      accent: Color(hexString: primaryHex),
      logoImage: loadFlutterLogo(logoAsset: logoAsset),
      onComplete: { action in finish(action) }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .fullScreen
    hosting.isModalInPresentation = true
    root.present(hosting, animated: true)
  }
}

private struct NativeOnboardingSlide {
  let tag: String
  let title: String
  let body: String
}

private struct NativeOnboardingView: View {
  let appName: String
  let tagline: String
  let accent: Color
  let logoImage: UIImage?
  let onComplete: (String) -> Void

  @State private var page = 0
  @State private var appeared = false

  private var slides: [NativeOnboardingSlide] {
    [
      NativeOnboardingSlide(
        tag: "DIRECT GATEWAY",
        title: "Instant Data & Airtime",
        body: "Automated sub-second delivery across MTN, Airtel, Glo, and 9mobile straight from your wallet."
      ),
      NativeOnboardingSlide(
        tag: "SETTLEMENT ACCOUNTS",
        title: "Automated Virtual Banking",
        body: "Instant zero-fee wallet funding with dedicated personal bank accounts powered by leading Nigerian banks."
      ),
      NativeOnboardingSlide(
        tag: "BUILT FOR SPEED",
        title: "Bills, PINs & Security",
        body: "Pay electricity, cable TV, and exam PINs in seconds—protected by Face ID, Touch ID, and your 4-digit PIN."
      ),
    ]
  }

  var body: some View {
    ZStack {
      Color(.systemGroupedBackground).ignoresSafeArea()

      Circle()
        .fill(accent.opacity(0.11))
        .frame(width: 340, height: 340)
        .blur(radius: 50)
        .offset(x: page == 1 ? -110 : 110, y: -230)
        .animation(.easeInOut(duration: 0.55), value: page)

      VStack(spacing: 0) {
        // Header: Brand Logo + Name + Skip Pill
        HStack {
          HStack(spacing: 10) {
            if let logo = logoImage {
              Image(uiImage: logo)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 36, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: accent.opacity(0.18), radius: 8, x: 0, y: 3)
            }
            Text(appName)
              .font(.headline.weight(.bold))
              .foregroundColor(.primary)
          }

          Spacer()

          if page < 2 {
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onComplete("skip")
            } label: {
              HStack(spacing: 4) {
                Text("Skip")
                  .font(.subheadline.weight(.semibold))
                Image(systemName: "chevron.right")
                  .font(.caption2.weight(.bold))
              }
              .foregroundColor(.secondary)
              .padding(.horizontal, 14)
              .padding(.vertical, 7)
              .background(Color(.secondarySystemGroupedBackground))
              .clipShape(Capsule())
              .overlay(
                Capsule().stroke(Color.primary.opacity(0.08), lineWidth: 1)
              )
            }
          }
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)

        // Hero Carousel
        TabView(selection: $page) {
          telecomHeroCard
            .tag(0)
          bankingHeroCard
            .tag(1)
          utilitiesHeroCard
            .tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(maxHeight: 330)
        .onChange(of: page) { _ in
          UISelectionFeedbackGenerator().selectionChanged()
        }
        .scaleEffect(appeared ? 1.0 : 0.94)
        .opacity(appeared ? 1.0 : 0.0)
        .animation(.spring(response: 0.55, dampingFraction: 0.78), value: appeared)

        Spacer(minLength: 10)

        // Text Content with smooth crossfade/slide
        VStack(spacing: 12) {
          Text(slides[page].tag)
            .font(.caption2.weight(.bold))
            .tracking(1.1)
            .foregroundColor(accent)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(accent.opacity(0.11))
            .clipShape(Capsule())

          Text(slides[page].title)
            .font(.system(size: 26, weight: .heavy, design: .rounded))
            .multilineTextAlignment(.center)
            .foregroundColor(.primary)

          Text(slides[page].body)
            .font(.subheadline)
            .multilineTextAlignment(.center)
            .foregroundColor(.secondary)
            .lineSpacing(3)
            .padding(.horizontal, 14)
        }
        .id(page)
        .transition(.opacity.combined(with: .offset(y: 10)))
        .animation(.easeOut(duration: 0.28), value: page)
        .padding(.horizontal, 20)

        Spacer(minLength: 20)

        // Page Dots + CTA + Sign In
        VStack(spacing: 16) {
          HStack(spacing: 7) {
            ForEach(0..<3, id: \.self) { idx in
              Capsule()
                .fill(idx == page ? accent : Color.primary.opacity(0.16))
                .frame(width: idx == page ? 26 : 8, height: 8)
                .animation(.spring(response: 0.3, dampingFraction: 0.72), value: page)
            }
          }

          Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            if page < 2 {
              withAnimation(.easeInOut(duration: 0.32)) {
                page += 1
              }
            } else {
              onComplete("start")
            }
          } label: {
            HStack(spacing: 8) {
              Text(page == 2 ? "Get Started" : "Continue")
                .font(.headline.weight(.bold))
              Image(systemName: page == 2 ? "arrow.right.circle.fill" : "arrow.right")
                .font(.body.weight(.bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
              LinearGradient(
                colors: [accent, accent.opacity(0.82)],
                startPoint: .leading,
                endPoint: .trailing
              )
            )
            .clipShape(Capsule())
            .shadow(color: accent.opacity(0.32), radius: 14, x: 0, y: 6)
          }

          HStack(spacing: 4) {
            Text("Already have an account?")
              .font(.footnote)
              .foregroundColor(.secondary)
            Button("Sign In") {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onComplete("signin")
            }
            .font(.footnote.weight(.bold))
            .foregroundColor(accent)
          }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 22)
      }
    }
    .onAppear {
      appeared = true
    }
  }

  private var telecomHeroCard: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack {
        Text("NETWORK GATEWAY")
          .font(.caption2.weight(.bold))
          .tracking(1.0)
          .foregroundColor(.secondary)
        Spacer()
        HStack(spacing: 4) {
          Image(systemName: "checkmark.circle.fill")
            .font(.caption2)
          Text("ACTIVE")
            .font(.caption2.weight(.bold))
        }
        .foregroundColor(.green)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.green.opacity(0.12))
        .clipShape(Capsule())
      }

      HStack(spacing: 12) {
        networkChip(name: "MTN", color: Color(red: 0.96, green: 0.76, blue: 0.08))
        networkChip(name: "Airtel", color: Color(red: 0.90, green: 0.16, blue: 0.22))
      }
      HStack(spacing: 12) {
        networkChip(name: "GLO", color: Color(red: 0.08, green: 0.64, blue: 0.34))
        networkChip(name: "9mobile", color: Color(red: 0.05, green: 0.48, blue: 0.38))
      }

      HStack {
        Image(systemName: "bolt.fill")
          .foregroundColor(accent)
        Text("Sub-second automated delivery")
          .font(.caption.weight(.semibold))
          .foregroundColor(.secondary)
        Spacer()
      }
    }
    .padding(22)
    .background(Color(.secondarySystemGroupedBackground))
    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: 24, style: .continuous)
        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
    )
    .shadow(color: Color.black.opacity(0.07), radius: 22, x: 0, y: 10)
    .padding(.horizontal, 26)
  }

  private func networkChip(name: String, color: Color) -> some View {
    HStack(spacing: 8) {
      Circle()
        .fill(color)
        .frame(width: 10, height: 10)
      Text(name)
        .font(.subheadline.weight(.bold))
        .foregroundColor(.primary)
      Spacer()
      Image(systemName: "antenna.radiowaves.left.and.right")
        .font(.caption)
        .foregroundColor(color)
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 12)
    .background(color.opacity(0.10))
    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
  }

  private var bankingHeroCard: some View {
    VStack(alignment: .leading, spacing: 22) {
      HStack {
        Text("VIRTUAL BANKING • AUTO CREDIT")
          .font(.caption2.weight(.bold))
          .tracking(0.8)
          .foregroundColor(.white.opacity(0.75))
        Spacer()
        Image(systemName: "wave.3.right")
          .font(.subheadline.weight(.semibold))
          .foregroundColor(.white.opacity(0.75))
      }

      HStack(spacing: 14) {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
          .fill(
            LinearGradient(
              colors: [Color(red: 0.98, green: 0.80, blue: 0.34), Color(red: 0.86, green: 0.56, blue: 0.14)],
              startPoint: .topLeading,
              endPoint: .bottomTrailing
            )
          )
          .frame(width: 38, height: 28)

        VStack(alignment: .leading, spacing: 3) {
          Text("DEDICATED ACCOUNT NUMBER")
            .font(.system(size: 9, weight: .bold))
            .tracking(0.8)
            .foregroundColor(.white.opacity(0.62))
          Text("9012  3456  78")
            .font(.system(size: 21, weight: .heavy, design: .rounded))
            .foregroundColor(.white)
        }
      }

      HStack {
        VStack(alignment: .leading, spacing: 2) {
          Text("ACCOUNT HOLDER")
            .font(.system(size: 9, weight: .bold))
            .foregroundColor(.white.opacity(0.6))
          Text(appName.uppercased())
            .font(.caption.weight(.bold))
            .foregroundColor(.white)
        }
        Spacer()
        Text("ZERO-FEE CREDIT")
          .font(.system(size: 9, weight: .bold))
          .foregroundColor(.green)
          .padding(.horizontal, 10)
          .padding(.vertical, 5)
          .background(Color.green.opacity(0.18))
          .clipShape(Capsule())
      }
    }
    .padding(24)
    .background(
      LinearGradient(
        colors: [Color(red: 0.06, green: 0.09, blue: 0.16), Color(red: 0.11, green: 0.16, blue: 0.28)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
    )
    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    .shadow(color: Color.black.opacity(0.22), radius: 22, x: 0, y: 12)
    .padding(.horizontal, 26)
  }

  private var utilitiesHeroCard: some View {
    VStack(spacing: 14) {
      HStack(spacing: 14) {
        utilityTile(icon: "wifi", title: "Data", color: accent)
        utilityTile(icon: "phone.fill", title: "Airtime", color: .green)
        utilityTile(icon: "bolt.fill", title: "Power", color: .orange)
      }
      HStack(spacing: 14) {
        utilityTile(icon: "tv.fill", title: "Cable TV", color: .purple)
        utilityTile(icon: "graduationcap.fill", title: "Exams", color: .blue)
        utilityTile(icon: "faceid", title: "Biometrics", color: .teal)
      }
    }
    .padding(20)
    .background(Color(.secondarySystemGroupedBackground))
    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: 24, style: .continuous)
        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
    )
    .shadow(color: Color.black.opacity(0.07), radius: 22, x: 0, y: 10)
    .padding(.horizontal, 26)
  }

  private func utilityTile(icon: String, title: String, color: Color) -> some View {
    VStack(spacing: 8) {
      ZStack {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
          .fill(color.opacity(0.14))
          .frame(width: 48, height: 48)
        Image(systemName: icon)
          .font(.system(size: 20, weight: .semibold))
          .foregroundColor(color)
      }
      Text(title)
        .font(.caption.weight(.bold))
        .foregroundColor(.primary)
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, 10)
    .background(color.opacity(0.05))
    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
  }
}

private struct NativePinKeypad: View {
  let showBiometric: Bool
  let biometricIcon: String
  let onDigit: (String) -> Void
  let onBackspace: () -> Void
  let onBiometric: () -> Void

  private let rows: [[String]] = [
    ["1", "2", "3"],
    ["4", "5", "6"],
    ["7", "8", "9"],
  ]

  var body: some View {
    VStack(spacing: 14) {
      ForEach(rows, id: \.self) { row in
        HStack(spacing: 28) {
          ForEach(row, id: \.self) { digit in
            keyButton(label: digit)
          }
        }
      }
      HStack(spacing: 28) {
        if showBiometric {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onBiometric()
          } label: {
            Image(systemName: biometricIcon)
              .font(.system(size: 24, weight: .semibold))
              .foregroundColor(.primary)
              .frame(width: 72, height: 72)
              .background(Color(.secondarySystemGroupedBackground))
              .clipShape(Circle())
          }
        } else {
          Color.clear.frame(width: 72, height: 72)
        }

        keyButton(label: "0")

        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          onBackspace()
        } label: {
          Image(systemName: "delete.left.fill")
            .font(.system(size: 22, weight: .semibold))
            .foregroundColor(.secondary)
            .frame(width: 72, height: 72)
        }
      }
    }
  }

  private func keyButton(label: String) -> some View {
    Button {
      UIImpactFeedbackGenerator(style: .light).impactOccurred()
      onDigit(label)
    } label: {
      Text(label)
        .font(.system(size: 28, weight: .semibold, design: .rounded))
        .foregroundColor(.primary)
        .frame(width: 72, height: 72)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(Circle())
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
  }
}

private struct NativePinEntrySheetView: View {
  let title: String
  let subtitle: String
  let pinLength: Int
  let showForgot: Bool
  let initialError: String
  let accent: Color
  let logoImage: UIImage?
  let onComplete: (String) -> Void
  let onForgot: () -> Void
  let onCancel: () -> Void

  @State private var pin = ""

  var body: some View {
    NavigationView {
      VStack(spacing: 22) {
        Spacer(minLength: 8)

        if let logo = logoImage {
          Image(uiImage: logo)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 68, height: 68)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: accent.opacity(0.22), radius: 14, x: 0, y: 6)
        } else {
          ZStack {
            Circle()
              .fill(accent.opacity(0.14))
              .frame(width: 68, height: 68)
            Image(systemName: "lock.shield.fill")
              .font(.system(size: 30, weight: .semibold))
              .foregroundColor(accent)
          }
        }

        VStack(spacing: 6) {
          Text(title)
            .font(.title3.weight(.bold))
          if !subtitle.isEmpty {
            Text(subtitle)
              .font(.subheadline)
              .foregroundColor(.secondary)
              .multilineTextAlignment(.center)
              .padding(.horizontal, 24)
          }
        }

        HStack(spacing: 16) {
          ForEach(0..<pinLength, id: \.self) { idx in
            let filled = idx < pin.count
            Circle()
              .fill(filled ? accent : Color.primary.opacity(0.14))
              .frame(width: 16, height: 16)
              .scaleEffect(filled ? 1.15 : 1.0)
              .animation(.spring(response: 0.22, dampingFraction: 0.65), value: pin.count)
          }
        }
        .padding(.vertical, 6)

        if !initialError.isEmpty {
          Text(initialError)
            .font(.caption.weight(.semibold))
            .foregroundColor(.red)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
        }

        Spacer(minLength: 4)

        NativePinKeypad(
          showBiometric: false,
          biometricIcon: "faceid",
          onDigit: { d in
            guard pin.count < pinLength else { return }
            pin.append(d)
            if pin.count == pinLength {
              let submitted = pin
              DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                onComplete(submitted)
              }
            }
          },
          onBackspace: {
            if !pin.isEmpty { pin.removeLast() }
          },
          onBiometric: {}
        )

        if showForgot {
          Button("Forgot PIN?", action: onForgot)
            .font(.subheadline.weight(.semibold))
            .foregroundColor(accent)
            .padding(.top, 4)
        }

        Spacer(minLength: 10)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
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

private struct NativeAppLockView: View {
  let appName: String
  let hasBiometrics: Bool
  let biometricLabel: String
  let initialError: String
  let accent: Color
  let logoImage: UIImage?
  let onVerifyPin: (String, @escaping (Bool) -> Void) -> Void
  let onCompletePin: (String) -> Void
  let onBiometricSuccess: () -> Void
  let onSignOut: () -> Void

  @State private var pin = ""
  @State private var errorText = ""
  @State private var verifying = false
  @State private var shakeOffset: CGFloat = 0
  @State private var attemptedAutoBio = false

  private var biometricIcon: String {
    biometricLabel.lowercased().contains("face") ? "faceid" : "touchid"
  }

  var body: some View {
    VStack(spacing: 22) {
      Spacer(minLength: 24)

      if let logo = logoImage {
        Image(uiImage: logo)
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 80, height: 80)
          .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
          .shadow(color: accent.opacity(0.24), radius: 18, x: 0, y: 8)
      } else {
        ZStack {
          Circle()
            .fill(accent.opacity(0.14))
            .frame(width: 78, height: 78)
          Image(systemName: "lock.fill")
            .font(.system(size: 32, weight: .bold))
            .foregroundColor(accent)
        }
      }

      VStack(spacing: 6) {
        Text("\(appName) is locked")
          .font(.title2.weight(.bold))
        Text("Enter your 4-digit PIN to unlock.")
          .font(.subheadline)
          .foregroundColor(.secondary)
      }

      HStack(spacing: 18) {
        ForEach(0..<4, id: \.self) { idx in
          let filled = idx < pin.count
          Circle()
            .fill(filled ? accent : Color.primary.opacity(0.15))
            .frame(width: 16, height: 16)
            .scaleEffect(filled ? 1.15 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.65), value: pin.count)
        }
      }
      .offset(x: shakeOffset)
      .padding(.vertical, 8)

      if verifying {
        ProgressView()
          .scaleEffect(0.85)
          .padding(.vertical, 2)
      } else if !errorText.isEmpty {
        Text(errorText)
          .font(.caption.weight(.semibold))
          .foregroundColor(.red)
          .multilineTextAlignment(.center)
          .padding(.horizontal, 28)
      }

      Spacer(minLength: 8)

      NativePinKeypad(
        showBiometric: hasBiometrics,
        biometricIcon: biometricIcon,
        onDigit: { d in
          guard !verifying else { return }
          errorText = ""
          guard pin.count < 4 else { return }
          pin.append(d)
          if pin.count == 4 {
            let submitted = pin
            verifying = true
            onVerifyPin(submitted) { ok in
              verifying = false
              if ok {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                onCompletePin("__VERIFIED__")
              } else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                errorText = "Incorrect PIN, please try again."
                pin = ""
                triggerShake()
              }
            }
          }
        },
        onBackspace: {
          guard !verifying else { return }
          if !pin.isEmpty { pin.removeLast() }
        },
        onBiometric: {
          guard !verifying else { return }
          triggerBiometric()
        }
      )

      Button("Sign out instead", action: onSignOut)
        .font(.subheadline.weight(.semibold))
        .foregroundColor(.secondary)
        .padding(.top, 10)
        .padding(.bottom, 18)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(.systemGroupedBackground).ignoresSafeArea())
    .onAppear {
      errorText = initialError
      if hasBiometrics && !attemptedAutoBio {
        attemptedAutoBio = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
          triggerBiometric()
        }
      }
    }
  }

  private func triggerShake() {
    withAnimation(.linear(duration: 0.06)) { shakeOffset = -12 }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) {
      withAnimation(.linear(duration: 0.06)) { shakeOffset = 12 }
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
      withAnimation(.linear(duration: 0.06)) { shakeOffset = -8 }
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
      withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) { shakeOffset = 0 }
    }
  }

  private func triggerBiometric() {
    let context = LAContext()
    var err: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err) else {
      return
    }
    context.evaluatePolicy(
      .deviceOwnerAuthenticationWithBiometrics,
      localizedReason: "Unlock \(appName)"
    ) { success, _ in
      DispatchQueue.main.async {
        if success {
          UINotificationFeedbackGenerator().notificationOccurred(.success)
          onBiometricSuccess()
        } else {
          UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
      }
    }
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
