import Flutter
import LocalAuthentication
import SwiftUI
import UIKit
import WebKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var nativeChannel: FlutterMethodChannel?
  private var isAppLockPresented = false
  private var processingOverlayWindow: UIWindow?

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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NativeHomeViewPlugin") {
      let homeFactory = NativeHomeViewFactory(messenger: registrar.messenger())
      registrar.register(homeFactory, withId: "com.vtu.native_ios/home_view")
      let tabFactory = NativeTabBarViewFactory(messenger: registrar.messenger())
      registrar.register(tabFactory, withId: "com.vtu.native_ios/tab_bar")
      let dataFactory = NativeDataViewFactory(messenger: registrar.messenger())
      registrar.register(dataFactory, withId: "com.vtu.native_ios/data_view")
      let airtimeFactory = NativeAirtimeViewFactory(messenger: registrar.messenger())
      registrar.register(airtimeFactory, withId: "com.vtu.native_ios/airtime_view")
      let electricityFactory = NativeElectricityViewFactory(messenger: registrar.messenger())
      registrar.register(electricityFactory, withId: "com.vtu.native_ios/electricity_view")
      let cableFactory = NativeCableViewFactory(messenger: registrar.messenger())
      registrar.register(cableFactory, withId: "com.vtu.native_ios/cable_view")
      let transferFactory = NativeTransferViewFactory(messenger: registrar.messenger())
      registrar.register(transferFactory, withId: "com.vtu.native_ios/transfer_view")
      let examFactory = NativeExamViewFactory(messenger: registrar.messenger())
      registrar.register(examFactory, withId: "com.vtu.native_ios/exam_view")
      let leaderboardFactory = NativeLeaderboardViewFactory(messenger: registrar.messenger())
      registrar.register(leaderboardFactory, withId: "com.vtu.native_ios/leaderboard_view")
      let servicesFactory = NativeServicesViewFactory(messenger: registrar.messenger())
      registrar.register(servicesFactory, withId: "com.vtu.native_ios/services_view")
      let historyFactory = NativeHistoryViewFactory(messenger: registrar.messenger())
      registrar.register(historyFactory, withId: "com.vtu.native_ios/history_view")
      let profileFactory = NativeProfileViewFactory(messenger: registrar.messenger())
      registrar.register(profileFactory, withId: "com.vtu.native_ios/profile_view")
      registrar.register(
        NativeAgentDashboardFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/agent_dashboard_view"
      )
      registrar.register(
        NativePersonalInfoFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/personal_info_view"
      )
      registrar.register(
        NativeLockscreenFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/lockscreen_view"
      )
      registrar.register(
        NativeSecurityCenterFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/security_view"
      )
      registrar.register(
        NativeAboutFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/about_view"
      )
      registrar.register(
        NativeReferralFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/referral_view"
      )
      registrar.register(
        NativeChangePinFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/change_pin_view"
      )
      registrar.register(
        NativeChangePasswordFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/change_password_view"
      )
      registrar.register(
        NativeNotificationsFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/notifications_view"
      )
      registrar.register(
        NativePromosFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/promos_view"
      )
      registrar.register(
        NativeForgotPasswordFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/forgot_password_view"
      )
      registrar.register(
        NativeSetPinFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/set_pin_view"
      )
      registrar.register(
        NativeAdminPromoFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/admin_promo_view"
      )
      registrar.register(
        NativeAdminAnnouncementsFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/admin_announcements_view"
      )
      registrar.register(
        NativeAdminAgentsFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/admin_agents_view"
      )
      registrar.register(
        NativeOpayFundFactory(messenger: registrar.messenger()),
        withId: "com.vtu.native_ios/opay_fund_view"
      )
    }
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
        let hasBiometrics = args["hasBiometrics"] as? Bool ?? false
        let biometricLabel = args["biometricLabel"] as? String ?? "Face ID"
        let errorMessage = args["errorMessage"] as? String ?? ""
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        let logoAsset = args["logoAsset"] as? String ?? ""
        DispatchQueue.main.async {
          self?.presentSwiftUIPinEntrySheet(
            title: title,
            subtitle: subtitle,
            pinLength: pinLength,
            showForgot: showForgot,
            hasBiometrics: hasBiometrics,
            biometricLabel: biometricLabel,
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

      case "showWelcomePhone":
        let args = call.arguments as? [String: Any] ?? [:]
        let appName = args["appName"] as? String ?? "VTU"
        let tagline = args["tagline"] as? String ?? "Seamless utilities at your fingertips"
        let initialPhone = args["initialPhone"] as? String ?? ""
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        let logoAsset = args["logoAsset"] as? String ?? ""
        let supportWhatsApp = args["supportWhatsApp"] as? String ?? ""
        let supportEmail = args["supportEmail"] as? String ?? ""
        let supportPhone = args["supportPhone"] as? String ?? ""
        DispatchQueue.main.async {
          self?.presentSwiftUIWelcomePhone(
            appName: appName,
            tagline: tagline,
            initialPhone: initialPhone,
            primaryHex: primaryHex,
            logoAsset: logoAsset,
            supportWhatsApp: supportWhatsApp,
            supportEmail: supportEmail,
            supportPhone: supportPhone,
            completion: { phoneOrAction in
              result(phoneOrAction)
            }
          )
        }

      case "showPasswordLogin":
        let args = call.arguments as? [String: Any] ?? [:]
        let phone = args["phone"] as? String ?? ""
        let firstName = args["firstName"] as? String ?? ""
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        let logoAsset = args["logoAsset"] as? String ?? ""
        DispatchQueue.main.async {
          self?.presentSwiftUIPasswordLogin(
            phone: phone,
            firstName: firstName,
            primaryHex: primaryHex,
            logoAsset: logoAsset,
            completion: { action in
              result(action)
            }
          )
        }

      case "showSignupWizard":
        let args = call.arguments as? [String: Any] ?? [:]
        let phone = args["phone"] as? String ?? ""
        let states = args["states"] as? [String] ?? []
        let primaryHex = args["primaryHex"] as? String ?? "#0B4FD2"
        let logoAsset = args["logoAsset"] as? String ?? ""
        DispatchQueue.main.async {
          self?.presentSwiftUISignupWizard(
            phone: phone,
            states: states,
            primaryHex: primaryHex,
            logoAsset: logoAsset,
            completion: { output in
              result(output)
            }
          )
        }

      case "showThemePickerSheet":
        let args = call.arguments as? [String: Any] ?? [:]
        let currentMode = args["currentMode"] as? String ?? "system"
        let appName = args["appName"] as? String ?? "VTU"
        let primaryHex = args["primaryHex"] as? String ?? "#1E64F8"
        let isDark = args["isDark"] as? Bool ?? false
        DispatchQueue.main.async {
          self?.presentSwiftUIThemePickerSheet(
            currentMode: currentMode,
            appName: appName,
            primaryHex: primaryHex,
            isDark: isDark,
            completion: { picked in
              result(picked)
            }
          )
        }

      case "showInsufficientFundsSheet":
        let args = call.arguments as? [String: Any] ?? [:]
        let shortfallFormatted = args["shortfallFormatted"] as? String ?? "₦0.00"
        let primaryHex = args["primaryHex"] as? String ?? "#1E64F8"
        let isDark = args["isDark"] as? Bool ?? false
        DispatchQueue.main.async {
          self?.presentSwiftUIInsufficientFundsSheet(
            shortfallFormatted: shortfallFormatted,
            primaryHex: primaryHex,
            isDark: isDark,
            completion: { shouldFund in
              result(shouldFund)
            }
          )
        }

      case "showProcessingOverlay":
        let args = call.arguments as? [String: Any] ?? [:]
        let title = args["title"] as? String ?? "Processing order"
        let primaryHex = args["primaryHex"] as? String ?? "#1E64F8"
        let isDark = args["isDark"] as? Bool ?? false
        DispatchQueue.main.async {
          self?.presentNativeProcessingOverlay(title: title, primaryHex: primaryHex, isDark: isDark)
          result(true)
        }

      case "hideProcessingOverlay":
        DispatchQueue.main.async {
          self?.dismissNativeProcessingOverlay()
          result(true)
        }

      case "showReceiptSheetWithAction":
        let args = call.arguments as? [String: Any] ?? [:]
        let appName = args["appName"] as? String ?? "VTU"
        let title = args["title"] as? String ?? "Transaction Receipt"
        let subtitle = args["subtitle"] as? String ?? ""
        let amount = args["amount"] as? String ?? "₦0.00"
        let status = args["status"] as? String ?? "success"
        let primaryHex = args["primaryHex"] as? String ?? "#1E64F8"
        let rows = args["rows"] as? [[String: String]] ?? []
        let token = args["token"] as? String ?? ""
        let logoAsset = args["logoAsset"] as? String ?? ""
        let canRebuy = args["canRebuy"] as? Bool ?? false
        let canReport = args["canReport"] as? Bool ?? false
        DispatchQueue.main.async {
          let shown = self?.presentSwiftUIReceiptSheet(
            appName: appName,
            title: title,
            subtitle: subtitle,
            amount: amount,
            status: status,
            primaryHex: primaryHex,
            rows: rows,
            token: token,
            logoAsset: logoAsset,
            canRebuy: canRebuy,
            canReport: canReport,
            onActionResult: { action in
              result(action)
            }
          ) ?? false
          if !shown {
            result(nil)
          }
        }

      case "showReceiptSheet":
        let args = call.arguments as? [String: Any] ?? [:]
        let appName = args["appName"] as? String ?? "VTU"
        let title = args["title"] as? String ?? "Transaction Receipt"
        let subtitle = args["subtitle"] as? String ?? ""
        let amount = args["amount"] as? String ?? "₦0.00"
        let status = args["status"] as? String ?? "success"
        let primaryHex = args["primaryHex"] as? String ?? "#1E64F8"
        let rows = args["rows"] as? [[String: String]] ?? []
        let token = args["token"] as? String ?? ""
        let logoAsset = args["logoAsset"] as? String ?? ""
        DispatchQueue.main.async {
          let shown = self?.presentSwiftUIReceiptSheet(
            appName: appName,
            title: title,
            subtitle: subtitle,
            amount: amount,
            status: status,
            primaryHex: primaryHex,
            rows: rows,
            token: token,
            logoAsset: logoAsset
          ) ?? false
          result(shown)
        }

      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func presentSwiftUIThemePickerSheet(
    currentMode: String,
    appName: String,
    primaryHex: String,
    isDark: Bool,
    completion: @escaping (String?) -> Void
  ) {
    guard let root = activeViewController() else {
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
    let view = NativeThemePickerSheetView(
      currentMode: currentMode,
      appName: appName,
      accent: Color(hexString: primaryHex),
      isDark: isDark,
      onSelect: { mode in finish(mode) },
      onDismiss: { finish(nil) }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .pageSheet
    if #available(iOS 15.0, *), let sheet = hosting.sheetPresentationController {
      sheet.detents = [.medium()]
      sheet.prefersGrabberVisible = true
    }
    root.present(hosting, animated: true)
  }

  private func presentSwiftUIInsufficientFundsSheet(
    shortfallFormatted: String,
    primaryHex: String,
    isDark: Bool,
    completion: @escaping (Bool) -> Void
  ) {
    guard let root = activeViewController() else {
      completion(false)
      return
    }
    var finished = false
    let finish: (Bool) -> Void = { [weak root] shouldFund in
      guard !finished else { return }
      finished = true
      root?.dismiss(animated: true) {
        completion(shouldFund)
      }
    }
    let view = NativeInsufficientFundsSheetView(
      shortfallFormatted: shortfallFormatted,
      accent: Color(hexString: primaryHex),
      isDark: isDark,
      onFund: { finish(true) },
      onCancel: { finish(false) }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .pageSheet
    if #available(iOS 15.0, *), let sheet = hosting.sheetPresentationController {
      sheet.detents = [.medium()]
      sheet.prefersGrabberVisible = true
    }
    root.present(hosting, animated: true)
  }

  private func presentNativeProcessingOverlay(title: String, primaryHex: String, isDark: Bool) {
    if processingOverlayWindow != nil { return }
    guard let scene = UIApplication.shared.connectedScenes
      .compactMap({ $0 as? UIWindowScene })
      .first else { return }

    let overlayWin = UIWindow(windowScene: scene)
    overlayWin.windowLevel = .alert + 1
    overlayWin.backgroundColor = .clear
    let host = UIHostingController(
      rootView: NativeProcessingOverlayView(
        title: title,
        accent: Color(hexString: primaryHex),
        isDark: isDark
      )
    )
    host.view.backgroundColor = .clear
    overlayWin.rootViewController = host
    overlayWin.alpha = 0
    overlayWin.isHidden = false
    processingOverlayWindow = overlayWin
    UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseOut]) {
      overlayWin.alpha = 1
    }
  }

  private func dismissNativeProcessingOverlay() {
    guard let win = processingOverlayWindow else { return }
    processingOverlayWindow = nil
    UIView.animate(withDuration: 0.18, delay: 0, options: [.curveEaseIn], animations: {
      win.alpha = 0
    }, completion: { _ in
      win.isHidden = true
      win.rootViewController = nil
    })
  }

  private func presentSwiftUIReceiptSheet(
    appName: String,
    title: String,
    subtitle: String,
    amount: String,
    status: String,
    primaryHex: String,
    rows: [[String: String]],
    token: String,
    logoAsset: String,
    canRebuy: Bool = false,
    canReport: Bool = false,
    onActionResult: ((String?) -> Void)? = nil
  ) -> Bool {
    guard let root = activeViewController() else { return false }
    var completed = false
    let finish: (String?) -> Void = { [weak root] action in
      guard !completed else { return }
      completed = true
      root?.dismiss(animated: true) {
        onActionResult?(action)
      }
    }
    let parsedRows = rows.compactMap { row -> NativeReceiptRow? in
      guard let k = row["label"], let v = row["value"], !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
        return nil
      }
      return NativeReceiptRow(label: k, value: v)
    }
    let view = NativeReceiptSheetView(
      appName: appName,
      title: title,
      subtitle: subtitle,
      amount: amount,
      status: status,
      accent: Color(hexString: primaryHex),
      rows: parsedRows,
      token: token,
      logoAsset: logoAsset,
      canRebuy: canRebuy,
      canReport: canReport,
      onAction: { action in finish(action) },
      onDismiss: { finish(nil) }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .pageSheet
    if #available(iOS 15.0, *), let sheet = hosting.sheetPresentationController {
      sheet.detents = [.large()]
      sheet.prefersGrabberVisible = true
    }
    root.present(hosting, animated: true)
    return true
  }

  private func activeViewController() -> UIViewController? {
    let windows = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
    let sceneRoot = windows.first(where: { $0.isKeyWindow })?.rootViewController
      ?? windows.first?.rootViewController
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
    hasBiometrics: Bool = false,
    biometricLabel: String = "Face ID",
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
      hasBiometrics: hasBiometrics,
      biometricLabel: biometricLabel,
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
    guard !isAppLockPresented, let root = activeViewController() else {
      completion(nil)
      return
    }
    isAppLockPresented = true
    var finished = false
    let finish: (String?) -> Void = { [weak self, weak root] output in
      guard !finished else { return }
      finished = true
      root?.dismiss(animated: true) {
        self?.isAppLockPresented = false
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

  private func presentSwiftUIWelcomePhone(
    appName: String,
    tagline: String,
    initialPhone: String,
    primaryHex: String,
    logoAsset: String,
    supportWhatsApp: String,
    supportEmail: String,
    supportPhone: String,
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
    let view = NativeWelcomeView(
      appName: appName,
      tagline: tagline,
      initialPhone: initialPhone,
      accent: Color(hexString: primaryHex),
      logoImage: loadFlutterLogo(logoAsset: logoAsset),
      supportWhatsApp: supportWhatsApp,
      supportEmail: supportEmail,
      supportPhone: supportPhone,
      onContinue: { [weak self] normalizedPhone, done in
        guard let ch = self?.nativeChannel else {
          finish(normalizedPhone)
          return
        }
        ch.invokeMethod("lookupPhoneNumber", arguments: ["phone": normalizedPhone]) { res in
          DispatchQueue.main.async {
            if let err = res as? String, !err.isEmpty {
              done(err)
            } else {
              finish(normalizedPhone)
            }
          }
        }
      },
      onSupport: { finish("__SUPPORT__") }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .fullScreen
    hosting.isModalInPresentation = true
    root.present(hosting, animated: true)
  }

  private func presentSwiftUIPasswordLogin(
    phone: String,
    firstName: String,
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
    let view = NativePasswordLoginView(
      phone: phone,
      firstName: firstName,
      accent: Color(hexString: primaryHex),
      logoImage: loadFlutterLogo(logoAsset: logoAsset),
      onSignIn: { [weak self] password, done in
        guard let ch = self?.nativeChannel else {
          done("Unable to connect right now.")
          return
        }
        ch.invokeMethod("verifyPasswordLogin", arguments: ["phone": phone, "password": password]) { res in
          DispatchQueue.main.async {
            if let ok = res as? Bool, ok {
              UINotificationFeedbackGenerator().notificationOccurred(.success)
              finish("__LOGGED_IN__")
            } else if let err = res as? String, !err.isEmpty {
              UINotificationFeedbackGenerator().notificationOccurred(.error)
              done(err)
            } else {
              UINotificationFeedbackGenerator().notificationOccurred(.error)
              done("Incorrect password. Please try again.")
            }
          }
        }
      },
      onChangePhone: { finish("__CHANGE_PHONE__") },
      onForgotPassword: { finish("__FORGOT_PASSWORD__") }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .fullScreen
    hosting.isModalInPresentation = true
    root.present(hosting, animated: true)
  }

  private func presentSwiftUISignupWizard(
    phone: String,
    states: [String],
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
    let view = NativeSignupWizardView(
      phone: phone,
      states: states,
      accent: Color(hexString: primaryHex),
      logoImage: loadFlutterLogo(logoAsset: logoAsset),
      onSubmit: { [weak self] payload, done in
        guard let ch = self?.nativeChannel else {
          done("Unable to connect right now.")
          return
        }
        ch.invokeMethod("submitSignupWizard", arguments: payload) { res in
          DispatchQueue.main.async {
            if let ok = res as? Bool, ok {
              UINotificationFeedbackGenerator().notificationOccurred(.success)
              let name = payload["name"] as? String ?? ""
              finish("__SIGNED_UP__:\(name)")
            } else if let err = res as? String, !err.isEmpty {
              UINotificationFeedbackGenerator().notificationOccurred(.error)
              done(err)
            } else {
              UINotificationFeedbackGenerator().notificationOccurred(.error)
              done("Registration failed. Please check your details.")
            }
          }
        }
      },
      onBackToWelcome: { finish("__BACK_TO_WELCOME__") }
    )
    let hosting = UIHostingController(rootView: view)
    hosting.modalPresentationStyle = .fullScreen
    hosting.isModalInPresentation = true
    root.present(hosting, animated: true)
  }
}

private struct NativeSignupWizardView: View {
  let phone: String
  let states: [String]
  let accent: Color
  let logoImage: UIImage?
  let onSubmit: ([String: Any], @escaping (String) -> Void) -> Void
  let onBackToWelcome: () -> Void

  @State private var step = 0 // 0: Name/Email/Referral, 1: State, 2: Password, 3: PIN
  @State private var fullName = ""
  @State private var email = ""
  @State private var referralCode = ""
  @State private var selectedState = ""
  @State private var stateQuery = ""
  @State private var password = ""
  @State private var obscurePassword = true
  @State private var pin = ""
  @State private var confirmPin = ""
  @State private var confirmingPin = false
  @State private var errorText = ""
  @State private var loading = false

  private let popularStates = ["Lagos", "FCT", "Kano", "Borno", "Rivers", "Oyo"]

  private var isEmailValid: Bool {
    let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
    let pattern = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
    return trimmed.range(of: pattern, options: .regularExpression) != nil
  }

  private var hasLetter: Bool { password.range(of: "[A-Za-z]", options: .regularExpression) != nil }
  private var hasNumber: Bool { password.range(of: "[0-9]", options: .regularExpression) != nil }
  private var isPasswordStrong: Bool { password.count >= 8 && hasLetter && hasNumber }

  private var filteredStates: [String] {
    let q = stateQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    if q.isEmpty { return states }
    return states.filter { $0.localizedCaseInsensitiveContains(q) }
  }

  var body: some View {
    ZStack {
      Color(.systemGroupedBackground).ignoresSafeArea()
      Circle()
        .fill(accent.opacity(0.09))
        .frame(width: 300, height: 300)
        .blur(radius: 50)
        .offset(x: step % 2 == 0 ? 110 : -110, y: -250)
        .animation(.easeInOut(duration: 0.45), value: step)

      VStack(spacing: 14) {
        // Header: Back + Step Pill
        HStack {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            errorText = ""
            if step == 0 {
              onBackToWelcome()
            } else if step == 3 && confirmingPin {
              confirmingPin = false
              confirmPin = ""
            } else {
              withAnimation(.easeInOut(duration: 0.25)) { step -= 1 }
            }
          } label: {
            Image(systemName: "chevron.left")
              .font(.body.weight(.bold))
              .foregroundColor(.primary)
              .frame(width: 40, height: 40)
              .background(Color(.secondarySystemGroupedBackground))
              .clipShape(Circle())
          }

          Spacer()

          Text("Step \(step + 1) of 4")
            .font(.caption.weight(.bold))
            .foregroundColor(accent)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(accent.opacity(0.12))
            .clipShape(Capsule())
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)

        // 4-Segment Animated Progress Bar
        HStack(spacing: 6) {
          ForEach(0..<4, id: \.self) { idx in
            Capsule()
              .fill(idx <= step ? accent : Color.primary.opacity(0.12))
              .frame(height: 4)
              .animation(.spring(response: 0.3, dampingFraction: 0.75), value: step)
          }
        }
        .padding(.horizontal, 22)

        // Step Body
        Group {
          switch step {
          case 0: nameEmailStep
          case 1: stateStep
          case 2: passwordStep
          default: pinStep
          }
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.22), value: step)
      }
    }
  }

  private var nameEmailStep: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        VStack(alignment: .leading, spacing: 6) {
          Text("What's your name?")
            .font(.system(size: 28, weight: .heavy, design: .rounded))
          Text("Enter your full name, email address, and optional referral code.")
            .font(.subheadline)
            .foregroundColor(.secondary)
        }

        inputCard(label: "FULL NAME", icon: "person.fill") {
          TextField("e.g. Ibrahim Musa", text: $fullName)
            .textContentType(.name)
            .font(.body.weight(.medium))
        }

        inputCard(label: "EMAIL ADDRESS", icon: "envelope.fill") {
          TextField("you@example.com", text: $email)
            .keyboardType(.emailAddress)
            .autocapitalization(.none)
            .disableAutocorrection(true)
            .font(.body.weight(.medium))
        }

        inputCard(label: "REFERRAL CODE (OPTIONAL)", icon: "gift.fill") {
          TextField("Enter referral code", text: $referralCode)
            .autocapitalization(.allCharacters)
            .disableAutocorrection(true)
            .font(.body.weight(.medium))
        }

        if !errorText.isEmpty {
          Text(errorText)
            .font(.caption.weight(.semibold))
            .foregroundColor(.red)
        }

        primaryButton(title: "Continue", enabled: fullName.trimmingCharacters(in: .whitespaces).count >= 2 && isEmailValid) {
          errorText = ""
          withAnimation { step = 1 }
        }
      }
      .padding(.horizontal, 22)
      .padding(.top, 10)
      .padding(.bottom, 28)
    }
  }

  private var stateStep: some View {
    VStack(alignment: .leading, spacing: 14) {
      VStack(alignment: .leading, spacing: 6) {
        Text("Select your state")
          .font(.system(size: 28, weight: .heavy, design: .rounded))
        Text("Required for localized telecom bundle routing.")
          .font(.subheadline)
          .foregroundColor(.secondary)
      }
      .padding(.horizontal, 22)

      // Search Input
      HStack(spacing: 8) {
        Image(systemName: "magnifyingglass")
          .foregroundColor(.secondary)
        TextField("Search state (e.g. Lagos, Borno, Kano)...", text: $stateQuery)
          .font(.subheadline.weight(.medium))
        if !stateQuery.isEmpty {
          Button { stateQuery = "" } label: {
            Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
          }
        }
      }
      .padding(12)
      .background(Color(.secondarySystemGroupedBackground))
      .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
      .padding(.horizontal, 22)

      if stateQuery.isEmpty {
        ScrollView(.horizontal, showsIndicators: false) {
          HStack(spacing: 8) {
            ForEach(popularStates, id: \.self) { st in
              Button {
                UISelectionFeedbackGenerator().selectionChanged()
                selectedState = st
              } label: {
                Text(st)
                  .font(.caption.weight(.bold))
                  .foregroundColor(selectedState == st ? .white : .primary)
                  .padding(.horizontal, 12)
                  .padding(.vertical, 7)
                  .background(selectedState == st ? accent : Color(.secondarySystemGroupedBackground))
                  .clipShape(Capsule())
              }
            }
          }
          .padding(.horizontal, 22)
        }
      }

      ScrollView {
        LazyVStack(spacing: 8) {
          ForEach(filteredStates, id: \.self) { st in
            Button {
              UISelectionFeedbackGenerator().selectionChanged()
              selectedState = st
            } label: {
              HStack {
                Text(st)
                  .font(.subheadline.weight(selectedState == st ? .bold : .medium))
                  .foregroundColor(selectedState == st ? accent : .primary)
                Spacer()
                if selectedState == st {
                  Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(accent)
                }
              }
              .padding(.horizontal, 16)
              .padding(.vertical, 13)
              .background(selectedState == st ? accent.opacity(0.10) : Color(.secondarySystemGroupedBackground))
              .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                  .stroke(selectedState == st ? accent : Color.primary.opacity(0.05), lineWidth: 1)
              )
            }
          }
        }
        .padding(.horizontal, 22)
      }

      primaryButton(title: selectedState.isEmpty ? "Select a State" : "Continue", enabled: !selectedState.isEmpty) {
        errorText = ""
        withAnimation { step = 2 }
      }
      .padding(.horizontal, 22)
      .padding(.bottom, 18)
    }
  }

  private var passwordStep: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        VStack(alignment: .leading, spacing: 6) {
          Text("Create a password")
            .font(.system(size: 28, weight: .heavy, design: .rounded))
          Text("Choose a strong password to keep your wallet safe.")
            .font(.subheadline)
            .foregroundColor(.secondary)
        }

        inputCard(label: "PASSWORD", icon: "lock.fill") {
          HStack {
            Group {
              if obscurePassword {
                SecureField("At least 8 characters", text: $password)
              } else {
                TextField("At least 8 characters", text: $password)
              }
            }
            .autocapitalization(.none)
            .disableAutocorrection(true)
            .font(.body.weight(.medium))

            Button { obscurePassword.toggle() } label: {
              Image(systemName: obscurePassword ? "eye.slash.fill" : "eye.fill")
                .foregroundColor(.secondary)
            }
          }
        }

        HStack(spacing: 8) {
          requirementPill("8+ chars", met: password.count >= 8)
          requirementPill("Letter", met: hasLetter)
          requirementPill("Number", met: hasNumber)
        }

        primaryButton(title: "Continue", enabled: isPasswordStrong) {
          errorText = ""
          pin = ""
          confirmPin = ""
          confirmingPin = false
          withAnimation { step = 3 }
        }
      }
      .padding(.horizontal, 22)
      .padding(.top, 10)
    }
  }

  private var pinStep: some View {
    let activePin = confirmingPin ? confirmPin : pin
    return VStack(spacing: 18) {
      Spacer(minLength: 4)

      VStack(spacing: 6) {
        Text(confirmingPin ? "Confirm your PIN" : "Create a 4-digit PIN")
          .font(.system(size: 26, weight: .heavy, design: .rounded))
        Text(confirmingPin ? "Re-enter your transaction PIN to finish." : "Used to approve purchases and unlock the app.")
          .font(.subheadline)
          .foregroundColor(.secondary)
          .multilineTextAlignment(.center)
          .padding(.horizontal, 28)
      }

      HStack(spacing: 18) {
        ForEach(0..<4, id: \.self) { idx in
          let filled = idx < activePin.count
          Circle()
            .fill(filled ? accent : Color.primary.opacity(0.15))
            .frame(width: 16, height: 16)
            .scaleEffect(filled ? 1.15 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.65), value: activePin.count)
        }
      }
      .padding(.vertical, 6)

      if loading {
        ProgressView("Creating your account...")
          .font(.caption.weight(.semibold))
      } else if !errorText.isEmpty {
        Text(errorText)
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
          guard !loading else { return }
          errorText = ""
          if !confirmingPin {
            guard pin.count < 4 else { return }
            pin.append(d)
            if pin.count == 4 {
              DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                withAnimation { confirmingPin = true }
              }
            }
          } else {
            guard confirmPin.count < 4 else { return }
            confirmPin.append(d)
            if confirmPin.count == 4 {
              if confirmPin != pin {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                errorText = "PINs do not match. Please try again."
                confirmPin = ""
                return
              }
              loading = true
              let payload: [String: Any] = [
                "phone": phone,
                "name": fullName.trimmingCharacters(in: .whitespacesAndNewlines),
                "email": email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                "referralCode": referralCode.trimmingCharacters(in: .whitespacesAndNewlines),
                "state": selectedState,
                "password": password,
                "pin": pin,
              ]
              onSubmit(payload) { err in
                loading = false
                errorText = err
                confirmPin = ""
                if err.lowercased().contains("email") {
                  withAnimation { step = 0 }
                }
              }
            }
          }
        },
        onBackspace: {
          guard !loading else { return }
          if confirmingPin {
            if !confirmPin.isEmpty { confirmPin.removeLast() }
          } else {
            if !pin.isEmpty { pin.removeLast() }
          }
        },
        onBiometric: {}
      )

      Spacer(minLength: 16)
    }
  }

  private func inputCard<Content: View>(label: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(label)
        .font(.caption2.weight(.bold))
        .tracking(0.9)
        .foregroundColor(.secondary)
      HStack(spacing: 10) {
        Image(systemName: icon)
          .foregroundColor(accent)
          .frame(width: 20)
        content()
      }
      .padding(14)
      .background(Color(.secondarySystemGroupedBackground))
      .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
      .overlay(
        RoundedRectangle(cornerRadius: 16, style: .continuous)
          .stroke(Color.primary.opacity(0.06), lineWidth: 1)
      )
    }
  }

  private func requirementPill(_ text: String, met: Bool) -> some View {
    HStack(spacing: 4) {
      Image(systemName: met ? "checkmark.circle.fill" : "circle")
        .font(.caption2)
      Text(text)
        .font(.caption2.weight(.bold))
    }
    .foregroundColor(met ? .green : .secondary)
    .padding(.horizontal, 10)
    .padding(.vertical, 6)
    .background(met ? Color.green.opacity(0.12) : Color(.secondarySystemGroupedBackground))
    .clipShape(Capsule())
  }

  private func primaryButton(title: String, enabled: Bool, action: @escaping () -> Void) -> some View {
    Button {
      UIImpactFeedbackGenerator(style: .medium).impactOccurred()
      action()
    } label: {
      HStack(spacing: 8) {
        Text(title)
          .font(.headline.weight(.bold))
        Image(systemName: "arrow.right")
          .font(.body.weight(.bold))
      }
      .foregroundColor(.white)
      .frame(maxWidth: .infinity)
      .frame(height: 54)
      .background(
        enabled
          ? AnyView(LinearGradient(colors: [accent, accent.opacity(0.82)], startPoint: .leading, endPoint: .trailing))
          : AnyView(Color.primary.opacity(0.18))
      )
      .clipShape(Capsule())
    }
    .disabled(!enabled)
    .padding(.top, 6)
  }
}

private struct NativeWelcomeView: View {
  let appName: String
  let tagline: String
  let initialPhone: String
  let accent: Color
  let logoImage: UIImage?
  let supportWhatsApp: String
  let supportEmail: String
  let supportPhone: String
  let onContinue: (String, @escaping (String) -> Void) -> Void
  let onSupport: () -> Void

  @State private var phoneInput = ""
  @State private var errorText = ""
  @State private var loading = false
  @State private var showSupportSheet = false

  private var detectedNetwork: (name: String, color: Color)? {
    var digits = phoneInput.filter { $0.isNumber }
    if digits.hasPrefix("234") { digits = String(digits.dropFirst(3)) }
    if !digits.hasPrefix("0") && !digits.isEmpty { digits = "0" + digits }
    guard digits.count >= 4 else { return nil }
    let prefix = String(digits.prefix(4))
    let mtn: Set<String> = ["0803","0806","0703","0706","0813","0816","0810","0814","0903","0906","0913","0916","0704","0702"]
    let airtel: Set<String> = ["0802","0808","0708","0812","0701","0902","0901","0904","0907","0912"]
    let glo: Set<String> = ["0805","0807","0705","0815","0811","0905","0915"]
    let m9: Set<String> = ["0809","0818","0817","0909","0908"]
    if mtn.contains(prefix) { return ("MTN", Color(red: 0.96, green: 0.76, blue: 0.08)) }
    if airtel.contains(prefix) { return ("AIRTEL", Color(red: 0.90, green: 0.16, blue: 0.22)) }
    if glo.contains(prefix) { return ("GLO", Color(red: 0.08, green: 0.64, blue: 0.34)) }
    if m9.contains(prefix) { return ("9MOBILE", Color(red: 0.05, green: 0.48, blue: 0.38)) }
    return nil
  }

  private func normalizedPhone() -> String {
    var digits = phoneInput.filter { $0.isNumber }
    if digits.hasPrefix("234") { digits = String(digits.dropFirst(3)) }
    if digits.hasPrefix("0") { return digits }
    return digits.isEmpty ? "" : "0" + digits
  }

  var body: some View {
    ZStack {
      Color(.systemGroupedBackground).ignoresSafeArea()
      Circle()
        .fill(accent.opacity(0.10))
        .frame(width: 320, height: 320)
        .blur(radius: 50)
        .offset(x: 90, y: -260)

      ScrollView {
        VStack(spacing: 22) {
          Spacer(minLength: 48)

          if let logo = logoImage {
            Image(uiImage: logo)
              .resizable()
              .aspectRatio(contentMode: .fit)
              .frame(width: 82, height: 82)
              .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
              .shadow(color: accent.opacity(0.22), radius: 18, x: 0, y: 8)
          }

          VStack(spacing: 6) {
            Text(appName.uppercased())
              .font(.system(size: 26, weight: .heavy, design: .rounded))
              .tracking(0.5)
            Text(tagline)
              .font(.subheadline.weight(.medium))
              .foregroundColor(.secondary)
            Text("Enter your mobile number to sign in or get started.")
              .font(.caption)
              .foregroundColor(.secondary)
              .padding(.top, 2)
          }
          .multilineTextAlignment(.center)

          // Phone Input Card
          VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
              // Crisp Nigerian Flag Pill
              HStack(spacing: 6) {
                HStack(spacing: 0) {
                  Color(red: 0.0, green: 0.53, blue: 0.32)
                  Color.white
                  Color(red: 0.0, green: 0.53, blue: 0.32)
                }
                .frame(width: 18, height: 12)
                .clipShape(RoundedRectangle(cornerRadius: 2.5))
                Text("+234")
                  .font(.subheadline.weight(.bold))
              }
              .padding(.horizontal, 10)
              .padding(.vertical, 8)
              .background(Color(.tertiarySystemGroupedBackground))
              .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

              TextField("803 000 0000", text: $phoneInput)
                .keyboardType(.numberPad)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .onChange(of: phoneInput) { newVal in
                  let digits = newVal.filter { $0.isNumber }
                  if digits.count > 11 {
                    phoneInput = String(digits.prefix(11))
                  } else if digits != newVal {
                    phoneInput = digits
                  }
                  errorText = ""
                }

              if let net = detectedNetwork {
                Text(net.name)
                  .font(.system(size: 10, weight: .heavy))
                  .foregroundColor(net.color)
                  .padding(.horizontal, 8)
                  .padding(.vertical, 4)
                  .background(net.color.opacity(0.14))
                  .clipShape(Capsule())
              }

              if !phoneInput.isEmpty {
                Button {
                  phoneInput = ""
                  errorText = ""
                } label: {
                  Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
                }
              }
            }
            .padding(12)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
              RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(errorText.isEmpty ? Color.primary.opacity(0.08) : Color.red.opacity(0.7), lineWidth: 1.2)
            )

            if !errorText.isEmpty {
              Text(errorText)
                .font(.caption.weight(.semibold))
                .foregroundColor(.red)
                .padding(.leading, 6)
            }
          }
          .padding(.top, 8)

          Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            let norm = normalizedPhone()
            guard norm.count == 11 else {
              errorText = "Please enter a valid 11-digit Nigerian phone number."
              UINotificationFeedbackGenerator().notificationOccurred(.error)
              return
            }
            loading = true
            errorText = ""
            onContinue(norm) { err in
              loading = false
              errorText = err
              UINotificationFeedbackGenerator().notificationOccurred(.error)
            }
          } label: {
            HStack(spacing: 8) {
              if loading {
                ProgressView().tint(.white)
              } else {
                Text("Continue")
                  .font(.headline.weight(.bold))
                Image(systemName: "arrow.right")
                  .font(.body.weight(.bold))
              }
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
          .disabled(loading)

          HStack(spacing: 6) {
            Image(systemName: "lock.fill")
              .font(.caption2)
            Text("Fast, secure & automated delivery")
              .font(.caption)
          }
          .foregroundColor(.secondary)
          .padding(.top, 4)

          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            showSupportSheet = true
          } label: {
            HStack(spacing: 6) {
              Image(systemName: "headphones")
                .font(.caption.weight(.bold))
              Text("Need help? Chat with Support")
                .font(.caption.weight(.bold))
            }
            .foregroundColor(accent)
          }
          .padding(.top, 2)

          Spacer(minLength: 24)
        }
        .padding(.horizontal, 24)
      }
    }
    .onAppear {
      if phoneInput.isEmpty && !initialPhone.isEmpty {
        phoneInput = initialPhone.filter { $0.isNumber }
      }
    }
    .sheet(isPresented: $showSupportSheet) {
      NativeSupportSheetView(
        appName: appName,
        whatsapp: supportWhatsApp,
        email: supportEmail,
        phone: supportPhone,
        onDismiss: { showSupportSheet = false }
      )
    }
  }
}

private struct NativePasswordLoginView: View {
  let phone: String
  let firstName: String
  let accent: Color
  let logoImage: UIImage?
  let onSignIn: (String, @escaping (String) -> Void) -> Void
  let onChangePhone: () -> Void
  let onForgotPassword: () -> Void

  @State private var password = ""
  @State private var obscure = true
  @State private var loading = false
  @State private var errorText = ""

  var body: some View {
    ZStack {
      Color(.systemGroupedBackground).ignoresSafeArea()
      Circle()
        .fill(accent.opacity(0.10))
        .frame(width: 300, height: 300)
        .blur(radius: 50)
        .offset(x: -90, y: -250)

      VStack(alignment: .leading, spacing: 20) {
        HStack {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onChangePhone()
          } label: {
            Image(systemName: "chevron.left")
              .font(.body.weight(.bold))
              .foregroundColor(.primary)
              .frame(width: 40, height: 40)
              .background(Color(.secondarySystemGroupedBackground))
              .clipShape(Circle())
          }
          Spacer()
          if let logo = logoImage {
            Image(uiImage: logo)
              .resizable()
              .aspectRatio(contentMode: .fit)
              .frame(width: 36, height: 36)
              .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
          }
        }
        .padding(.top, 8)

        VStack(alignment: .leading, spacing: 6) {
          Text(firstName.isEmpty ? "Welcome back" : "Welcome back, \(firstName)")
            .font(.system(size: 28, weight: .heavy, design: .rounded))
          Text("Enter your password to sign in.")
            .font(.subheadline)
            .foregroundColor(.secondary)
        }

        // Phone Pill
        HStack {
          Image(systemName: "phone.fill")
            .font(.caption)
            .foregroundColor(.secondary)
          Text(phone)
            .font(.subheadline.weight(.bold))
          Spacer()
          Button("Change") {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onChangePhone()
          }
          .font(.subheadline.weight(.bold))
          .foregroundColor(accent)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

        // Password Input
        VStack(alignment: .leading, spacing: 8) {
          Text("PASSWORD")
            .font(.caption2.weight(.bold))
            .tracking(1.0)
            .foregroundColor(accent)

          HStack {
            Image(systemName: "lock.fill")
              .foregroundColor(accent)
            Group {
              if obscure {
                SecureField("Enter your password", text: $password)
              } else {
                TextField("Enter your password", text: $password)
              }
            }
            .font(.body)
            .autocapitalization(.none)
            .disableAutocorrection(true)

            Button {
              obscure.toggle()
            } label: {
              Image(systemName: obscure ? "eye.slash.fill" : "eye.fill")
                .foregroundColor(.secondary)
            }
          }
          .padding(14)
          .background(Color(.secondarySystemGroupedBackground))
          .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
              .stroke(errorText.isEmpty ? accent.opacity(0.45) : Color.red.opacity(0.75), lineWidth: 1.4)
          )

          if !errorText.isEmpty {
            Text(errorText)
              .font(.caption.weight(.semibold))
              .foregroundColor(.red)
          }
        }

        HStack {
          Spacer()
          Button("Forgot password?") {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onForgotPassword()
          }
          .font(.subheadline.weight(.bold))
          .foregroundColor(accent)
        }

        Button {
          UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          guard !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorText = "Please enter your password."
            return
          }
          loading = true
          errorText = ""
          onSignIn(password) { err in
            loading = false
            errorText = err
          }
        } label: {
          HStack(spacing: 8) {
            if loading {
              ProgressView().tint(.white)
            } else {
              Text("Sign In")
                .font(.headline.weight(.bold))
              Image(systemName: "arrow.right")
                .font(.body.weight(.bold))
            }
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
        .disabled(loading)

        Spacer()
      }
      .padding(.horizontal, 24)
    }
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
              .clipShape(RoundedRectangle(cornerRadius: state.isYaskuStyle ? 14 : 23, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: state.isYaskuStyle ? 14 : 23, style: .continuous).stroke(Color.primary.opacity(0.08), lineWidth: 1)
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
  let hasBiometrics: Bool
  let biometricLabel: String
  let initialError: String
  let accent: Color
  let logoImage: UIImage?
  let onComplete: (String) -> Void
  let onForgot: () -> Void
  let onCancel: () -> Void

  @State private var pin = ""
  @State private var bioError = ""

  private var biometricIcon: String {
    biometricLabel.lowercased().contains("face") ? "faceid" : "touchid"
  }

  private func triggerBiometric() {
    let ctx = LAContext()
    var authError: NSError?
    guard ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &authError) else {
      bioError = authError?.localizedDescription ?? "\(biometricLabel) unavailable."
      return
    }
    ctx.evaluatePolicy(
      .deviceOwnerAuthenticationWithBiometrics,
      localizedReason: "Confirm purchase with \(biometricLabel)"
    ) { success, err in
      DispatchQueue.main.async {
        if success {
          UINotificationFeedbackGenerator().notificationOccurred(.success)
          onComplete("__BIOMETRIC__")
        } else if let err = err {
          bioError = err.localizedDescription
        }
      }
    }
  }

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

        let displayError = !bioError.isEmpty ? bioError : initialError
        if !displayError.isEmpty {
          Text(displayError)
            .font(.caption.weight(.semibold))
            .foregroundColor(.red)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
        }

        Spacer(minLength: 4)

        NativePinKeypad(
          showBiometric: hasBiometrics,
          biometricIcon: biometricIcon,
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
          onBiometric: {
            triggerBiometric()
          }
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

struct NativeBankAccount: Identifiable {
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


// MARK: - Native SwiftUI Homepage (PlatformView)

struct NativeHomeTransaction: Identifiable {
  let id: String
  let index: Int
  let title: String
  let subtitle: String
  let amount: String
  let date: String
  let isCredit: Bool
  let category: String
}

struct NativeHomeServiceItem: Identifiable {
  let id: String
  let label: String
  let icon: String
  let iconColor: Color
  let bgLight: Color
  let bgDark: Color
  let action: String
}

final class NativeHomeState: ObservableObject {
  @Published var appName: String = "VTU"
  @Published var appVersion: String = "1.3.0"
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false

  @Published var firstName: String = "User"
  @Published var initials: String = "U"
  @Published var profileImageUrl: String = ""
  @Published var roleBadge: String = "" // DEV, AGENT, ADMIN, or ""
  @Published var unreadCount: Int = 0

  @Published var balanceFormatted: String = "₦0.00"
  @Published var hideBalance: Bool = false
  @Published var balanceDiffText: String = ""
  @Published var balanceDiffPositive: Bool = true
  @Published var isLoadingWallet: Bool = false

  @Published var accounts: [NativeBankAccount] = []
  @Published var activeAccountIndex: Int = 0

  @Published var enableData: Bool = true
  @Published var enableAirtime: Bool = true
  @Published var enableElectricity: Bool = true
  @Published var enableCableTv: Bool = true
  @Published var enableExamPins: Bool = false
  @Published var enableReferrals: Bool = false
  @Published var enableOpayFund: Bool = true
  @Published var referralCode: String = ""

  @Published var updateBannerTitle: String = ""
  @Published var updateBannerMessage: String = ""
  @Published var headerNoticeId: String = ""
  @Published var headerNoticeTitle: String = ""
  @Published var headerNoticeMessage: String = ""
  @Published var headerNoticeLevel: String = "info"
  @Published var banners: [[String: Any]] = []

  @Published var isLoadingTx: Bool = false
  @Published var transactions: [NativeHomeTransaction] = []

  var accent: Color { Color(hexString: primaryHex) }
  var isKullomaStyle: Bool { appName.lowercased().contains("kulloma") }
  var isMzStyle: Bool { appName.lowercased().contains("mz") }
  var isYaskuStyle: Bool { appName.lowercased().contains("yasku") }

  var activeAccount: NativeBankAccount? {
    guard !accounts.isEmpty else { return nil }
    return accounts[activeAccountIndex % accounts.count]
  }

  var quickServices: [NativeHomeServiceItem] {
    var items: [NativeHomeServiceItem] = []
    if enableData {
      items.append(NativeHomeServiceItem(
        id: "data",
        label: "Data",
        icon: "wifi",
        iconColor: Color(hexString: "#1D61F2"),
        bgLight: Color(hexString: "#EFF6FF"),
        bgDark: Color(hexString: "#1D61F2").opacity(0.20),
        action: "openData"
      ))
    }
    if enableAirtime {
      items.append(NativeHomeServiceItem(
        id: "airtime",
        label: "Airtime",
        icon: "iphone",
        iconColor: Color(hexString: "#16A34A"),
        bgLight: Color(hexString: "#F0FDF4"),
        bgDark: Color(hexString: "#16A34A").opacity(0.20),
        action: "openAirtime"
      ))
    }
    if enableElectricity {
      items.append(NativeHomeServiceItem(
        id: "electricity",
        label: "Electricity",
        icon: "bolt.fill",
        iconColor: Color(hexString: "#EA580C"),
        bgLight: Color(hexString: "#FFF7ED"),
        bgDark: Color(hexString: "#EA580C").opacity(0.20),
        action: "openElectricity"
      ))
    }
    if enableCableTv {
      items.append(NativeHomeServiceItem(
        id: "cable",
        label: "Cable TV",
        icon: "tv.fill",
        iconColor: Color(hexString: "#7C3AED"),
        bgLight: Color(hexString: "#F5F3FF"),
        bgDark: Color(hexString: "#7C3AED").opacity(0.20),
        action: "openCable"
      ))
    }
    if enableExamPins && items.count < 4 {
      items.append(NativeHomeServiceItem(
        id: "exam",
        label: "Exam PINs",
        icon: "graduationcap.fill",
        iconColor: Color(hexString: "#DC2626"),
        bgLight: Color(hexString: "#FEF2F2"),
        bgDark: Color(hexString: "#DC2626").opacity(0.20),
        action: "openExam"
      ))
    }
    return items
  }

  func apply(_ dict: [String: Any]) {
    if let v = dict["appName"] as? String { appName = v }
    if let v = dict["appVersion"] as? String { appVersion = v }
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }

    if let v = dict["firstName"] as? String, !v.isEmpty { firstName = v }
    if let v = dict["initials"] as? String, !v.isEmpty { initials = v }
    if let v = dict["profileImageUrl"] as? String { profileImageUrl = v }
    if let v = dict["roleBadge"] as? String { roleBadge = v }
    if let v = dict["unreadCount"] as? Int { unreadCount = v }

    if let v = dict["balanceFormatted"] as? String { balanceFormatted = v }
    if let v = dict["hideBalance"] as? Bool { hideBalance = v }
    if let v = dict["balanceDiffText"] as? String { balanceDiffText = v }
    if let v = dict["balanceDiffPositive"] as? Bool { balanceDiffPositive = v }
    if let v = dict["isLoadingWallet"] as? Bool { isLoadingWallet = v }

    if let rawAccounts = dict["accounts"] as? [[String: Any]] {
      accounts = rawAccounts.compactMap { item in
        let bank = (item["bank_name"] as? String ?? "Bank").trimmingCharacters(in: .whitespacesAndNewlines)
        let num = (item["account_number"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let name = (item["account_name"] as? String ?? appName).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !num.isEmpty else { return nil }
        return NativeBankAccount(bankName: bank, accountNumber: num, accountName: name)
      }
      if activeAccountIndex >= accounts.count { activeAccountIndex = 0 }
    }

    if let v = dict["enableData"] as? Bool { enableData = v }
    if let v = dict["enableAirtime"] as? Bool { enableAirtime = v }
    if let v = dict["enableElectricity"] as? Bool { enableElectricity = v }
    if let v = dict["enableCableTv"] as? Bool { enableCableTv = v }
    if let v = dict["enableExamPins"] as? Bool { enableExamPins = v }
    if let v = dict["enableReferrals"] as? Bool { enableReferrals = v }
    if let v = dict["enableOpayFund"] as? Bool { enableOpayFund = v }
    if let v = dict["referralCode"] as? String { referralCode = v }

    if let v = dict["updateBannerTitle"] as? String { updateBannerTitle = v }
    if let v = dict["updateBannerMessage"] as? String { updateBannerMessage = v }
    if let v = dict["headerNoticeId"] as? String { headerNoticeId = v }
    if let v = dict["headerNoticeTitle"] as? String { headerNoticeTitle = v }
    if let v = dict["headerNoticeMessage"] as? String { headerNoticeMessage = v }
    if let v = dict["headerNoticeLevel"] as? String { headerNoticeLevel = v }
    if let v = dict["banners"] as? [[String: Any]] { banners = v }

    if let v = dict["isLoadingTx"] as? Bool { isLoadingTx = v }
    if let rawTx = dict["transactions"] as? [[String: Any]] {
      transactions = rawTx.enumerated().map { idx, item in
        let id = (item["id"] as? String) ?? "\(idx)"
        return NativeHomeTransaction(
          id: id,
          index: idx,
          title: (item["title"] as? String) ?? "Transaction",
          subtitle: (item["subtitle"] as? String) ?? "",
          amount: (item["amount"] as? String) ?? "₦0",
          date: (item["date"] as? String) ?? "",
          isCredit: (item["isCredit"] as? Bool) ?? false,
          category: (item["category"] as? String) ?? "general"
        )
      }
    }
  }
}

final class NativeHomeViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeHomePlatformView(
      frame: frame,
      viewId: viewId,
      arguments: args,
      messenger: messenger
    )
  }
}

private struct NativeHomeBannerCarousel: View {
  let banners: [[String: Any]]
  let accent: Color
  let isDark: Bool
  let onTap: ([String: Any]) -> Void

  @State private var currentIndex: Int = 0
  private let timer = Timer.publish(every: 4.0, on: .main, in: .common).autoconnect()

  var body: some View {
    VStack(spacing: 8) {
      TabView(selection: $currentIndex) {
        ForEach(Array(banners.enumerated()), id: \.offset) { idx, banner in
          let imgUrl = (banner["imageUrl"] as? String) ?? ""
          let title = (banner["title"] as? String) ?? ""
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onTap(banner)
          } label: {
            ZStack(alignment: .bottomLeading) {
              if let url = URL(string: imgUrl) {
                AsyncImage(url: url) { phase in
                  switch phase {
                  case .success(let image):
                    image
                      .resizable()
                      .scaledToFill()
                  default:
                    LinearGradient(
                      colors: [accent.opacity(0.18), accent.opacity(0.06)],
                      startPoint: .topLeading,
                      endPoint: .bottomTrailing
                    )
                    .overlay(ProgressView().tint(accent))
                  }
                }
              }
              if !title.isEmpty {
                LinearGradient(
                  colors: [.clear, Color.black.opacity(0.62)],
                  startPoint: .top,
                  endPoint: .bottom
                )
                .frame(height: 58)
                .overlay(alignment: .bottomLeading) {
                  Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 10)
                }
              }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 142)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
              RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(isDark ? 0.12 : 0.06), lineWidth: 1)
            )
          }
          .buttonStyle(NativeSpringButtonStyle())
          .tag(idx)
        }
      }
      .tabViewStyle(.page(indexDisplayMode: .never))
      .frame(height: 142)

      if banners.count > 1 {
        HStack(spacing: 6) {
          ForEach(0..<banners.count, id: \.self) { idx in
            Capsule()
              .fill(idx == currentIndex ? accent : Color.secondary.opacity(0.28))
              .frame(width: idx == currentIndex ? 18 : 6, height: 6)
              .animation(.spring(response: 0.35, dampingFraction: 0.75), value: currentIndex)
          }
        }
      }
    }
    .onReceive(timer) { _ in
      guard banners.count > 1 else { return }
      withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
        currentIndex = (currentIndex + 1) % banners.count
      }
    }
  }
}

final class NativeHomePlatformView: NSObject, FlutterPlatformView {
  private let state = NativeHomeState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeHomeView>

  init(
    frame: CGRect,
    viewId: Int64,
    arguments args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    self.channel = FlutterMethodChannel(
      name: "com.vtu.native_ios/home_view_\(viewId)",
      binaryMessenger: messenger
    )
    if let dict = args as? [String: Any] {
      self.state.apply(dict)
    }

    let capturedChannel = self.channel
    let rootView = NativeHomeView(
      state: self.state,
      onAction: { action, extra in
        var payload = extra
        payload["name"] = action
        capturedChannel.invokeMethod("action", arguments: payload)
      },
      onRefresh: {
        await withCheckedContinuation { continuation in
          capturedChannel.invokeMethod("refresh", arguments: nil) { _ in
            continuation.resume()
          }
        }
      }
    )

    self.hostingController = UIHostingController(rootView: rootView)
    super.init()

    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]

    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.22)) {
            self?.state.apply(dict)
          }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView {
    return hostingController.view
  }
}

private struct NativeSpringButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
      .opacity(configuration.isPressed ? 0.92 : 1.0)
      .animation(.spring(response: 0.28, dampingFraction: 0.7), value: configuration.isPressed)
  }
}

struct NativeHomeView: View {
  @ObservedObject var state: NativeHomeState
  let onAction: (String, [String: Any]) -> Void
  let onRefresh: () async -> Void

  @State private var copiedAccount: Bool = false

  private var bgColor: Color {
    state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7")
  }

  private var cardBg: Color {
    state.isDark ? Color(hexString: "#172033") : Color.white
  }

  private var hairline: Color {
    state.isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)
  }

  private var primaryText: Color {
    state.isDark ? Color.white : Color(hexString: "#0F172A")
  }

  private var secondaryText: Color {
    state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B")
  }

  var body: some View {
    ZStack(alignment: .top) {
      bgColor.ignoresSafeArea()

      VStack(spacing: 0) {
        headerBar
          .padding(.horizontal, 16)
          .padding(.top, 8)
          .padding(.bottom, 10)
          .background(bgColor.opacity(0.95))

        ScrollView(.vertical, showsIndicators: false) {
          LazyVStack(spacing: 16) {
            if !state.updateBannerTitle.isEmpty {
              updateBannerCard
            }

            if !state.headerNoticeTitle.isEmpty || !state.headerNoticeMessage.isEmpty {
              let noticeColor: Color = {
                switch state.headerNoticeLevel.lowercased() {
                case "success": return Color(hexString: "#10B981")
                case "warning": return Color(hexString: "#D97706")
                case "critical": return Color(hexString: "#EF4444")
                default: return state.accent
                }
              }()
              HStack(spacing: 10) {
                ZStack {
                  RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(noticeColor.opacity(0.14))
                    .frame(width: 32, height: 32)
                  Image(systemName: "megaphone.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(noticeColor)
                }
                VStack(alignment: .leading, spacing: 2) {
                  if !state.headerNoticeTitle.isEmpty {
                    Text(state.headerNoticeTitle)
                      .font(.system(size: 13, weight: .bold, design: .rounded))
                      .foregroundColor(primaryText)
                      .lineLimit(1)
                  }
                  if !state.headerNoticeMessage.isEmpty {
                    Text(state.headerNoticeMessage)
                      .font(.system(size: 12, design: .rounded))
                      .foregroundColor(secondaryText)
                      .lineLimit(2)
                  }
                }
                Spacer(minLength: 4)
                if !state.headerNoticeId.isEmpty {
                  Button {
                    onAction("dismissHeaderNotice", ["id": state.headerNoticeId])
                  } label: {
                    Image(systemName: "xmark")
                      .font(.system(size: 11, weight: .bold))
                      .foregroundColor(secondaryText)
                      .frame(width: 26, height: 26)
                  }
                }
              }
              .padding(.horizontal, 12)
              .padding(.vertical, 10)
              .background(noticeColor.opacity(state.isDark ? 0.16 : 0.08))
              .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                  .stroke(noticeColor.opacity(0.26), lineWidth: 1)
              )
            }

            walletHeroCard

            if !state.quickServices.isEmpty {
              quickServicesCard
            }

            if state.enableReferrals && !state.referralCode.isEmpty {
              referralCard
            }

            if !state.banners.isEmpty {
              NativeHomeBannerCarousel(
                banners: state.banners,
                accent: state.accent,
                isDark: state.isDark,
                onTap: { banner in
                  onAction("openBanner", banner)
                }
              )
            }

            recentTransactionsSection

            supportCard

            Text("\(state.appName) v\(state.appVersion) • SECURE & TRUSTED")
              .font(.system(size: 10, weight: .bold, design: .rounded))
              .tracking(1.1)
              .foregroundColor(secondaryText.opacity(0.55))
              .padding(.top, 4)

            Spacer().frame(height: 104)
          }
          .padding(.horizontal, 16)
          .padding(.top, 6)
        }
        .refreshable {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          await onRefresh()
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  // MARK: - Header

  private var headerBar: some View {
    HStack(spacing: 12) {
      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("openProfile", [:])
      } label: {
        ZStack {
          Circle()
            .fill(
              LinearGradient(
                colors: [state.accent, state.accent.opacity(0.78)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
              )
            )
            .frame(width: 44, height: 44)
          if let url = URL(string: state.profileImageUrl), !state.profileImageUrl.isEmpty {
            AsyncImage(url: url) { image in
              image.resizable().scaledToFill()
            } placeholder: {
              Text(state.initials)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            }
            .frame(width: 44, height: 44)
            .clipShape(Circle())
            .id(state.profileImageUrl)
          } else {
            Text(state.initials)
              .font(.system(size: 16, weight: .bold, design: .rounded))
              .foregroundColor(.white)
          }
        }
      }
      .buttonStyle(NativeSpringButtonStyle())

      VStack(alignment: .leading, spacing: 2) {
        Text("Hi, \(state.firstName)")
          .font(.system(size: 19, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
          .lineLimit(1)

        HStack(spacing: 4) {
          Text(roleSubtitle)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundColor(secondaryText)
            .lineLimit(1)

          Image(systemName: "checkmark.seal.fill")
            .font(.system(size: 11))
            .foregroundColor(roleColor)

          if !state.roleBadge.isEmpty {
            Text(state.roleBadge)
              .font(.system(size: 8.5, weight: .black, design: .rounded))
              .foregroundColor(roleColor)
              .padding(.horizontal, 5)
              .padding(.vertical, 1.5)
              .background(roleColor.opacity(0.14))
              .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
          }
        }
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("openNotifications", [:])
      } label: {
        ZStack(alignment: .topTrailing) {
          Circle()
            .fill(cardBg)
            .frame(width: 40, height: 40)
            .overlay(Circle().stroke(hairline, lineWidth: 1))
            .shadow(color: .black.opacity(state.isDark ? 0.25 : 0.05), radius: 8, y: 2)
            .overlay(
              Image(systemName: "bell.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(primaryText)
            )

          if state.unreadCount > 0 {
            Text(state.unreadCount > 9 ? "9+" : "\(state.unreadCount)")
              .font(.system(size: 9.5, weight: .bold))
              .foregroundColor(.white)
              .padding(.horizontal, 4.5)
              .padding(.vertical, 1.5)
              .background(Color.red)
              .clipShape(Capsule())
              .offset(x: 3, y: -3)
          }
        }
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  private var roleSubtitle: String {
    switch state.roleBadge {
    case "DEV": return "\(state.appName) Developer"
    case "AGENT": return "\(state.appName) Agent"
    case "ADMIN": return "\(state.appName) Admin"
    default: return state.appName
    }
  }

  private var roleColor: Color {
    switch state.roleBadge {
    case "AGENT": return Color(hexString: "#F59E0B")
    case "ADMIN": return Color(hexString: "#8B5CF6")
    default: return state.accent
    }
  }

  // MARK: - Optional Update Banner

  private var updateBannerCard: some View {
    Button {
      UIImpactFeedbackGenerator(style: .light).impactOccurred()
      onAction("openUpdate", [:])
    } label: {
      HStack(spacing: 12) {
        Image(systemName: "sparkles")
          .font(.system(size: 16, weight: .bold))
          .foregroundColor(.white)
          .frame(width: 34, height: 34)
          .background(state.accent)
          .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

        VStack(alignment: .leading, spacing: 2) {
          Text(state.updateBannerTitle)
            .font(.system(size: 13.5, weight: .bold, design: .rounded))
            .foregroundColor(primaryText)
          if !state.updateBannerMessage.isEmpty {
            Text(state.updateBannerMessage)
              .font(.system(size: 11.5))
              .foregroundColor(secondaryText)
              .lineLimit(1)
          }
        }
        Spacer()
        Image(systemName: "chevron.right")
          .font(.system(size: 12, weight: .bold))
          .foregroundColor(secondaryText)
      }
      .padding(14)
      .background(cardBg)
      .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
      .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(state.accent.opacity(0.22), lineWidth: 1))
    }
    .buttonStyle(NativeSpringButtonStyle())
  }

  // MARK: - Wallet Hero Card

  private var walletHeroCard: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(alignment: .top) {
        VStack(alignment: .leading, spacing: 6) {
          HStack(spacing: 6) {
            Text("AVAILABLE BALANCE")
              .font(.system(size: 10.5, weight: .bold, design: .rounded))
              .tracking(0.8)
              .foregroundColor(
                (state.isKullomaStyle || state.isMzStyle)
                  ? Color.white.opacity(0.82)
                  : secondaryText
              )

            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("toggleHideBalance", [:])
            } label: {
              Image(systemName: state.hideBalance ? "eye.slash.fill" : "eye.fill")
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundColor(
                  (state.isKullomaStyle || state.isMzStyle)
                    ? Color.white.opacity(0.82)
                    : secondaryText
                )
            }
          }

          HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(state.hideBalance ? "••••••" : state.balanceFormatted)
              .font(.system(size: 31, weight: .heavy, design: .rounded))
              .monospacedDigit()
              .foregroundColor((state.isKullomaStyle || state.isMzStyle) ? .white : primaryText)
              .minimumScaleFactor(0.7)
              .lineLimit(1)

            if !state.balanceDiffText.isEmpty && !state.hideBalance {
              Text(state.balanceDiffText)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(state.balanceDiffPositive ? .green : .red)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background((state.balanceDiffPositive ? Color.green : Color.red).opacity(0.14))
                .clipShape(Capsule())
                .transition(.scale.combined(with: .opacity))
            }
          }
        }

        Spacer()

        if state.isLoadingWallet {
          ProgressView()
            .scaleEffect(0.8)
        }
      }

      if let acc = state.activeAccount {
        virtualAccountCard(acc)
      } else {
        activateAccountCard
      }

      HStack(spacing: 8) {
        Button {
          UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          onAction("openFundWallet", [:])
        } label: {
          HStack(spacing: 4) {
            Image(systemName: "plus")
              .font(.system(size: 13, weight: .bold))
            Text("Add Money")
              .font(.system(size: 13, weight: .bold, design: .rounded))
              .lineLimit(1)
              .minimumScaleFactor(0.85)
          }
          .foregroundColor(
            state.isKullomaStyle
              ? Color(hexString: "#1E3A8A")
              : .white
          )
          .frame(maxWidth: .infinity)
          .frame(height: 46)
          .background(
            state.isKullomaStyle
              ? AnyShapeStyle(Color.white)
              : state.isMzStyle
                ? AnyShapeStyle(Color(hexString: "#0EA5E9"))
                : state.isYaskuStyle
                  ? AnyShapeStyle(Color(hexString: "#0B1B32"))
                  : AnyShapeStyle(
                      LinearGradient(
                        colors: [state.accent, state.accent.opacity(0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                      )
                    )
          )
          .clipShape(RoundedRectangle(cornerRadius: state.isYaskuStyle ? 14 : 23, style: .continuous))
          .shadow(
            color: (state.isKullomaStyle
                ? Color.black
                : (state.isMzStyle ? Color(hexString: "#0EA5E9") : state.accent))
              .opacity(state.isKullomaStyle ? 0.14 : 0.28),
            radius: 10,
            y: 4
          )
        }
        .buttonStyle(NativeSpringButtonStyle())

        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          onAction("openTransfer", [:])
        } label: {
          HStack(spacing: 4) {
            Image(systemName: "paperplane.fill")
              .font(.system(size: 12, weight: .semibold))
            Text("Transfer")
              .font(.system(size: 13, weight: .bold, design: .rounded))
              .lineLimit(1)
              .minimumScaleFactor(0.85)
          }
          .foregroundColor(
            (state.isKullomaStyle || state.isMzStyle)
              ? .white
              : (state.isYaskuStyle ? Color(hexString: "#0891B2") : state.accent)
          )
          .frame(maxWidth: .infinity)
          .frame(height: 46)
          .background(
            (state.isKullomaStyle || state.isMzStyle)
              ? Color.white.opacity(0.14)
              : (state.isYaskuStyle
                  ? Color(hexString: "#06B6D4").opacity(state.isDark ? 0.18 : 0.10)
                  : state.accent.opacity(state.isDark ? 0.18 : 0.10))
          )
          .clipShape(RoundedRectangle(cornerRadius: state.isYaskuStyle ? 14 : 23, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: state.isYaskuStyle ? 14 : 23, style: .continuous)
              .stroke(
                (state.isKullomaStyle || state.isMzStyle)
                  ? Color.white.opacity(0.24)
                  : (state.isYaskuStyle
                      ? Color(hexString: "#06B6D4").opacity(0.35)
                      : state.accent.opacity(state.isDark ? 0.28 : 0.0)),
                lineWidth: 1
              )
          )
        }
        .buttonStyle(NativeSpringButtonStyle())

        if state.enableOpayFund {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onAction("openOpayFund", [:])
          } label: {
            ZStack(alignment: .topTrailing) {
              NativeOpayLogoMark(
                ringSize: 16,
                textColor: (state.isKullomaStyle || state.isMzStyle) ? .white : (state.isDark ? .white : Color(hexString: "#0E1B3A"))
              )
              .frame(maxWidth: .infinity)
              .frame(height: 46)
              .background(
                (state.isKullomaStyle || state.isMzStyle)
                  ? Color.white.opacity(0.14)
                  : (state.isDark
                      ? Color.white.opacity(0.08)
                      : Color(hexString: "#00C48C").opacity(0.11))
              )
              .clipShape(RoundedRectangle(cornerRadius: state.isYaskuStyle ? 14 : 23, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: state.isYaskuStyle ? 14 : 23, style: .continuous).stroke(
                  (state.isKullomaStyle || state.isMzStyle)
                    ? Color.white.opacity(0.24)
                    : Color(hexString: "#00C48C").opacity(state.isDark ? 0.28 : 0.18),
                  lineWidth: 1
                )
              )

              Circle()
                .fill(state.accent)
                .frame(width: 6, height: 6)
                .offset(x: -7, y: 6)
            }
          }
          .buttonStyle(NativeSpringButtonStyle())
        }
      }
    }
    .padding(18)
    .background(
      Group {
        if state.isKullomaStyle {
          LinearGradient(
            colors: [Color(hexString: "#0A1F5C"), Color(hexString: "#1E3A8A"), Color(hexString: "#2563EB")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          )
        } else if state.isMzStyle {
          LinearGradient(
            colors: [Color(hexString: "#071124"), Color(hexString: "#0F172A"), Color(hexString: "#13223D")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          )
        } else {
          ZStack(alignment: .topTrailing) {
            cardBg
            RadialGradient(
              colors: [state.accent.opacity(state.isDark ? 0.20 : 0.08), .clear],
              center: .topTrailing,
              startRadius: 10,
              endRadius: 210
            )
          }
        }
      }
    )
    .clipShape(RoundedRectangle(cornerRadius: state.isMzStyle ? 18 : 24, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: state.isMzStyle ? 18 : 24, style: .continuous)
        .stroke(
          state.isMzStyle
            ? Color(hexString: "#0EA5E9").opacity(0.35)
            : state.isYaskuStyle
              ? Color(hexString: "#06B6D4").opacity(state.isDark ? 0.35 : 0.28)
              : (state.isKullomaStyle ? Color.white.opacity(0.14) : hairline),
          lineWidth: (state.isMzStyle || state.isYaskuStyle) ? 1.4 : 1
        )
    )
    .shadow(
      color: (state.isKullomaStyle
          ? Color(hexString: "#1D4ED8")
          : (state.isMzStyle ? Color(hexString: "#0A2540") : Color.black))
        .opacity(state.isKullomaStyle ? 0.26 : (state.isMzStyle ? 0.28 : (state.isDark ? 0.30 : 0.045))),
      radius: (state.isKullomaStyle || state.isMzStyle) ? 20 : 16,
      y: (state.isKullomaStyle || state.isMzStyle) ? 8 : 6
    )
  }

  private func bankBadgeColors(for bankName: String) -> (String, Color, Color) {
    let lower = bankName.lowercased()
    if lower.contains("palmpay") {
      return ("PalmPay", Color(hexString: "#7E22CE"), Color(hexString: "#F3E8FF"))
    } else if lower.contains("moniepoint") || lower.contains("monnify") {
      return ("Moniepoint", Color(hexString: "#1D4ED8"), Color(hexString: "#EFF6FF"))
    } else if lower.contains("safehaven") || lower.contains("safe haven") {
      return ("Safe Haven", Color(hexString: "#047857"), Color(hexString: "#ECFDF5"))
    } else if lower.contains("9psb") || lower.contains("9 payment") {
      return ("9PSB", Color(hexString: "#BE123C"), Color(hexString: "#FFF1F2"))
    } else if lower.contains("titan") || lower.contains("paystack") {
      return ("Paystack Titan", Color(hexString: "#0284C7"), Color(hexString: "#F0F9FF"))
    }
    let short = bankName.split(separator: " ").first.map(String.init) ?? bankName
    return (short, Color(hexString: "#475569"), Color(hexString: "#F1F5F9"))
  }

  private func formatAccountNumber(_ num: String) -> String {
    let digits = num.filter { $0.isNumber }
    if digits.count == 10 {
      let a = digits.prefix(3)
      let b = digits.dropFirst(3).prefix(3)
      let c = digits.dropFirst(6)
      return "\(a) \(b) \(c)"
    }
    return num
  }

  private func virtualAccountCard(_ acc: NativeBankAccount) -> some View {
    let (shortName, fg, bgLight) = bankBadgeColors(for: acc.bankName)
    let badgeBg = state.isDark ? fg.opacity(0.24) : bgLight
    let badgeFg = state.isDark ? fg.opacity(0.95) : fg

    return VStack(alignment: .leading, spacing: 10) {
      HStack(alignment: .center) {
        VStack(alignment: .leading, spacing: 3) {
          Text("VIRTUAL ACCOUNT NUMBER")
            .font(.system(size: 9.5, weight: .bold, design: .rounded))
            .tracking(0.8)
            .foregroundColor(secondaryText)

          HStack(spacing: 8) {
            Text(formatAccountNumber(acc.accountNumber))
              .font(.system(size: 18.5, weight: .heavy, design: .monospaced))
              .foregroundColor(primaryText)

            Button {
              UIPasteboard.general.string = acc.accountNumber
              UINotificationFeedbackGenerator().notificationOccurred(.success)
              withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                copiedAccount = true
              }
              DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                withAnimation { copiedAccount = false }
              }
              onAction("copiedAccount", ["accountNumber": acc.accountNumber])
            } label: {
              Image(systemName: copiedAccount ? "checkmark.circle.fill" : "doc.on.doc")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(copiedAccount ? .green : state.accent)
            }
          }
        }

        Spacer()

        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          if state.accounts.count > 1 {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
              state.activeAccountIndex = (state.activeAccountIndex + 1) % state.accounts.count
            }
          } else {
            onAction("openFundWallet", [:])
          }
        } label: {
          HStack(spacing: 5) {
            Circle()
              .fill(badgeFg)
              .frame(width: 6.5, height: 6.5)
            Text(shortName)
              .font(.system(size: 11.5, weight: .bold, design: .rounded))
              .foregroundColor(badgeFg)
            if state.accounts.count > 1 {
              Image(systemName: "arrow.left.arrow.right")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(badgeFg)
            }
          }
          .padding(.horizontal, 10)
          .padding(.vertical, 6)
          .background(badgeBg)
          .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(NativeSpringButtonStyle())
      }

      Divider().opacity(0.45)

      HStack {
        Text("BANK: ")
          .font(.system(size: 10.5, weight: .heavy, design: .rounded))
          .foregroundColor(secondaryText)
        + Text(acc.bankName)
          .font(.system(size: 10.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)

        Spacer()

        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          onAction("openFundWallet", [:])
        } label: {
          HStack(spacing: 3) {
            Text(state.accounts.count > 1 ? "All banks (\(state.accounts.count))" : "Instant credit")
              .font(.system(size: 10.5, weight: .bold, design: .rounded))
            Image(systemName: "arrow.right")
              .font(.system(size: 9.5, weight: .bold))
          }
          .foregroundColor(state.accent)
        }
      }
      .lineLimit(1)
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 12)
    .background(state.isDark ? Color(hexString: "#0F172A").opacity(0.65) : Color(hexString: "#F8FAFC"))
    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(hairline, lineWidth: 1))
  }

  private var activateAccountCard: some View {
    Button {
      UIImpactFeedbackGenerator(style: .light).impactOccurred()
      onAction("activateAccount", [:])
    } label: {
      HStack(spacing: 12) {
        Image(systemName: "building.columns.fill")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(Color(hexString: "#D97706"))
          .frame(width: 38, height: 38)
          .background(Color(hexString: "#F59E0B").opacity(0.15))
          .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

        VStack(alignment: .leading, spacing: 2) {
          Text("Activate Virtual Account")
            .font(.system(size: 13.5, weight: .bold, design: .rounded))
            .foregroundColor(primaryText)
          Text("Tap to link BVN/NIN for automated funding")
            .font(.system(size: 11))
            .foregroundColor(secondaryText)
        }
        Spacer()
        Image(systemName: "chevron.right")
          .font(.system(size: 12, weight: .bold))
          .foregroundColor(secondaryText)
      }
      .padding(12)
      .background(state.isDark ? Color(hexString: "#0F172A").opacity(0.6) : Color(hexString: "#F1F5F9"))
      .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
    }
    .buttonStyle(NativeSpringButtonStyle())
  }

  // MARK: - Quick Services

  private func kullomaSubtitle(for id: String) -> String {
    switch id {
    case "data": return "MTN, Airtel, Glo"
    case "airtime": return "Instant Top-up"
    case "electricity": return "Prepaid & Postpaid"
    case "cable": return "DStv, GOtv, Startimes"
    default: return "Instant service"
    }
  }

  private func mzSubtitle(for id: String) -> String {
    switch id {
    case "data": return "SME, Gifting & Corporate plans"
    case "airtime": return "Instant top-up with cashback"
    case "electricity": return "Prepaid meter tokens & postpaid"
    case "cable": return "DStv, GOtv & Startimes renewal"
    default: return "Instant service"
    }
  }

  private var quickServicesCard: some View {
    Group {
      if state.isYaskuStyle {
        HStack(spacing: 8) {
          ForEach(state.quickServices) { item in
            let yaskuColor = (item.id == "data" || item.id == "electricity")
              ? Color(hexString: "#0891B2")
              : (state.isDark ? Color(hexString: "#22D3EE") : Color(hexString: "#0B1B32"))
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction(item.action, [:])
            } label: {
              VStack(spacing: 8) {
                ZStack {
                  RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(yaskuColor.opacity(state.isDark ? 0.18 : 0.10))
                    .frame(width: 42, height: 42)
                  Image(systemName: item.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(yaskuColor)
                }
                Text(item.label)
                  .font(.system(size: 11.5, weight: .bold, design: .rounded))
                  .foregroundColor(primaryText)
                  .lineLimit(1)
              }
              .frame(maxWidth: .infinity)
              .padding(.vertical, 12)
              .padding(.horizontal, 4)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                  .stroke(
                    state.isDark
                      ? Color(hexString: "#06B6D4").opacity(0.28)
                      : Color(hexString: "#0B1B32").opacity(0.14),
                    lineWidth: 1.2
                  )
              )
              .shadow(color: .black.opacity(state.isDark ? 0.20 : 0.03), radius: 8, y: 3)
            }
            .buttonStyle(NativeSpringButtonStyle())
          }
        }
      } else if state.isMzStyle {
        VStack(spacing: 0) {
          ForEach(Array(state.quickServices.enumerated()), id: \.element.id) { idx, item in
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction(item.action, [:])
            } label: {
              HStack(spacing: 12) {
                ZStack {
                  RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(state.isDark ? item.bgDark : item.bgLight)
                    .frame(width: 40, height: 40)
                  Image(systemName: item.icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(item.iconColor)
                }
                VStack(alignment: .leading, spacing: 2) {
                  Text(item.label)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(primaryText)
                    .lineLimit(1)
                  Text(mzSubtitle(for: item.id))
                    .font(.system(size: 11.5, weight: .medium, design: .rounded))
                    .foregroundColor(secondaryText)
                    .lineLimit(1)
                }
                Spacer()
                Image(systemName: "chevron.right")
                  .font(.system(size: 12, weight: .semibold))
                  .foregroundColor(secondaryText.opacity(0.65))
              }
              .padding(.horizontal, 14)
              .padding(.vertical, 12)
            }
            .buttonStyle(NativeSpringButtonStyle())

            if idx < state.quickServices.count - 1 {
              Divider()
                .padding(.leading, 66)
                .opacity(0.45)
            }
          }
        }
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(hairline, lineWidth: 1))
        .shadow(color: .black.opacity(state.isDark ? 0.22 : 0.03), radius: 10, y: 4)
      } else if state.isKullomaStyle {
        LazyVGrid(
          columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
          spacing: 10
        ) {
          ForEach(state.quickServices) { item in
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction(item.action, [:])
            } label: {
              HStack(spacing: 10) {
                ZStack {
                  RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(state.isDark ? item.bgDark : item.bgLight)
                    .frame(width: 40, height: 40)
                  Image(systemName: item.icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(item.iconColor)
                }
                VStack(alignment: .leading, spacing: 2) {
                  Text(item.label)
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(primaryText)
                    .lineLimit(1)
                  Text(kullomaSubtitle(for: item.id))
                    .font(.system(size: 10.5, weight: .medium, design: .rounded))
                    .foregroundColor(secondaryText)
                    .lineLimit(1)
                }
                Spacer(minLength: 0)
              }
              .padding(.horizontal, 12)
              .padding(.vertical, 11)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(hairline, lineWidth: 1))
              .shadow(color: .black.opacity(state.isDark ? 0.22 : 0.03), radius: 10, y: 4)
            }
            .buttonStyle(NativeSpringButtonStyle())
          }
        }
      } else {
        HStack(spacing: 8) {
          ForEach(state.quickServices) { item in
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction(item.action, [:])
            } label: {
              VStack(spacing: 8) {
                ZStack {
                  RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(state.isDark ? item.bgDark : item.bgLight)
                    .frame(width: 52, height: 52)
                  Image(systemName: item.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(item.iconColor)
                }
                Text(item.label)
                  .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                  .foregroundColor(primaryText)
                  .lineLimit(1)
              }
              .frame(maxWidth: .infinity)
              .padding(.vertical, 6)
            }
            .buttonStyle(NativeSpringButtonStyle())
          }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 10)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(hairline, lineWidth: 1))
        .shadow(color: .black.opacity(state.isDark ? 0.25 : 0.035), radius: 12, y: 4)
      }
    }
  }

  // MARK: - Referral Banner

  private var referralCard: some View {
    HStack(spacing: 12) {
      ZStack {
        Circle()
          .fill(state.accent.opacity(0.12))
          .frame(width: 38, height: 38)
        Image(systemName: "person.2.fill")
          .font(.system(size: 15, weight: .semibold))
          .foregroundColor(state.accent)
      }

      Text("Invite friends & earn bonus")
        .font(.system(size: 13.5, weight: .bold, design: .rounded))
        .foregroundColor(primaryText)

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("shareReferral", [:])
      } label: {
        Text("Share Link")
          .font(.system(size: 12, weight: .bold, design: .rounded))
          .foregroundColor(.white)
          .padding(.horizontal, 14)
          .frame(height: 34)
          .background(state.accent)
          .clipShape(Capsule())
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
    .padding(14)
    .background(cardBg)
    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(hairline, lineWidth: 1))
    .shadow(color: .black.opacity(state.isDark ? 0.2 : 0.03), radius: 10, y: 3)
  }

  // MARK: - Purchase History

  private var recentTransactionsSection: some View {
    VStack(spacing: 10) {
      HStack {
        Text("Purchase History")
          .font(.system(size: 16.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
        Spacer()
        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          onAction("viewAllHistory", [:])
        } label: {
          Text("View All")
            .font(.system(size: 13.5, weight: .semibold, design: .rounded))
            .foregroundColor(state.accent)
        }
      }
      .padding(.horizontal, 4)

      if state.transactions.isEmpty {
        VStack(spacing: 10) {
          if state.isLoadingTx {
            ProgressView()
          } else {
            Image(systemName: "clock.arrow.circlepath")
              .font(.system(size: 26))
              .foregroundColor(secondaryText.opacity(0.6))
            Text("No transactions yet")
              .font(.system(size: 13.5, weight: .medium, design: .rounded))
              .foregroundColor(secondaryText)
          }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(hairline, lineWidth: 1))
      } else {
        VStack(spacing: 0) {
          ForEach(Array(state.transactions.prefix(5).enumerated()), id: \.element.id) { idx, tx in
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("openReceipt", ["index": tx.index])
            } label: {
              HStack(spacing: 12) {
                txIconBadge(for: tx)

                VStack(alignment: .leading, spacing: 3) {
                  Text(tx.title)
                    .font(.system(size: 14.5, weight: .semibold, design: .rounded))
                    .foregroundColor(primaryText)
                    .lineLimit(1)
                  Text(tx.subtitle.isEmpty ? "Completed transaction" : tx.subtitle)
                    .font(.system(size: 11.5))
                    .foregroundColor(secondaryText)
                    .lineLimit(1)
                    .truncationMode(.middle)
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 3) {
                  Text(tx.amount)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(
                      tx.category == "failed"
                        ? Color(hexString: "#DC2626")
                        : (tx.category == "pending"
                          ? Color(hexString: "#D97706")
                          : (tx.isCredit ? Color(hexString: "#16A34A") : primaryText))
                    )
                    .lineLimit(1)
                  if !tx.date.isEmpty {
                    Text(tx.date)
                      .font(.system(size: 10.5, weight: .medium))
                      .foregroundColor(secondaryText.opacity(0.85))
                      .lineLimit(1)
                  }
                }
                .layoutPriority(1)
              }
              .padding(.horizontal, 14)
              .padding(.vertical, 12)
              .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if idx < min(state.transactions.count, 5) - 1 {
              Divider()
                .padding(.leading, 64)
                .padding(.trailing, 14)
                .opacity(state.isDark ? 0.25 : 0.6)
            }
          }
        }
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(hairline, lineWidth: 1))
        .shadow(color: .black.opacity(state.isDark ? 0.2 : 0.03), radius: 12, y: 4)
      }
    }
  }

  private func txIconBadge(for tx: NativeHomeTransaction) -> some View {
    let icon: String
    let tint: Color
    if tx.category == "failed" {
      icon = "xmark.circle.fill"
      tint = Color(hexString: "#DC2626")
    } else if tx.category == "pending" {
      icon = "clock.fill"
      tint = Color(hexString: "#D97706")
    } else if tx.isCredit {
      icon = "arrow.down.left"
      tint = Color(hexString: "#16A34A")
    } else {
      switch tx.category {
      case "data":
        icon = "wifi"
        tint = Color(hexString: "#2563EB")
      case "airtime":
        icon = "iphone"
        tint = Color(hexString: "#059669")
      case "electricity":
        icon = "bolt.fill"
        tint = Color(hexString: "#EA580C")
      case "cable":
        icon = "tv.fill"
        tint = Color(hexString: "#7C3AED")
      case "exam":
        icon = "graduationcap.fill"
        tint = Color(hexString: "#DC2626")
      default:
        icon = "arrow.up.right"
        tint = Color(hexString: "#64748B")
      }
    }
    return ZStack {
      Circle()
        .fill(tint.opacity(state.isDark ? 0.20 : 0.12))
        .frame(width: 40, height: 40)
      Image(systemName: icon)
        .font(.system(size: 15, weight: .bold))
        .foregroundColor(tint)
    }
  }

  // MARK: - Support Card

  private var supportCard: some View {
    HStack(spacing: 14) {
      ZStack {
        Circle()
          .fill(Color(hexString: "#0EA5E9"))
          .frame(width: 44, height: 44)
        Image(systemName: "headphones")
          .font(.system(size: 18, weight: .bold))
          .foregroundColor(.white)
      }

      VStack(alignment: .leading, spacing: 2) {
        Text("Need any help?")
          .font(.system(size: 14.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
        Text("We are here for you 24/7")
          .font(.system(size: 12))
          .foregroundColor(secondaryText)
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("openSupport", [:])
      } label: {
        Text("Chat now")
          .font(.system(size: 12.5, weight: .bold, design: .rounded))
          .foregroundColor(state.accent)
          .padding(.horizontal, 14)
          .frame(height: 36)
          .background(state.accent.opacity(0.12))
          .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
    .padding(16)
    .background(state.isDark ? Color.white.opacity(0.04) : cardBg.opacity(0.85))
    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(hairline, lineWidth: 1))
  }
}


// MARK: - Native SwiftUI Floating Glass Tab Bar

final class NativeTabBarState: ObservableObject {
  @Published var selectedIndex: Int = 0
  @Published var isDark: Bool = false
  @Published var primaryHex: String = "#1E64F8"

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ dict: [String: Any]) {
    if let v = dict["selectedIndex"] as? Int { selectedIndex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
  }
}

final class NativeTabBarViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeTabBarPlatformView(
      frame: frame,
      viewId: viewId,
      arguments: args,
      messenger: messenger
    )
  }
}

final class NativeTabBarPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeTabBarState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeTabBarView>

  init(
    frame: CGRect,
    viewId: Int64,
    arguments args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    self.channel = FlutterMethodChannel(
      name: "com.vtu.native_ios/tab_bar_\(viewId)",
      binaryMessenger: messenger
    )
    if let dict = args as? [String: Any] {
      self.state.apply(dict)
    }

    let capturedChannel = self.channel
    let rootView = NativeTabBarView(state: self.state) { index in
      capturedChannel.invokeMethod("selectTab", arguments: ["index": index])
    }
    self.hostingController = UIHostingController(rootView: rootView)
    super.init()

    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.isOpaque = false
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]

    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateTab", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
            self?.state.apply(dict)
          }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView {
    return hostingController.view
  }
}

struct NativeTabBarView: View {
  @ObservedObject var state: NativeTabBarState
  let onSelect: (Int) -> Void

  @Namespace private var activePillNS

  private let items: [(index: Int, label: String, icon: String, activeIcon: String)] = [
    (0, "Home", "house", "house.fill"),
    (1, "Services", "square.grid.2x2", "square.grid.2x2.fill"),
    (2, "History", "doc.text", "doc.text.fill"),
    (3, "Profile", "person", "person.fill"),
  ]

  var body: some View {
    HStack(spacing: 4) {
      ForEach(items, id: \.index) { item in
        let isSelected = state.selectedIndex == item.index
        Button {
          UISelectionFeedbackGenerator().selectionChanged()
          withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
            state.selectedIndex = item.index
          }
          onSelect(item.index)
        } label: {
          VStack(spacing: 3) {
            Image(systemName: isSelected ? item.activeIcon : item.icon)
              .font(.system(size: 19, weight: isSelected ? .semibold : .regular))
              .foregroundColor(isSelected ? state.accent : (state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B")))
              .scaleEffect(isSelected ? 1.06 : 1.0)
            Text(item.label)
              .font(.system(size: 10.5, weight: isSelected ? .bold : .medium, design: .rounded))
              .foregroundColor(isSelected ? state.accent : (state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B")))
          }
          .frame(maxWidth: .infinity)
          .frame(height: 50)
          .background(
            ZStack {
              if isSelected {
                Capsule()
                  .fill(state.accent.opacity(state.isDark ? 0.24 : 0.13))
                  .matchedGeometryEffect(id: "activeTabPill", in: activePillNS)
              }
            }
          )
        }
        .buttonStyle(.plain)
      }
    }
    .padding(.horizontal, 6)
    .padding(.vertical, 5)
    .background(
      Capsule()
        .fill(.ultraThinMaterial)
        .overlay(
          Capsule()
            .fill(state.isDark ? Color(hexString: "#111A2C").opacity(0.68) : Color.white.opacity(0.72))
        )
    )
    .overlay(
      Capsule()
        .stroke(state.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06), lineWidth: 0.8)
    )
    .shadow(color: .black.opacity(state.isDark ? 0.42 : 0.10), radius: 18, y: 6)
    .padding(.horizontal, 14)
    .padding(.vertical, 2)
    .preferredColorScheme(state.isDark ? .dark : .light)
  }
}

// MARK: - Native SwiftUI Transaction Receipt Sheet

struct NativeReceiptRow: Identifiable {
  let id = UUID()
  let label: String
  let value: String
}

struct NativeReceiptSheetView: View {
  let appName: String
  let title: String
  let subtitle: String
  let amount: String
  let status: String
  let accent: Color
  let rows: [NativeReceiptRow]
  let token: String
  let logoAsset: String
  var canRebuy: Bool = false
  var canReport: Bool = false
  var onAction: ((String) -> Void)? = nil
  let onDismiss: () -> Void

  @State private var copiedKey: String = ""
  @State private var animateBadge: Bool = false

  private var normalizedStatus: String {
    status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
  }

  private var statusColor: Color {
    switch normalizedStatus {
    case "success", "completed", "paid":
      return Color(hexString: "#10B981")
    case "pending", "processing", "queued":
      return Color(hexString: "#F59E0B")
    case "refunded":
      return Color(hexString: "#0EA5E9")
    default:
      return Color(hexString: "#EF4444")
    }
  }

  private var statusIcon: String {
    switch normalizedStatus {
    case "success", "completed", "paid":
      return "checkmark.circle.fill"
    case "pending", "processing", "queued":
      return "clock.fill"
    case "refunded":
      return "arrow.uturn.backward.circle.fill"
    default:
      return "xmark.circle.fill"
    }
  }

  private var statusText: String {
    switch normalizedStatus {
    case "success", "completed", "paid":
      return "Successful"
    case "pending", "processing", "queued":
      return "Pending"
    case "refunded":
      return "Refunded"
    default:
      return "Failed"
    }
  }

  private func isCopyable(_ label: String) -> Bool {
    let l = label.lowercased()
    return l.contains("reference") || l.contains("token") || l.contains("meter") || l.contains("recipient") || l.contains("phone")
  }

  private func shareSummaryText() -> String {
    var lines = [
      "\(appName) — Transaction Receipt",
      "------------------------------",
      "Service: \(title)",
      "Status: \(statusText)",
      "Amount: \(amount)",
    ]
    if !token.isEmpty {
      lines.append("Token: \(token)")
    }
    for row in rows {
      if row.label.lowercased() != "token" && row.label.lowercased() != "amount" {
        lines.append("\(row.label): \(row.value)")
      }
    }
    lines.append("------------------------------")
    lines.append("Powered by \(appName)")
    return lines.joined(separator: "\n")
  }

  private func receiptLogoImage() -> UIImage? {
    if !logoAsset.isEmpty {
      let key = FlutterDartProject.lookupKey(forAsset: logoAsset)
      if let path = Bundle.main.path(forResource: key, ofType: nil),
         let img = UIImage(contentsOfFile: path) {
        return img
      }
    }
    return nil
  }

  private func renderShareableReceiptImage() -> UIImage? {
    let logoImg = receiptLogoImage()
    let card = NativeShareableReceiptCard(
      appName: appName,
      title: title,
      subtitle: subtitle,
      amount: amount,
      statusText: statusText,
      statusColor: statusColor,
      statusIcon: statusIcon,
      accent: accent,
      rows: rows,
      token: token,
      logoImage: logoImg
    )
    if #available(iOS 16.0, *) {
      let renderer = ImageRenderer(content: card)
      renderer.scale = 3.0
      if let img = renderer.uiImage {
        return img
      }
    }
    let hosting = UIHostingController(rootView: card)
    let targetSize = CGSize(width: 390, height: hosting.sizeThatFits(in: CGSize(width: 390, height: CGFloat.greatestFiniteMagnitude)).height)
    hosting.view.bounds = CGRect(origin: .zero, size: targetSize)
    hosting.view.backgroundColor = UIColor.clear
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3.0
    return UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
      hosting.view.drawHierarchy(in: hosting.view.bounds, afterScreenUpdates: true)
    }
  }

  private func presentShareSheet() {
    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    var items: [Any] = []
    if let image = renderShareableReceiptImage() {
      items.append(image)
    }
    items.append(shareSummaryText())
    let av = UIActivityViewController(activityItems: items, applicationActivities: nil)
    if let top = UIApplication.shared.connectedScenes
      .compactMap({ $0 as? UIWindowScene })
      .flatMap({ $0.windows })
      .first(where: { $0.isKeyWindow })?.rootViewController {
      var presenter: UIViewController = top
      while let next = presenter.presentedViewController {
        presenter = next
      }
      if let pop = av.popoverPresentationController {
        pop.sourceView = presenter.view
        pop.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 1, height: 1)
      }
      presenter.present(av, animated: true)
    }
  }

  var body: some View {
    NavigationView {
      ZStack {
        Color(.systemGroupedBackground).ignoresSafeArea()

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 18) {
            // Header Hero with Brand Logo
            VStack(spacing: 12) {
              HStack(spacing: 10) {
                if let logo = receiptLogoImage() {
                  Image(uiImage: logo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 34, height: 34)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(
                      RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .stroke(Color.black.opacity(0.06), lineWidth: 0.8)
                    )
                }
                Text(appName.uppercased())
                  .font(.system(size: 12.5, weight: .black, design: .rounded))
                  .tracking(1.3)
                  .foregroundColor(.primary.opacity(0.82))
              }
              .padding(.horizontal, 12)
              .padding(.vertical, 6)
              .background(Color(.tertiarySystemGroupedBackground))
              .clipShape(Capsule())

              ZStack {
                Circle()
                  .fill(statusColor.opacity(0.14))
                  .frame(width: 74, height: 74)
                  .scaleEffect(animateBadge ? 1.0 : 0.72)
                Circle()
                  .stroke(statusColor.opacity(0.28), lineWidth: 2)
                  .frame(width: 74, height: 74)
                Image(systemName: statusIcon)
                  .font(.system(size: 36, weight: .bold))
                  .foregroundColor(statusColor)
                  .scaleEffect(animateBadge ? 1.0 : 0.65)
              }
              .animation(.spring(response: 0.45, dampingFraction: 0.68), value: animateBadge)

              Text(statusText.uppercased())
                .font(.system(size: 11, weight: .black, design: .rounded))
                .tracking(1.1)
                .foregroundColor(statusColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.12))
                .clipShape(Capsule())

              Text(amount)
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.primary)

              Text(title)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.primary)

              if !subtitle.isEmpty {
                Text(subtitle)
                  .font(.system(size: 12.5))
                  .foregroundColor(.secondary)
                  .multilineTextAlignment(.center)
              }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 22)
            .padding(.horizontal, 16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            // Prominent Token Card (if electricity/exam token present)
            if !token.isEmpty {
              VStack(spacing: 8) {
                Text("YOUR TOKEN")
                  .font(.system(size: 10.5, weight: .bold, design: .rounded))
                  .tracking(1.0)
                  .foregroundColor(.secondary)

                Text(token)
                  .font(.system(size: 20, weight: .heavy, design: .monospaced))
                  .foregroundColor(.primary)
                  .multilineTextAlignment(.center)
                  .textSelection(.enabled)

                Button {
                  UIPasteboard.general.string = token.replacingOccurrences(of: " ", with: "")
                  UINotificationFeedbackGenerator().notificationOccurred(.success)
                  withAnimation { copiedKey = "__TOKEN__" }
                  DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    if copiedKey == "__TOKEN__" { withAnimation { copiedKey = "" } }
                  }
                } label: {
                  HStack(spacing: 6) {
                    Image(systemName: copiedKey == "__TOKEN__" ? "checkmark.circle.fill" : "doc.on.doc.fill")
                    Text(copiedKey == "__TOKEN__" ? "Token Copied" : "Copy Token")
                      .font(.system(size: 13, weight: .bold, design: .rounded))
                  }
                  .foregroundColor(copiedKey == "__TOKEN__" ? .green : accent)
                  .padding(.horizontal, 16)
                  .padding(.vertical, 8)
                  .background((copiedKey == "__TOKEN__" ? Color.green : accent).opacity(0.12))
                  .clipShape(Capsule())
                }
              }
              .frame(maxWidth: .infinity)
              .padding(18)
              .background(Color(.secondarySystemGroupedBackground))
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                  .stroke(accent.opacity(0.28), style: StrokeStyle(lineWidth: 1.2, dash: [6, 4]))
              )
            }

            // Key-Value Details
            VStack(spacing: 0) {
              ForEach(Array(rows.enumerated()), id: \.element.id) { idx, row in
                HStack(alignment: .center, spacing: 12) {
                  Text(row.label)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)

                  Spacer(minLength: 8)

                  HStack(spacing: 6) {
                    Text(row.value)
                      .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                      .foregroundColor(.primary)
                      .multilineTextAlignment(.trailing)
                      .lineLimit(2)

                    if isCopyable(row.label) {
                      Button {
                        UIPasteboard.general.string = row.value
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        withAnimation { copiedKey = row.label }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                          if copiedKey == row.label { withAnimation { copiedKey = "" } }
                        }
                      } label: {
                        Image(systemName: copiedKey == row.label ? "checkmark.circle.fill" : "doc.on.doc")
                          .font(.system(size: 12.5, weight: .semibold))
                          .foregroundColor(copiedKey == row.label ? .green : accent)
                      }
                    }
                  }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)

                if idx < rows.count - 1 {
                  Divider().padding(.leading, 16)
                }
              }
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            // Actions
            if canRebuy || canReport {
              HStack(spacing: 10) {
                if canRebuy {
                  Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    onAction?("buy_again")
                  } label: {
                    HStack(spacing: 6) {
                      Image(systemName: "arrow.clockwise")
                        .font(.system(size: 13, weight: .bold))
                      Text("Buy Again")
                        .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color(hexString: "#10B981"))
                    .clipShape(Capsule())
                  }
                  .buttonStyle(NativeSpringButtonStyle())
                }
                if canReport {
                  Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onAction?("report_issue")
                  } label: {
                    HStack(spacing: 6) {
                      Image(systemName: "exclamationmark.bubble.fill")
                        .font(.system(size: 13, weight: .bold))
                      Text("Report Issue")
                        .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(Color(hexString: "#DC2626"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color(hexString: "#EF4444").opacity(0.11))
                    .clipShape(Capsule())
                  }
                  .buttonStyle(NativeSpringButtonStyle())
                }
              }
            }

            HStack(spacing: 12) {
              Button(action: presentShareSheet) {
                HStack(spacing: 7) {
                  Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 14, weight: .bold))
                  Text("Share Receipt")
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
                }
                .foregroundColor(accent)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(accent.opacity(0.12))
                .clipShape(Capsule())
              }
              .buttonStyle(NativeSpringButtonStyle())

              Button(action: onDismiss) {
                Text("Done")
                  .font(.system(size: 14.5, weight: .bold, design: .rounded))
                  .foregroundColor(.white)
                  .frame(maxWidth: .infinity)
                  .frame(height: 50)
                  .background(accent)
                  .clipShape(Capsule())
                  .shadow(color: accent.opacity(0.28), radius: 10, y: 4)
              }
              .buttonStyle(NativeSpringButtonStyle())
            }
            .padding(.top, 4)

            Text("\(appName) • Official Electronic Receipt")
              .font(.system(size: 10.5, weight: .semibold, design: .rounded))
              .foregroundColor(.secondary.opacity(0.75))
              .padding(.bottom, 12)
          }
          .padding(.horizontal, 16)
          .padding(.top, 12)
        }
      }
      .navigationTitle("Receipt")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Close", action: onDismiss)
        }
      }
      .onAppear {
        animateBadge = true
        UINotificationFeedbackGenerator().notificationOccurred(
          normalizedStatus == "success" ? .success : (normalizedStatus == "pending" ? .warning : .error)
        )
      }
    }
  }
}


// MARK: - Glamorous Shareable Receipt Image Card

private struct NativeShareableReceiptCard: View {
  let appName: String
  let title: String
  let subtitle: String
  let amount: String
  let statusText: String
  let statusColor: Color
  let statusIcon: String
  let accent: Color
  let rows: [NativeReceiptRow]
  let token: String
  let logoImage: UIImage?

  var body: some View {
    VStack(spacing: 0) {
      // Gradient Hero Banner
      VStack(spacing: 12) {
        HStack {
          HStack(spacing: 9) {
            if let logo = logoImage {
              Image(uiImage: logo)
                .resizable()
                .scaledToFit()
                .frame(width: 34, height: 34)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
            Text(appName.uppercased())
              .font(.system(size: 13, weight: .black, design: .rounded))
              .tracking(1.4)
              .foregroundColor(.white)
          }

          Spacer()

          Text("OFFICIAL RECEIPT")
            .font(.system(size: 9, weight: .black, design: .rounded))
            .tracking(1.0)
            .foregroundColor(.white.opacity(0.92))
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Color.white.opacity(0.18))
            .clipShape(Capsule())
        }

        VStack(spacing: 6) {
          Text(amount)
            .font(.system(size: 38, weight: .heavy, design: .rounded))
            .monospacedDigit()
            .foregroundColor(.white)

          Text(title)
            .font(.system(size: 15, weight: .bold, design: .rounded))
            .foregroundColor(.white.opacity(0.94))

          HStack(spacing: 5) {
            Image(systemName: statusIcon)
              .font(.system(size: 11, weight: .bold))
            Text(statusText.uppercased())
              .font(.system(size: 10, weight: .black, design: .rounded))
              .tracking(0.9)
          }
          .foregroundColor(statusColor)
          .padding(.horizontal, 11)
          .padding(.vertical, 4.5)
          .background(Color.white)
          .clipShape(Capsule())
          .padding(.top, 2)
        }
        .padding(.top, 4)
      }
      .padding(22)
      .background(
        LinearGradient(
          colors: [accent, accent.opacity(0.78), Color(hexString: "#0F172A")],
          startPoint: .topLeading,
          endPoint: .bottomTrailing
        )
      )

      // Perforated Ticket Divider
      ZStack {
        Rectangle()
          .fill(Color.white)
          .frame(height: 22)
        Rectangle()
          .stroke(style: StrokeStyle(lineWidth: 1.2, dash: [6, 5]))
          .foregroundColor(Color(hexString: "#CBD5E1"))
          .frame(height: 1)
          .padding(.horizontal, 20)
        HStack {
          Circle()
            .fill(Color(hexString: "#E2E8F0"))
            .frame(width: 22, height: 22)
            .offset(x: -11)
          Spacer()
          Circle()
            .fill(Color(hexString: "#E2E8F0"))
            .frame(width: 22, height: 22)
            .offset(x: 11)
        }
      }

      // Body
      VStack(spacing: 14) {
        if !token.isEmpty {
          VStack(spacing: 6) {
            Text("METER / EXAM TOKEN")
              .font(.system(size: 9.5, weight: .black, design: .rounded))
              .tracking(1.1)
              .foregroundColor(Color(hexString: "#64748B"))
            Text(token)
              .font(.system(size: 18, weight: .heavy, design: .monospaced))
              .foregroundColor(Color(hexString: "#0F172A"))
              .multilineTextAlignment(.center)
          }
          .frame(maxWidth: .infinity)
          .padding(.vertical, 12)
          .padding(.horizontal, 14)
          .background(accent.opacity(0.06))
          .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
              .stroke(accent.opacity(0.28), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
          )
        }

        VStack(spacing: 0) {
          ForEach(Array(rows.enumerated()), id: \.element.id) { idx, row in
            HStack(alignment: .top, spacing: 10) {
              Text(row.label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(Color(hexString: "#64748B"))
              Spacer(minLength: 8)
              Text(row.value)
                .font(.system(size: 12.5, weight: .bold, design: .rounded))
                .foregroundColor(Color(hexString: "#0F172A"))
                .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 9)
            if idx < rows.count - 1 {
              Rectangle()
                .fill(Color(hexString: "#F1F5F9"))
                .frame(height: 1)
            }
          }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .background(Color(hexString: "#F8FAFC"))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

        // Verified Footer Seal
        HStack(spacing: 6) {
          Image(systemName: "checkmark.seal.fill")
            .font(.system(size: 12))
            .foregroundColor(accent)
          Text("Verified Electronic Receipt • \(appName)")
            .font(.system(size: 10.5, weight: .bold, design: .rounded))
            .foregroundColor(Color(hexString: "#64748B"))
        }
        .padding(.top, 2)
        .padding(.bottom, 6)
      }
      .padding(.horizontal, 20)
      .padding(.top, 6)
      .padding(.bottom, 16)
      .background(Color.white)
    }
    .frame(width: 390)
    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: 26, style: .continuous)
        .stroke(Color(hexString: "#E2E8F0"), lineWidth: 1)
    )
    .background(Color(hexString: "#E2E8F0"))
  }
}

// MARK: - Native SwiftUI Buy Data Page (PlatformView)

struct NativeDataPlanItem: Identifiable {
  let id: String
  let planCode: String
  let capacity: String
  let title: String
  let price: String
  let oldPrice: String
  let promoActive: Bool
  let promoLabel: String
  let cashbackLabel: String
  let validity: String
  let category: String
}

final class NativeDataState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var walletBalance: String = "₦0.00"

  @Published var phone: String = ""
  @Published var phoneError: String = ""
  @Published var network: String = "mtn"
  @Published var categories: [String] = []
  @Published var selectedCategory: String = ""
  @Published var selectedPlanCode: String = ""
  @Published var plans: [NativeDataPlanItem] = []
  @Published var recentNumbers: [String] = []
  @Published var beneficiaries: [[String: Any]] = []
  @Published var clipboardPhone: String = ""
  @Published var promoBanner: String = ""

  @Published var loadingPlans: Bool = false
  @Published var submitting: Bool = false
  @Published var errorMessage: String = ""

  var accent: Color { Color(hexString: primaryHex) }

  var selectedPlan: NativeDataPlanItem? {
    guard !selectedPlanCode.isEmpty else { return nil }
    return plans.first(where: { $0.planCode == selectedPlanCode })
  }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["walletBalance"] as? String { walletBalance = v }
    if let v = dict["phone"] as? String, v != phone { phone = v }
    if let v = dict["phoneError"] as? String { phoneError = v }
    if let v = dict["network"] as? String, !v.isEmpty { network = v }
    if let v = dict["categories"] as? [String] { categories = v }
    if let v = dict["selectedCategory"] as? String { selectedCategory = v }
    if let v = dict["selectedPlanCode"] as? String { selectedPlanCode = v }
    if let v = dict["recentNumbers"] as? [String] { recentNumbers = v }
    if let v = dict["beneficiaries"] as? [[String: Any]] { beneficiaries = v }
    if let v = dict["clipboardPhone"] as? String { clipboardPhone = v }
    if let v = dict["promoBanner"] as? String { promoBanner = v }
    if let v = dict["loadingPlans"] as? Bool { loadingPlans = v }
    if let v = dict["submitting"] as? Bool { submitting = v }
    if let v = dict["errorMessage"] as? String { errorMessage = v }

    if let rawPlans = dict["plans"] as? [[String: Any]] {
      plans = rawPlans.compactMap { item in
        let code = (item["planCode"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !code.isEmpty else { return nil }
        return NativeDataPlanItem(
          id: code,
          planCode: code,
          capacity: (item["capacity"] as? String) ?? "Plan",
          title: (item["title"] as? String) ?? "",
          price: (item["price"] as? String) ?? "₦0",
          oldPrice: ((item["oldPrice"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
          promoActive: (item["promoActive"] as? Bool) ?? false,
          promoLabel: ((item["promoLabel"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
          cashbackLabel: ((item["cashbackLabel"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
          validity: (item["validity"] as? String) ?? "—",
          category: (item["category"] as? String) ?? ""
        )
      }
    }
  }
}

final class NativeDataViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeDataPlatformView(
      frame: frame,
      viewId: viewId,
      arguments: args,
      messenger: messenger
    )
  }
}

final class NativeDataPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeDataState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeDataView>

  init(
    frame: CGRect,
    viewId: Int64,
    arguments args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    self.channel = FlutterMethodChannel(
      name: "com.vtu.native_ios/data_view_\(viewId)",
      binaryMessenger: messenger
    )
    if let dict = args as? [String: Any] {
      self.state.apply(dict)
    }

    let capturedChannel = self.channel
    let rootView = NativeDataView(
      state: self.state,
      onAction: { action, extra in
        var payload = extra
        payload["name"] = action
        capturedChannel.invokeMethod("action", arguments: payload)
      },
      onRefresh: {
        await withCheckedContinuation { continuation in
          capturedChannel.invokeMethod("refresh", arguments: nil) { _ in
            continuation.resume()
          }
        }
      }
    )
    self.hostingController = UIHostingController(rootView: rootView)
    super.init()

    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]

    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.2)) {
            self?.state.apply(dict)
          }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView {
    return hostingController.view
  }
}

private enum NativeNetworkLogoLoader {
  private static var cache: [String: UIImage] = [:]

  static func image(for id: String) -> UIImage? {
    let key = id.lowercased()
    if let cached = cache[key] { return cached }
    let flutterKey = FlutterDartProject.lookupKey(forAsset: "assets/networks/\(key).png")
    if let path = Bundle.main.path(forResource: flutterKey, ofType: nil),
       let img = UIImage(contentsOfFile: path) {
      cache[key] = img
      return img
    }
    return nil
  }

  static func color(for id: String, fallback: Color) -> Color {
    switch id.lowercased() {
    case "mtn": return Color(hexString: "#EAB308")
    case "airtel": return Color(hexString: "#EF4444")
    case "glo": return Color(hexString: "#16A34A")
    case "9mobile": return Color(hexString: "#047857")
    default: return fallback
    }
  }
}

struct NativeDataView: View {
  @ObservedObject var state: NativeDataState
  let onAction: (String, [String: Any]) -> Void
  let onRefresh: () async -> Void

  @FocusState private var phoneFocused: Bool

  private let networks: [(id: String, name: String, textDark: Bool)] = [
    ("mtn", "MTN", true),
    ("airtel", "Airtel", false),
    ("glo", "Glo", false),
    ("9mobile", "9mobile", false),
  ]

  private func friendlyCategoryLabel(_ raw: String) -> String {
    let upper = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    switch upper {
    case "CORPORATE GIFTING": return "Corporate"
    case "AWOOF DATA": return "Awoof"
    case "GIFTING": return "Gifting"
    case "GENERAL": return "All"
    case "SME", "SME2": return upper
    default:
      return raw.split(separator: " ")
        .map { $0.prefix(1).uppercased() + $0.dropFirst().lowercased() }
        .joined(separator: " ")
    }
  }

  private var bgColor: Color {
    state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7")
  }

  private var cardBg: Color {
    state.isDark ? Color(hexString: "#172033") : Color.white
  }

  private var subtleStroke: Color {
    state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045)
  }

  private var primaryText: Color {
    state.isDark ? Color.white : Color(hexString: "#0F172A")
  }

  private var secondaryText: Color {
    state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B")
  }

  private var activeNetworkColor: Color {
    NativeNetworkLogoLoader.color(for: state.network, fallback: state.accent)
  }

  private var normalizedPhoneDigits: String {
    state.phone.filter { $0.isNumber }
  }

  var body: some View {
    ZStack(alignment: .bottom) {
      bgColor.ignoresSafeArea()

      VStack(spacing: 0) {
        headerBar
          .padding(.horizontal, 16)
          .padding(.top, 6)
          .padding(.bottom, 12)

        ScrollView(.vertical, showsIndicators: false) {
          VStack(alignment: .leading, spacing: 18) {
            phoneCard

            networkSelector

            if !state.categories.isEmpty {
              categoryBar
            }

            if !state.errorMessage.isEmpty {
              Text(state.errorMessage)
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(.red)
                .padding(.horizontal, 4)
            }

            plansGridSection

            Spacer().frame(height: state.selectedPlan != nil ? 116 : 36)
          }
          .padding(.horizontal, 16)
          .padding(.top, 2)
        }
        .refreshable {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          await onRefresh()
        }
        .onTapGesture { phoneFocused = false }
      }

      if let plan = state.selectedPlan {
        stickyCheckoutBar(plan: plan)
          .transition(.move(edge: .bottom).combined(with: .opacity))
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private var headerBar: some View {
    HStack {
      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("back", [:])
      } label: {
        Image(systemName: "chevron.left")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(primaryText)
          .frame(width: 38, height: 38)
          .background(cardBg)
          .clipShape(Circle())
      }
      .buttonStyle(NativeSpringButtonStyle())

      Spacer()

      VStack(spacing: 1) {
        Text("Buy Data")
          .font(.system(size: 17.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
        Text("Balance \(state.walletBalance)")
          .font(.system(size: 11.5, weight: .medium, design: .rounded))
          .monospacedDigit()
          .foregroundColor(secondaryText)
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("openHistory", [:])
      } label: {
        Image(systemName: "clock")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(primaryText)
          .frame(width: 38, height: 38)
          .background(cardBg)
          .clipShape(Circle())
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  private var phoneCard: some View {
    VStack(alignment: .leading, spacing: 11) {
      HStack(spacing: 12) {
        if let logo = NativeNetworkLogoLoader.image(for: state.network) {
          Image(uiImage: logo)
            .resizable()
            .scaledToFill()
            .frame(width: 34, height: 34)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        } else {
          RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(activeNetworkColor)
            .frame(width: 34, height: 34)
        }

        TextField("0803 123 4567", text: Binding(
          get: { state.phone },
          set: { newVal in
            state.phone = newVal
            onAction("phoneChanged", ["phone": newVal])
          }
        ))
        .keyboardType(.phonePad)
        .font(.system(size: 20, weight: .semibold, design: .rounded))
        .monospacedDigit()
        .foregroundColor(primaryText)
        .focused($phoneFocused)

        if !state.phone.isEmpty {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            state.phone = ""
            onAction("phoneChanged", ["phone": ""])
          } label: {
            Image(systemName: "xmark.circle.fill")
              .font(.system(size: 17))
              .foregroundColor(secondaryText.opacity(0.5))
          }
        }

        if normalizedPhoneDigits.count >= 10 {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onAction("saveBeneficiary", [:])
          } label: {
            Image(systemName: "bookmark.badge.plus")
              .font(.system(size: 19, weight: .regular))
              .foregroundColor(Color(hexString: "#D97706"))
          }
        }

        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          onAction("pickContact", [:])
        } label: {
          Image(systemName: "person.crop.circle.badge.plus")
            .font(.system(size: 21, weight: .regular))
            .foregroundColor(state.accent)
        }
      }
      .padding(.horizontal, 14)
      .padding(.vertical, 13)
      .background(cardBg)
      .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
      .overlay(
        RoundedRectangle(cornerRadius: 18, style: .continuous)
          .stroke(
            !state.phoneError.isEmpty
              ? Color.red.opacity(0.65)
              : (phoneFocused ? state.accent.opacity(0.8) : subtleStroke),
            lineWidth: phoneFocused ? 1.5 : 1
          )
      )

      if !state.phoneError.isEmpty {
        Text(state.phoneError)
          .font(.system(size: 11.5, weight: .medium, design: .rounded))
          .foregroundColor(.red)
          .padding(.horizontal, 6)
      }

      if !state.clipboardPhone.isEmpty && state.clipboardPhone != normalizedPhoneDigits {
        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          let clip = state.clipboardPhone
          state.phone = clip
          state.clipboardPhone = ""
          onAction("pasteClipboardPhone", ["phone": clip])
        } label: {
          HStack(spacing: 6) {
            Image(systemName: "doc.on.clipboard.fill")
              .font(.system(size: 11.5, weight: .semibold))
            Text("Paste \(state.clipboardPhone)")
              .font(.system(size: 12, weight: .bold, design: .rounded))
              .monospacedDigit()
          }
          .foregroundColor(state.accent)
          .padding(.horizontal, 12)
          .padding(.vertical, 7)
          .background(state.accent.opacity(0.11))
          .clipShape(Capsule())
          .overlay(Capsule().stroke(state.accent.opacity(0.32), lineWidth: 1))
        }
        .buttonStyle(NativeSpringButtonStyle())
      }

      if !state.beneficiaries.isEmpty {
        ScrollView(.horizontal, showsIndicators: false) {
          HStack(spacing: 8) {
            ForEach(Array(state.beneficiaries.enumerated()), id: \.offset) { _, ben in
              let bid = (ben["id"] as? String) ?? ""
              let label = (ben["label"] as? String) ?? ""
              let identifier = (ben["identifier"] as? String) ?? ""
              let provider = (ben["provider"] as? String) ?? ""
              let isMatch = state.phone == identifier && !identifier.isEmpty
              HStack(spacing: 6) {
                Button {
                  UIImpactFeedbackGenerator(style: .light).impactOccurred()
                  state.phone = identifier
                  onAction("selectBeneficiary", ["identifier": identifier, "provider": provider])
                } label: {
                  HStack(spacing: 5) {
                    Image(systemName: "star.fill")
                      .font(.system(size: 10))
                      .foregroundColor(Color(hexString: "#F59E0B"))
                    Text("\(label) • \(identifier)")
                      .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                      .monospacedDigit()
                      .foregroundColor(isMatch ? state.accent : primaryText)
                  }
                }
                if !bid.isEmpty {
                  Button {
                    onAction("deleteBeneficiary", ["id": bid])
                  } label: {
                    Image(systemName: "xmark")
                      .font(.system(size: 9.5, weight: .bold))
                      .foregroundColor(secondaryText)
                  }
                }
              }
              .padding(.horizontal, 11)
              .padding(.vertical, 6)
              .background(isMatch ? state.accent.opacity(0.11) : cardBg)
              .clipShape(Capsule())
              .overlay(Capsule().stroke(isMatch ? state.accent : subtleStroke, lineWidth: 1))
            }
          }
        }
      }

      if !state.recentNumbers.isEmpty {
        ScrollView(.horizontal, showsIndicators: false) {
          HStack(spacing: 8) {
            ForEach(state.recentNumbers.prefix(5), id: \.self) { num in
              let isMatch = state.phone == num
              Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                state.phone = num
                onAction("phoneChanged", ["phone": num])
              } label: {
                Text(num)
                  .font(.system(size: 11.5, weight: .medium, design: .rounded))
                  .monospacedDigit()
                  .foregroundColor(isMatch ? state.accent : secondaryText)
                  .padding(.horizontal, 11)
                  .padding(.vertical, 6)
                  .background(isMatch ? state.accent.opacity(0.11) : cardBg.opacity(0.85))
                  .clipShape(Capsule())
              }
              .buttonStyle(NativeSpringButtonStyle())
            }
          }
        }
      }

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("enterPromoCode", [:])
      } label: {
        let active = !state.promoBanner.isEmpty
        HStack(spacing: 8) {
          Image(systemName: active ? "tag.fill" : "ticket.fill")
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(active ? Color(hexString: "#10B981") : state.accent)
          Text(active ? "Promo Active: \(state.promoBanner)" : "Have a promo code? Tap to apply")
            .font(.system(size: 12.5, weight: active ? .bold : .semibold, design: .rounded))
            .foregroundColor(active ? Color(hexString: "#059669") : secondaryText)
          Spacer()
          Text(active ? "Change" : "Apply")
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundColor(active ? Color(hexString: "#059669") : state.accent)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(active ? Color(hexString: "#10B981").opacity(0.11) : cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 14, style: .continuous)
            .stroke(active ? Color(hexString: "#10B981").opacity(0.38) : subtleStroke, lineWidth: 1)
        )
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  private var networkSelector: some View {
    HStack(spacing: 10) {
      ForEach(networks, id: \.id) { net in
        let isSelected = state.network.lowercased() == net.id
        let netColor = NativeNetworkLogoLoader.color(for: net.id, fallback: state.accent)

        Button {
          UISelectionFeedbackGenerator().selectionChanged()
          onAction("selectNetwork", ["network": net.id])
        } label: {
          VStack(spacing: 6) {
            if let logo = NativeNetworkLogoLoader.image(for: net.id) {
              Image(uiImage: logo)
                .resizable()
                .scaledToFill()
                .frame(width: 38, height: 38)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            } else {
              RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(netColor)
                .frame(width: 38, height: 38)
            }
            Text(net.name)
              .font(.system(size: 11.5, weight: isSelected ? .bold : .medium, design: .rounded))
              .foregroundColor(isSelected ? primaryText : secondaryText)
              .lineLimit(1)
          }
          .frame(maxWidth: .infinity)
          .padding(.vertical, 11)
          .background(cardBg)
          .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: 17, style: .continuous)
              .stroke(isSelected ? netColor : subtleStroke, lineWidth: isSelected ? 1.8 : 1)
          )
        }
        .buttonStyle(NativeSpringButtonStyle())
      }
    }
  }

  private var categoryBar: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: 8) {
        ForEach(state.categories, id: \.self) { cat in
          let isSelected = state.selectedCategory == cat
          Button {
            UISelectionFeedbackGenerator().selectionChanged()
            onAction("selectCategory", ["category": cat])
          } label: {
            Text(friendlyCategoryLabel(cat))
              .font(.system(size: 12.5, weight: isSelected ? .semibold : .medium, design: .rounded))
              .foregroundColor(isSelected ? .white : secondaryText)
              .padding(.horizontal, 15)
              .padding(.vertical, 8)
              .background(isSelected ? state.accent : cardBg)
              .clipShape(Capsule())
          }
          .buttonStyle(NativeSpringButtonStyle())
        }
      }
    }
  }

  private var plansGridSection: some View {
    Group {
      if state.loadingPlans && state.plans.isEmpty {
        VStack(spacing: 12) {
          ProgressView()
          Text("Loading plans...")
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundColor(secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
      } else if state.plans.isEmpty {
        VStack(spacing: 10) {
          Text("No plans available")
            .font(.system(size: 14, weight: .medium, design: .rounded))
            .foregroundColor(secondaryText)
          Button("Retry") {
            onAction("retryPlans", [:])
          }
          .font(.system(size: 13, weight: .semibold, design: .rounded))
          .foregroundColor(state.accent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
      } else {
        let columns = [
          GridItem(.flexible(), spacing: 11),
          GridItem(.flexible(), spacing: 11),
        ]
        LazyVGrid(columns: columns, spacing: 11) {
          ForEach(state.plans) { plan in
            let isSelected = state.selectedPlanCode == plan.planCode
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              withAnimation(.spring(response: 0.26, dampingFraction: 0.8)) {
                state.selectedPlanCode = plan.planCode
              }
              onAction("selectPlan", ["planCode": plan.planCode])
            } label: {
              VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .center) {
                  Text(plan.capacity)
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                    .foregroundColor(primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                  Spacer(minLength: 4)

                  if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                      .font(.system(size: 17))
                      .foregroundColor(state.accent)
                  } else if !plan.promoLabel.isEmpty || (plan.promoActive && !plan.oldPrice.isEmpty) {
                    Text((plan.promoLabel.isEmpty ? "PROMO" : plan.promoLabel).uppercased())
                      .font(.system(size: 9, weight: .heavy, design: .rounded))
                      .foregroundColor(Color(hexString: "#D97706"))
                      .padding(.horizontal, 7)
                      .padding(.vertical, 2.5)
                      .background(Color(hexString: "#F59E0B").opacity(0.14))
                      .clipShape(Capsule())
                  }
                }

                Text(plan.validity)
                  .font(.system(size: 11.5, weight: .regular, design: .rounded))
                  .foregroundColor(secondaryText)
                  .lineLimit(1)

                Spacer(minLength: 8)

                VStack(alignment: .leading, spacing: 4) {
                  HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("₦\(plan.price)")
                      .font(.system(size: 16.5, weight: .bold, design: .rounded))
                      .monospacedDigit()
                      .foregroundColor(isSelected ? state.accent : primaryText)
                      .lineLimit(1)

                    if !plan.oldPrice.isEmpty {
                      Text("₦\(plan.oldPrice)")
                        .font(.system(size: 11.5, weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .strikethrough(true, color: secondaryText.opacity(0.75))
                        .foregroundColor(secondaryText.opacity(0.75))
                        .lineLimit(1)
                    }
                  }

                  if !plan.cashbackLabel.isEmpty {
                    Text(plan.cashbackLabel)
                      .font(.system(size: 9.5, weight: .bold, design: .rounded))
                      .foregroundColor(Color(hexString: "#00897B"))
                      .padding(.horizontal, 6)
                      .padding(.vertical, 2)
                      .background(Color(hexString: "#00BFA5").opacity(0.12))
                      .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                      .lineLimit(1)
                  }
                }
              }
              .padding(14)
              .frame(maxWidth: .infinity, minHeight: 108, alignment: .leading)
              .background(isSelected ? state.accent.opacity(state.isDark ? 0.14 : 0.05) : cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                  .stroke(isSelected ? state.accent : subtleStroke, lineWidth: isSelected ? 1.8 : 1)
              )
            }
            .buttonStyle(NativeSpringButtonStyle())
          }
        }
      }
    }
  }

  private func stickyCheckoutBar(plan: NativeDataPlanItem) -> some View {
    HStack(spacing: 12) {
      if let logo = NativeNetworkLogoLoader.image(for: state.network) {
        Image(uiImage: logo)
          .resizable()
          .scaledToFill()
          .frame(width: 34, height: 34)
          .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
      }

      VStack(alignment: .leading, spacing: 1) {
        Text("\(state.network.uppercased()) • \(plan.capacity)")
          .font(.system(size: 11.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)
          .lineLimit(1)
        Text("₦\(plan.price)")
          .font(.system(size: 19, weight: .bold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(primaryText)
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        phoneFocused = false
        onAction("buy", [:])
      } label: {
        HStack(spacing: 6) {
          if state.submitting {
            ProgressView().tint(.white)
          } else {
            Text(normalizedPhoneDigits.count >= 10 ? "Pay Now" : "Enter Number")
              .font(.system(size: 14.5, weight: .semibold, design: .rounded))
            Image(systemName: "arrow.right")
              .font(.system(size: 12.5, weight: .bold))
          }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 22)
        .frame(height: 48)
        .background(state.accent)
        .clipShape(Capsule())
      }
      .disabled(state.submitting)
      .buttonStyle(NativeSpringButtonStyle())
    }
    .padding(.horizontal, 16)
    .padding(.vertical, 13)
    .background(
      Rectangle()
        .fill(.ultraThinMaterial)
        .overlay(Rectangle().fill(state.isDark ? Color(hexString: "#0F172A").opacity(0.75) : Color.white.opacity(0.80)))
        .ignoresSafeArea(edges: .bottom)
    )
    .overlay(Rectangle().fill(subtleStroke).frame(height: 1), alignment: .top)
  }
}

// MARK: - Native SwiftUI Buy Airtime Page (PlatformView)

final class NativeAirtimeState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var walletBalance: String = "₦0.00"
  @Published var phone: String = ""
  @Published var amount: String = "200"
  @Published var network: String = "mtn"
  @Published var recentNumbers: [String] = []
  @Published var beneficiaries: [[String: Any]] = []
  @Published var clipboardPhone: String = ""
  @Published var promoBanner: String = ""
  @Published var loading: Bool = false
  @Published var errorMessage: String = ""

  var accent: Color { Color(hexString: primaryHex) }

  var numericAmount: Int {
    Int(amount.filter { $0.isNumber }) ?? 0
  }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["walletBalance"] as? String { walletBalance = v }
    if let v = dict["phone"] as? String, v != phone { phone = v }
    if let v = dict["amount"] as? String, v != amount { amount = v }
    if let v = dict["network"] as? String, !v.isEmpty { network = v }
    if let v = dict["recentNumbers"] as? [String] { recentNumbers = v }
    if let v = dict["beneficiaries"] as? [[String: Any]] { beneficiaries = v }
    if let v = dict["clipboardPhone"] as? String { clipboardPhone = v }
    if let v = dict["promoBanner"] as? String { promoBanner = v }
    if let v = dict["loading"] as? Bool { loading = v }
    if let v = dict["errorMessage"] as? String { errorMessage = v }
  }
}

final class NativeAirtimeViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeAirtimePlatformView(
      frame: frame,
      viewId: viewId,
      arguments: args,
      messenger: messenger
    )
  }
}

final class NativeAirtimePlatformView: NSObject, FlutterPlatformView {
  private let state = NativeAirtimeState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeAirtimeView>

  init(
    frame: CGRect,
    viewId: Int64,
    arguments args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    self.channel = FlutterMethodChannel(
      name: "com.vtu.native_ios/airtime_view_\(viewId)",
      binaryMessenger: messenger
    )
    if let dict = args as? [String: Any] {
      self.state.apply(dict)
    }

    let capturedChannel = self.channel
    let rootView = NativeAirtimeView(state: self.state) { action, extra in
      var payload = extra
      payload["name"] = action
      capturedChannel.invokeMethod("action", arguments: payload)
    }
    self.hostingController = UIHostingController(rootView: rootView)
    super.init()

    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]

    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.2)) {
            self?.state.apply(dict)
          }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView {
    return hostingController.view
  }
}

struct NativeAirtimeView: View {
  @ObservedObject var state: NativeAirtimeState
  let onAction: (String, [String: Any]) -> Void

  @FocusState private var activeField: Field?
  private enum Field { case phone, amount }

  private let networks: [(id: String, name: String)] = [
    ("mtn", "MTN"),
    ("airtel", "Airtel"),
    ("glo", "Glo"),
    ("9mobile", "9mobile"),
  ]

  private let quickAmounts: [Int] = [100, 200, 500, 1000, 2000, 5000]

  private var bgColor: Color {
    state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7")
  }

  private var cardBg: Color {
    state.isDark ? Color(hexString: "#172033") : Color.white
  }

  private var subtleStroke: Color {
    state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045)
  }

  private var primaryText: Color {
    state.isDark ? Color.white : Color(hexString: "#0F172A")
  }

  private var secondaryText: Color {
    state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B")
  }

  private var activeNetworkColor: Color {
    NativeNetworkLogoLoader.color(for: state.network, fallback: state.accent)
  }

  private var normalizedPhoneDigits: String {
    state.phone.filter { $0.isNumber }
  }

  private func formattedAmount(_ val: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    return f.string(from: NSNumber(value: val)) ?? "\(val)"
  }

  var body: some View {
    ZStack(alignment: .bottom) {
      bgColor.ignoresSafeArea()

      VStack(spacing: 0) {
        headerBar
          .padding(.horizontal, 16)
          .padding(.top, 6)
          .padding(.bottom, 12)

        ScrollView(.vertical, showsIndicators: false) {
          VStack(alignment: .leading, spacing: 18) {
            phoneSection

            networkSelector

            amountPresetsSection

            customAmountCard

            if !state.errorMessage.isEmpty {
              Text(state.errorMessage)
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(.red)
                .padding(.horizontal, 4)
            }

            Spacer().frame(height: 112)
          }
          .padding(.horizontal, 16)
          .padding(.top, 2)
        }
        .onTapGesture { activeField = nil }
      }

      stickyCheckoutBar
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private var headerBar: some View {
    HStack {
      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("back", [:])
      } label: {
        Image(systemName: "chevron.left")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(primaryText)
          .frame(width: 38, height: 38)
          .background(cardBg)
          .clipShape(Circle())
      }
      .buttonStyle(NativeSpringButtonStyle())

      Spacer()

      VStack(spacing: 1) {
        Text("Buy Airtime")
          .font(.system(size: 17.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
        Text("Balance \(state.walletBalance)")
          .font(.system(size: 11.5, weight: .medium, design: .rounded))
          .monospacedDigit()
          .foregroundColor(secondaryText)
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("openHistory", [:])
      } label: {
        Image(systemName: "clock")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(primaryText)
          .frame(width: 38, height: 38)
          .background(cardBg)
          .clipShape(Circle())
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  private var phoneSection: some View {
    VStack(alignment: .leading, spacing: 11) {
      HStack(spacing: 12) {
        if let logo = NativeNetworkLogoLoader.image(for: state.network) {
          Image(uiImage: logo)
            .resizable()
            .scaledToFill()
            .frame(width: 34, height: 34)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        } else {
          RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(activeNetworkColor)
            .frame(width: 34, height: 34)
        }

        TextField("0803 123 4567", text: Binding(
          get: { state.phone },
          set: { newVal in
            state.phone = newVal
            onAction("phoneChanged", ["phone": newVal])
          }
        ))
        .keyboardType(.phonePad)
        .font(.system(size: 20, weight: .semibold, design: .rounded))
        .monospacedDigit()
        .foregroundColor(primaryText)
        .focused($activeField, equals: .phone)

        if !state.phone.isEmpty {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            state.phone = ""
            onAction("phoneChanged", ["phone": ""])
          } label: {
            Image(systemName: "xmark.circle.fill")
              .font(.system(size: 17))
              .foregroundColor(secondaryText.opacity(0.5))
          }
        }

        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          onAction("pickContact", [:])
        } label: {
          Image(systemName: "person.crop.circle.badge.plus")
            .font(.system(size: 21, weight: .regular))
            .foregroundColor(state.accent)
        }
      }
      .padding(.horizontal, 14)
      .padding(.vertical, 13)
      .background(cardBg)
      .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
      .overlay(
        RoundedRectangle(cornerRadius: 18, style: .continuous)
          .stroke(activeField == .phone ? state.accent.opacity(0.8) : subtleStroke, lineWidth: activeField == .phone ? 1.5 : 1)
      )

      if !state.clipboardPhone.isEmpty && state.clipboardPhone != state.phone.filter({ $0.isNumber }) {
        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          let clip = state.clipboardPhone
          state.phone = clip
          state.clipboardPhone = ""
          onAction("pasteClipboardPhone", ["phone": clip])
        } label: {
          HStack(spacing: 6) {
            Image(systemName: "doc.on.clipboard.fill")
              .font(.system(size: 11.5, weight: .semibold))
            Text("Paste \(state.clipboardPhone)")
              .font(.system(size: 12, weight: .bold, design: .rounded))
              .monospacedDigit()
          }
          .foregroundColor(state.accent)
          .padding(.horizontal, 12)
          .padding(.vertical, 7)
          .background(state.accent.opacity(0.11))
          .clipShape(Capsule())
          .overlay(Capsule().stroke(state.accent.opacity(0.32), lineWidth: 1))
        }
        .buttonStyle(NativeSpringButtonStyle())
      }

      if !state.recentNumbers.isEmpty {
        ScrollView(.horizontal, showsIndicators: false) {
          HStack(spacing: 8) {
            ForEach(state.recentNumbers.prefix(5), id: \.self) { num in
              let isMatch = state.phone == num
              Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                state.phone = num
                onAction("phoneChanged", ["phone": num])
              } label: {
                Text(num)
                  .font(.system(size: 11.5, weight: .medium, design: .rounded))
                  .monospacedDigit()
                  .foregroundColor(isMatch ? state.accent : secondaryText)
                  .padding(.horizontal, 11)
                  .padding(.vertical, 6)
                  .background(isMatch ? state.accent.opacity(0.11) : cardBg.opacity(0.85))
                  .clipShape(Capsule())
              }
              .buttonStyle(NativeSpringButtonStyle())
            }
          }
        }
      }

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("enterPromoCode", [:])
      } label: {
        let active = !state.promoBanner.isEmpty
        HStack(spacing: 8) {
          Image(systemName: active ? "tag.fill" : "ticket.fill")
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(active ? Color(hexString: "#10B981") : state.accent)
          Text(active ? "Promo Active: \(state.promoBanner)" : "Have a promo code? Tap to apply")
            .font(.system(size: 12.5, weight: active ? .bold : .semibold, design: .rounded))
            .foregroundColor(active ? Color(hexString: "#059669") : secondaryText)
          Spacer()
          Text(active ? "Change" : "Apply")
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundColor(active ? Color(hexString: "#059669") : state.accent)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(active ? Color(hexString: "#10B981").opacity(0.11) : cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 14, style: .continuous)
            .stroke(active ? Color(hexString: "#10B981").opacity(0.38) : subtleStroke, lineWidth: 1)
        )
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  private var networkSelector: some View {
    HStack(spacing: 10) {
      ForEach(networks, id: \.id) { net in
        let isSelected = state.network.lowercased() == net.id
        let netColor = NativeNetworkLogoLoader.color(for: net.id, fallback: state.accent)

        Button {
          UISelectionFeedbackGenerator().selectionChanged()
          onAction("selectNetwork", ["network": net.id])
        } label: {
          VStack(spacing: 6) {
            if let logo = NativeNetworkLogoLoader.image(for: net.id) {
              Image(uiImage: logo)
                .resizable()
                .scaledToFill()
                .frame(width: 38, height: 38)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            } else {
              RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(netColor)
                .frame(width: 38, height: 38)
            }
            Text(net.name)
              .font(.system(size: 11.5, weight: isSelected ? .bold : .medium, design: .rounded))
              .foregroundColor(isSelected ? primaryText : secondaryText)
              .lineLimit(1)
          }
          .frame(maxWidth: .infinity)
          .padding(.vertical, 11)
          .background(cardBg)
          .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: 17, style: .continuous)
              .stroke(isSelected ? netColor : subtleStroke, lineWidth: isSelected ? 1.8 : 1)
          )
        }
        .buttonStyle(NativeSpringButtonStyle())
      }
    }
  }

  private var amountPresetsSection: some View {
    let columns = [
      GridItem(.flexible(), spacing: 10),
      GridItem(.flexible(), spacing: 10),
      GridItem(.flexible(), spacing: 10),
    ]
    return VStack(alignment: .leading, spacing: 10) {
      Text("Select Amount")
        .font(.system(size: 15, weight: .bold, design: .rounded))
        .foregroundColor(primaryText)
        .padding(.horizontal, 2)

      LazyVGrid(columns: columns, spacing: 10) {
        ForEach(quickAmounts, id: \.self) { val in
          let isSelected = state.numericAmount == val
          Button {
            UISelectionFeedbackGenerator().selectionChanged()
            let str = "\(val)"
            withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) {
              state.amount = str
            }
            onAction("amountChanged", ["amount": str])
          } label: {
            Text("₦\(formattedAmount(val))")
              .font(.system(size: 15.5, weight: .bold, design: .rounded))
              .monospacedDigit()
              .foregroundColor(isSelected ? state.accent : primaryText)
              .frame(maxWidth: .infinity)
              .frame(height: 52)
              .background(isSelected ? state.accent.opacity(state.isDark ? 0.16 : 0.08) : cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                  .stroke(isSelected ? state.accent : subtleStroke, lineWidth: isSelected ? 1.8 : 1)
              )
          }
          .buttonStyle(NativeSpringButtonStyle())
        }
      }
    }
  }

  private var customAmountCard: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("Custom Amount")
        .font(.system(size: 12.5, weight: .medium, design: .rounded))
        .foregroundColor(secondaryText)

      HStack(alignment: .firstTextBaseline, spacing: 6) {
        Text("₦")
          .font(.system(size: 26, weight: .bold, design: .rounded))
          .foregroundColor(secondaryText)

        TextField("100", text: Binding(
          get: { state.amount },
          set: { newVal in
            let digits = newVal.filter { $0.isNumber }
            state.amount = digits
            onAction("amountChanged", ["amount": digits])
          }
        ))
        .keyboardType(.numberPad)
        .font(.system(size: 32, weight: .bold, design: .rounded))
        .monospacedDigit()
        .foregroundColor(primaryText)
        .focused($activeField, equals: .amount)
      }

      Divider().opacity(0.45)

      Text("Minimum ₦100")
        .font(.system(size: 11.5, weight: .regular, design: .rounded))
        .foregroundColor(secondaryText)
    }
    .padding(16)
    .background(cardBg)
    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .stroke(activeField == .amount ? state.accent.opacity(0.8) : subtleStroke, lineWidth: activeField == .amount ? 1.5 : 1)
    )
  }

  private var stickyCheckoutBar: some View {
    let canPay = state.numericAmount >= 100 && normalizedPhoneDigits.count >= 10
    return HStack(spacing: 12) {
      if let logo = NativeNetworkLogoLoader.image(for: state.network) {
        Image(uiImage: logo)
          .resizable()
          .scaledToFill()
          .frame(width: 34, height: 34)
          .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
      }

      VStack(alignment: .leading, spacing: 1) {
        Text("\(state.network.uppercased()) Airtime")
          .font(.system(size: 11.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)
        Text("₦\(formattedAmount(state.numericAmount))")
          .font(.system(size: 19, weight: .bold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(primaryText)
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        activeField = nil
        onAction("buy", [:])
      } label: {
        HStack(spacing: 6) {
          if state.loading {
            ProgressView().tint(.white)
          } else {
            Text(canPay ? "Pay Now" : "Continue")
              .font(.system(size: 14.5, weight: .semibold, design: .rounded))
            Image(systemName: "arrow.right")
              .font(.system(size: 12.5, weight: .bold))
          }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 24)
        .frame(height: 48)
        .background(state.accent)
        .clipShape(Capsule())
      }
      .disabled(state.loading)
      .buttonStyle(NativeSpringButtonStyle())
    }
    .padding(.horizontal, 16)
    .padding(.vertical, 13)
    .background(
      Rectangle()
        .fill(.ultraThinMaterial)
        .overlay(Rectangle().fill(state.isDark ? Color(hexString: "#0F172A").opacity(0.75) : Color.white.opacity(0.80)))
        .ignoresSafeArea(edges: .bottom)
    )
    .overlay(Rectangle().fill(subtleStroke).frame(height: 1), alignment: .top)
  }
}


// MARK: - Native SwiftUI Electricity Flow (PlatformView)

struct NativeDiscoItem: Identifiable {
  let id: String
  let name: String
  let imagePath: String
}

final class NativeElectricityState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var walletBalance: String = "₦0.00"

  @Published var step: Int = 0 // 0 = DisCo, 1 = Meter & Verify, 2 = Amount & Pay
  @Published var loadingCatalog: Bool = false
  @Published var discos: [NativeDiscoItem] = []

  @Published var selectedDiscoId: String = ""
  @Published var selectedDiscoName: String = ""
  @Published var selectedDiscoImage: String = ""

  @Published var meterType: String = "prepaid"
  @Published var meterNumber: String = ""
  @Published var verifying: Bool = false
  @Published var customerName: String = ""
  @Published var customerAddress: String = ""

  @Published var amount: String = "2000"
  @Published var phone: String = ""
  @Published var submitting: Bool = false
  @Published var errorMessage: String = ""
  @Published var beneficiaries: [[String: Any]] = []

  var accent: Color { Color(hexString: primaryHex) }

  var numericAmount: Int {
    Int(amount.filter { $0.isNumber }) ?? 0
  }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["walletBalance"] as? String { walletBalance = v }
    if let v = dict["step"] as? Int { step = v }
    if let v = dict["loadingCatalog"] as? Bool { loadingCatalog = v }

    if let rawDiscos = dict["discos"] as? [[String: Any]] {
      discos = rawDiscos.compactMap { item in
        let id = (item["id"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty else { return nil }
        return NativeDiscoItem(
          id: id,
          name: (item["name"] as? String) ?? id.capitalized,
          imagePath: (item["imagePath"] as? String) ?? ""
        )
      }
    }

    if let v = dict["selectedDiscoId"] as? String { selectedDiscoId = v }
    if let v = dict["selectedDiscoName"] as? String { selectedDiscoName = v }
    if let v = dict["selectedDiscoImage"] as? String { selectedDiscoImage = v }

    if let v = dict["meterType"] as? String, !v.isEmpty { meterType = v }
    if let v = dict["meterNumber"] as? String, v != meterNumber { meterNumber = v }
    if let v = dict["verifying"] as? Bool { verifying = v }
    if let v = dict["customerName"] as? String { customerName = v }
    if let v = dict["customerAddress"] as? String { customerAddress = v }

    if let v = dict["amount"] as? String, v != amount { amount = v }
    if let v = dict["phone"] as? String, v != phone { phone = v }
    if let v = dict["submitting"] as? Bool { submitting = v }
    if let v = dict["beneficiaries"] as? [[String: Any]] { beneficiaries = v }
    if let v = dict["errorMessage"] as? String { errorMessage = v }
  }
}

final class NativeElectricityViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeElectricityPlatformView(
      frame: frame,
      viewId: viewId,
      arguments: args,
      messenger: messenger
    )
  }
}

final class NativeElectricityPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeElectricityState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeElectricityView>

  init(
    frame: CGRect,
    viewId: Int64,
    arguments args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    self.channel = FlutterMethodChannel(
      name: "com.vtu.native_ios/electricity_view_\(viewId)",
      binaryMessenger: messenger
    )
    if let dict = args as? [String: Any] {
      self.state.apply(dict)
    }

    let capturedChannel = self.channel
    let rootView = NativeElectricityView(state: self.state) { action, extra in
      var payload = extra
      payload["name"] = action
      capturedChannel.invokeMethod("action", arguments: payload)
    }
    self.hostingController = UIHostingController(rootView: rootView)
    super.init()

    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]

    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.24)) {
            self?.state.apply(dict)
          }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView {
    return hostingController.view
  }
}

struct NativeElectricityView: View {
  @ObservedObject var state: NativeElectricityState
  let onAction: (String, [String: Any]) -> Void

  @State private var searchQuery: String = ""
  @FocusState private var activeField: Field?
  private enum Field { case search, meter, amount, phone }

  private let quickAmounts: [Int] = [1000, 2000, 5000, 10000, 15000, 20000]
  private static var discoLogoCache: [String: UIImage] = [:]

  private func discoImage(for path: String) -> UIImage? {
    guard !path.isEmpty else { return nil }
    if let cached = Self.discoLogoCache[path] { return cached }
    let key = FlutterDartProject.lookupKey(forAsset: path)
    if let fullPath = Bundle.main.path(forResource: key, ofType: nil),
       let img = UIImage(contentsOfFile: fullPath) {
      Self.discoLogoCache[path] = img
      return img
    }
    return nil
  }

  private var bgColor: Color {
    state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7")
  }

  private var cardBg: Color {
    state.isDark ? Color(hexString: "#172033") : Color.white
  }

  private var subtleStroke: Color {
    state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045)
  }

  private var primaryText: Color {
    state.isDark ? Color.white : Color(hexString: "#0F172A")
  }

  private var secondaryText: Color {
    state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B")
  }

  private var filteredDiscos: [NativeDiscoItem] {
    let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    guard !q.isEmpty else { return state.discos }
    return state.discos.filter { $0.name.lowercased().contains(q) || $0.id.lowercased().contains(q) }
  }

  private func formattedAmount(_ val: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    return f.string(from: NSNumber(value: val)) ?? "\(val)"
  }

  var body: some View {
    ZStack(alignment: .bottom) {
      bgColor.ignoresSafeArea()

      VStack(spacing: 0) {
        headerBar
          .padding(.horizontal, 16)
          .padding(.top, 6)
          .padding(.bottom, 12)

        ScrollView(.vertical, showsIndicators: false) {
          Group {
            if state.step == 0 {
              discoListStep
            } else if state.step == 1 {
              meterVerifyStep
            } else {
              amountPayStep
            }
          }
          .padding(.horizontal, 16)
          .padding(.top, 2)
          .padding(.bottom, state.step == 2 ? 116 : 36)
        }
        .onTapGesture { activeField = nil }
      }

      if state.step == 2 {
        stickyPayBar
          .transition(.move(edge: .bottom).combined(with: .opacity))
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private var headerTitle: String {
    switch state.step {
    case 1: return state.selectedDiscoName.isEmpty ? "Meter Details" : state.selectedDiscoName
    case 2: return "Electricity"
    default: return "Electricity"
    }
  }

  private var headerBar: some View {
    HStack {
      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        activeField = nil
        if state.step > 0 {
          onAction("stepBack", [:])
        } else {
          onAction("back", [:])
        }
      } label: {
        Image(systemName: "chevron.left")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(primaryText)
          .frame(width: 38, height: 38)
          .background(cardBg)
          .clipShape(Circle())
      }
      .buttonStyle(NativeSpringButtonStyle())

      Spacer()

      VStack(spacing: 1) {
        Text(headerTitle)
          .font(.system(size: 17.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
          .lineLimit(1)
        Text("Balance \(state.walletBalance)")
          .font(.system(size: 11.5, weight: .medium, design: .rounded))
          .monospacedDigit()
          .foregroundColor(secondaryText)
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("openHistory", [:])
      } label: {
        Image(systemName: "clock")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(primaryText)
          .frame(width: 38, height: 38)
          .background(cardBg)
          .clipShape(Circle())
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  // MARK: - Step 0: DisCo Picker

  private var discoListStep: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 9) {
        Image(systemName: "magnifyingglass")
          .foregroundColor(secondaryText)
        TextField("Search electricity provider", text: $searchQuery)
          .font(.system(size: 15, design: .rounded))
          .foregroundColor(primaryText)
          .focused($activeField, equals: .search)
        if !searchQuery.isEmpty {
          Button {
            searchQuery = ""
          } label: {
            Image(systemName: "xmark.circle.fill")
              .foregroundColor(secondaryText.opacity(0.6))
          }
        }
      }
      .padding(.horizontal, 14)
      .padding(.vertical, 11)
      .background(cardBg)
      .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
      .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(subtleStroke, lineWidth: 1))

      if !state.beneficiaries.isEmpty {
        ScrollView(.horizontal, showsIndicators: false) {
          HStack(spacing: 8) {
            ForEach(Array(state.beneficiaries.enumerated()), id: \.offset) { _, ben in
              let bid = (ben["id"] as? String) ?? ""
              let label = (ben["label"] as? String) ?? ""
              let identifier = (ben["identifier"] as? String) ?? ""
              let provider = (ben["provider"] as? String) ?? ""
              HStack(spacing: 6) {
                Button {
                  UIImpactFeedbackGenerator(style: .light).impactOccurred()
                  onAction("selectBeneficiary", ["identifier": identifier, "provider": provider])
                } label: {
                  HStack(spacing: 5) {
                    Image(systemName: "star.fill")
                      .font(.system(size: 10))
                      .foregroundColor(Color(hexString: "#F59E0B"))
                    Text("\(label) • \(identifier)")
                      .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                      .monospacedDigit()
                      .foregroundColor(primaryText)
                  }
                }
                if !bid.isEmpty {
                  Button {
                    onAction("deleteBeneficiary", ["id": bid])
                  } label: {
                    Image(systemName: "xmark")
                      .font(.system(size: 9.5, weight: .bold))
                      .foregroundColor(secondaryText)
                  }
                }
              }
              .padding(.horizontal, 11)
              .padding(.vertical, 6)
              .background(cardBg)
              .clipShape(Capsule())
              .overlay(Capsule().stroke(subtleStroke, lineWidth: 1))
            }
          }
        }
      }

      if state.loadingCatalog && state.discos.isEmpty {
        VStack(spacing: 12) {
          ProgressView()
          Text("Loading providers...")
            .font(.system(size: 13.5, design: .rounded))
            .foregroundColor(secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
      } else {
        VStack(spacing: 0) {
          ForEach(Array(filteredDiscos.enumerated()), id: \.element.id) { idx, disco in
            Button {
              UISelectionFeedbackGenerator().selectionChanged()
              activeField = nil
              onAction("selectDisco", [
                "id": disco.id,
                "name": disco.name,
                "imagePath": disco.imagePath,
              ])
            } label: {
              HStack(spacing: 13) {
                discoAvatar(path: disco.imagePath, size: 42)

                Text(disco.name)
                  .font(.system(size: 15, weight: .semibold, design: .rounded))
                  .foregroundColor(primaryText)

                Spacer()

                Image(systemName: "chevron.right")
                  .font(.system(size: 12.5, weight: .semibold))
                  .foregroundColor(secondaryText.opacity(0.6))
              }
              .padding(.horizontal, 14)
              .padding(.vertical, 12)
              .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if idx < filteredDiscos.count - 1 {
              Divider()
                .padding(.leading, 69)
                .padding(.trailing, 14)
                .opacity(state.isDark ? 0.25 : 0.6)
            }
          }
        }
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
      }
    }
  }

  // MARK: - Step 1: Meter Verification

  private var meterVerifyStep: some View {
    VStack(spacing: 18) {
      VStack(spacing: 10) {
        discoAvatar(path: state.selectedDiscoImage, size: 62)
        Text(state.selectedDiscoName)
          .font(.system(size: 16.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
      }
      .padding(.top, 8)

      Picker("Meter Type", selection: Binding(
        get: { state.meterType },
        set: { newVal in
          UISelectionFeedbackGenerator().selectionChanged()
          state.meterType = newVal
          onAction("meterTypeChanged", ["meterType": newVal])
        }
      )) {
        Text("Prepaid").tag("prepaid")
        Text("Postpaid").tag("postpaid")
      }
      .pickerStyle(.segmented)

      VStack(alignment: .leading, spacing: 8) {
        Text("Meter Number")
          .font(.system(size: 12.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)

        HStack(spacing: 8) {
          TextField("Enter meter number", text: Binding(
            get: { state.meterNumber },
            set: { newVal in
              let digits = newVal.filter { $0.isNumber }
              state.meterNumber = digits
              onAction("meterChanged", ["meterNumber": digits])
            }
          ))
          .keyboardType(.numberPad)
          .font(.system(size: 21, weight: .semibold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(primaryText)
          .focused($activeField, equals: .meter)

          if state.meterNumber.count >= 6 {
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("saveBeneficiary", [:])
            } label: {
              Image(systemName: "bookmark.fill")
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(Color(hexString: "#D97706"))
                .frame(width: 32, height: 32)
                .background(Color(hexString: "#F59E0B").opacity(0.14))
                .clipShape(Circle())
            }
            .buttonStyle(NativeSpringButtonStyle())
          }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(activeField == .meter ? state.accent.opacity(0.8) : subtleStroke, lineWidth: activeField == .meter ? 1.5 : 1)
        )

        if !state.beneficiaries.isEmpty {
          ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
              ForEach(Array(state.beneficiaries.enumerated()), id: \.offset) { _, ben in
                let bid = (ben["id"] as? String) ?? ""
                let label = (ben["label"] as? String) ?? ""
                let identifier = (ben["identifier"] as? String) ?? ""
                let provider = (ben["provider"] as? String) ?? ""
                let isMatch = state.meterNumber == identifier && !identifier.isEmpty
                HStack(spacing: 6) {
                  Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onAction("selectBeneficiary", ["identifier": identifier, "provider": provider])
                  } label: {
                    HStack(spacing: 5) {
                      Image(systemName: "star.fill")
                        .font(.system(size: 10))
                        .foregroundColor(Color(hexString: "#F59E0B"))
                      Text("\(label) • \(identifier)")
                        .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(isMatch ? state.accent : primaryText)
                    }
                  }
                  if !bid.isEmpty {
                    Button {
                      onAction("deleteBeneficiary", ["id": bid])
                    } label: {
                      Image(systemName: "xmark")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundColor(secondaryText)
                    }
                  }
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(isMatch ? state.accent.opacity(0.11) : cardBg)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isMatch ? state.accent : subtleStroke, lineWidth: 1))
              }
            }
          }
        }
      }

      if !state.errorMessage.isEmpty {
        Text(state.errorMessage)
          .font(.system(size: 12.5, weight: .medium, design: .rounded))
          .foregroundColor(.red)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.horizontal, 4)
      }

      Button {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        activeField = nil
        onAction("verifyMeter", [:])
      } label: {
        HStack(spacing: 8) {
          if state.verifying {
            ProgressView().tint(.white)
          } else {
            Text("Verify Meter")
              .font(.system(size: 16, weight: .semibold, design: .rounded))
            Image(systemName: "checkmark.shield")
              .font(.system(size: 15, weight: .semibold))
          }
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(state.meterNumber.count >= 5 ? state.accent : state.accent.opacity(0.45))
        .clipShape(Capsule())
      }
      .disabled(state.verifying || state.meterNumber.count < 5)
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  // MARK: - Step 2: Amount & Pay

  private var amountPayStep: some View {
    VStack(alignment: .leading, spacing: 18) {
      // Verified Customer Card
      HStack(spacing: 12) {
        discoAvatar(path: state.selectedDiscoImage, size: 42)
        VStack(alignment: .leading, spacing: 2) {
          HStack(spacing: 5) {
            Text(state.customerName.isEmpty ? "Verified Meter" : state.customerName)
              .font(.system(size: 14.5, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
              .lineLimit(1)
            Image(systemName: "checkmark.seal.fill")
              .font(.system(size: 13))
              .foregroundColor(Color(hexString: "#10B981"))
          }
          Text("\(state.selectedDiscoName) • \(state.meterType.capitalized) • \(state.meterNumber)")
            .font(.system(size: 11.5))
            .foregroundColor(secondaryText)
            .lineLimit(1)
        }
        Spacer()
      }
      .padding(14)
      .background(cardBg)
      .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
      .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color(hexString: "#10B981").opacity(0.32), lineWidth: 1.2))

      // Quick Amounts
      let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
      ]
      VStack(alignment: .leading, spacing: 10) {
        Text("Select Amount")
          .font(.system(size: 15, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
          .padding(.horizontal, 2)

        LazyVGrid(columns: columns, spacing: 10) {
          ForEach(quickAmounts, id: \.self) { val in
            let isSelected = state.numericAmount == val
            Button {
              UISelectionFeedbackGenerator().selectionChanged()
              let str = "\(val)"
              withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) {
                state.amount = str
              }
              onAction("amountChanged", ["amount": str])
            } label: {
              Text("₦\(formattedAmount(val))")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundColor(isSelected ? state.accent : primaryText)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(isSelected ? state.accent.opacity(state.isDark ? 0.16 : 0.08) : cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                .overlay(
                  RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(isSelected ? state.accent : subtleStroke, lineWidth: isSelected ? 1.8 : 1)
                )
            }
            .buttonStyle(NativeSpringButtonStyle())
          }
        }
      }

      // Custom Amount
      VStack(alignment: .leading, spacing: 8) {
        Text("Custom Amount")
          .font(.system(size: 12.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)

        HStack(alignment: .firstTextBaseline, spacing: 6) {
          Text("₦")
            .font(.system(size: 26, weight: .bold, design: .rounded))
            .foregroundColor(secondaryText)
          TextField("2000", text: Binding(
            get: { state.amount },
            set: { newVal in
              let digits = newVal.filter { $0.isNumber }
              state.amount = digits
              onAction("amountChanged", ["amount": digits])
            }
          ))
          .keyboardType(.numberPad)
          .font(.system(size: 32, weight: .bold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(primaryText)
          .focused($activeField, equals: .amount)
        }
        Divider().opacity(0.45)
        Text("Minimum ₦500")
          .font(.system(size: 11.5))
          .foregroundColor(secondaryText)
      }
      .padding(16)
      .background(cardBg)
      .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
      .overlay(
        RoundedRectangle(cornerRadius: 20, style: .continuous)
          .stroke(activeField == .amount ? state.accent.opacity(0.8) : subtleStroke, lineWidth: activeField == .amount ? 1.5 : 1)
      )

      // Phone for Token SMS
      VStack(alignment: .leading, spacing: 7) {
        Text("Phone Number (for token SMS)")
          .font(.system(size: 12.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)
        TextField("0803 123 4567", text: Binding(
          get: { state.phone },
          set: { newVal in
            state.phone = newVal
            onAction("phoneChanged", ["phone": newVal])
          }
        ))
        .keyboardType(.phonePad)
        .font(.system(size: 17, weight: .semibold, design: .rounded))
        .monospacedDigit()
        .foregroundColor(primaryText)
        .focused($activeField, equals: .phone)
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(activeField == .phone ? state.accent.opacity(0.8) : subtleStroke, lineWidth: activeField == .phone ? 1.5 : 1)
        )
      }

      if !state.errorMessage.isEmpty {
        Text(state.errorMessage)
          .font(.system(size: 12.5, weight: .medium, design: .rounded))
          .foregroundColor(.red)
          .padding(.horizontal, 4)
      }
    }
  }

  private var stickyPayBar: some View {
    HStack(spacing: 12) {
      VStack(alignment: .leading, spacing: 1) {
        Text("\(state.selectedDiscoName) • \(state.meterType.capitalized)")
          .font(.system(size: 11.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)
          .lineLimit(1)
        Text("₦\(formattedAmount(state.numericAmount))")
          .font(.system(size: 19, weight: .bold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(primaryText)
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        activeField = nil
        onAction("buy", [:])
      } label: {
        HStack(spacing: 6) {
          if state.submitting {
            ProgressView().tint(.white)
          } else {
            Text("Pay Now")
              .font(.system(size: 14.5, weight: .semibold, design: .rounded))
            Image(systemName: "arrow.right")
              .font(.system(size: 12.5, weight: .bold))
          }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 24)
        .frame(height: 48)
        .background(state.accent)
        .clipShape(Capsule())
      }
      .disabled(state.submitting)
      .buttonStyle(NativeSpringButtonStyle())
    }
    .padding(.horizontal, 16)
    .padding(.vertical, 13)
    .background(
      Rectangle()
        .fill(.ultraThinMaterial)
        .overlay(Rectangle().fill(state.isDark ? Color(hexString: "#0F172A").opacity(0.75) : Color.white.opacity(0.80)))
        .ignoresSafeArea(edges: .bottom)
    )
    .overlay(Rectangle().fill(subtleStroke).frame(height: 1), alignment: .top)
  }

  private func discoAvatar(path: String, size: CGFloat) -> some View {
    Group {
      if let img = discoImage(for: path) {
        Image(uiImage: img)
          .resizable()
          .scaledToFill()
          .frame(width: size, height: size)
          .background(Color.white)
          .clipShape(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
              .stroke(subtleStroke, lineWidth: 1)
          )
      } else {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
          .fill(Color(hexString: "#EA580C").opacity(0.14))
          .frame(width: size, height: size)
          .overlay(
            Image(systemName: "bolt.fill")
              .font(.system(size: size * 0.44, weight: .bold))
              .foregroundColor(Color(hexString: "#EA580C"))
          )
      }
    }
  }
}


// MARK: - Native SwiftUI Processing Order Overlay

private struct NativeProcessingOverlayView: View {
  let title: String
  let accent: Color
  let isDark: Bool

  @State private var rotation: Double = 0
  @State private var pulse: Bool = false
  @State private var stepIndex: Int = 0

  private let steps = [
    "Validating request…",
    "Connecting to provider…",
    "Securing transaction…",
    "Almost done…",
  ]

  private let timer = Timer.publish(every: 1.5, on: .main, in: .common).autoconnect()

  var body: some View {
    ZStack {
      Rectangle()
        .fill(.ultraThinMaterial)
        .overlay(Color.black.opacity(isDark ? 0.34 : 0.16))
        .ignoresSafeArea()

      VStack(spacing: 18) {
        ZStack {
          // Soft track ring
          Circle()
            .stroke(accent.opacity(isDark ? 0.22 : 0.14), lineWidth: 5)
            .frame(width: 68, height: 68)

          // Crisp rotating gradient arc
          Circle()
            .trim(from: 0.0, to: 0.72)
            .stroke(
              AngularGradient(
                gradient: Gradient(colors: [
                  accent.opacity(0.05),
                  accent.opacity(0.6),
                  accent,
                ]),
                center: .center
              ),
              style: StrokeStyle(lineWidth: 5, lineCap: .round)
            )
            .frame(width: 68, height: 68)
            .rotationEffect(.degrees(rotation))

          // Calm pulsing shield center
          Circle()
            .fill(accent.opacity(isDark ? 0.20 : 0.10))
            .frame(width: 44, height: 44)
            .scaleEffect(pulse ? 1.06 : 0.94)

          Image(systemName: "lock.shield.fill")
            .font(.system(size: 20, weight: .semibold))
            .foregroundColor(accent)
            .scaleEffect(pulse ? 1.04 : 0.96)
        }

        VStack(spacing: 5) {
          Text(title)
            .font(.system(size: 17.5, weight: .bold, design: .rounded))
            .foregroundColor(isDark ? .white : Color(hexString: "#0F172A"))
            .multilineTextAlignment(.center)

          Text(steps[stepIndex])
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundColor(isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B"))
            .id(stepIndex)
            .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
      }
      .padding(.horizontal, 30)
      .padding(.vertical, 28)
      .frame(width: 268)
      .background(
        RoundedRectangle(cornerRadius: 26, style: .continuous)
          .fill(.regularMaterial)
          .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
              .fill(isDark ? Color(hexString: "#172033").opacity(0.72) : Color.white.opacity(0.84))
          )
      )
      .overlay(
        RoundedRectangle(cornerRadius: 26, style: .continuous)
          .stroke(isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06), lineWidth: 1)
      )
      .shadow(color: .black.opacity(isDark ? 0.45 : 0.14), radius: 28, y: 12)
    }
    .preferredColorScheme(isDark ? .dark : .light)
    .onAppear {
      withAnimation(.linear(duration: 0.95).repeatForever(autoreverses: false)) {
        rotation = 360
      }
      withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
        pulse = true
      }
    }
    .onReceive(timer) { _ in
      withAnimation(.easeInOut(duration: 0.3)) {
        stepIndex = (stepIndex + 1) % steps.count
      }
    }
  }
}


// MARK: - Native SwiftUI Cable TV Flow (PlatformView)

struct NativeCableProviderItem: Identifiable {
  let id: String
  let name: String
  let imagePath: String
}

struct NativeCablePackageItem: Identifiable {
  let id: String
  let code: String
  let name: String
  let price: String
}

final class NativeCableState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var walletBalance: String = "₦0.00"

  @Published var step: Int = 0 // 0 = Provider, 1 = Smartcard/Verify, 2 = Packages & Pay
  @Published var providers: [NativeCableProviderItem] = []

  @Published var selectedProviderId: String = ""
  @Published var selectedProviderName: String = ""
  @Published var selectedProviderImage: String = ""

  @Published var smartcardNumber: String = ""
  @Published var verifying: Bool = false
  @Published var customerName: String = ""

  @Published var loadingPackages: Bool = false
  @Published var packages: [NativeCablePackageItem] = []
  @Published var selectedPackageCode: String = ""
  @Published var phone: String = ""
  @Published var submitting: Bool = false
  @Published var errorMessage: String = ""
  @Published var beneficiaries: [[String: Any]] = []

  var accent: Color { Color(hexString: primaryHex) }

  var selectedPackage: NativeCablePackageItem? {
    guard !selectedPackageCode.isEmpty else { return packages.first }
    return packages.first(where: { $0.code == selectedPackageCode }) ?? packages.first
  }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["walletBalance"] as? String { walletBalance = v }
    if let v = dict["step"] as? Int { step = v }

    if let raw = dict["providers"] as? [[String: Any]] {
      providers = raw.compactMap { item in
        let id = (item["id"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty else { return nil }
        return NativeCableProviderItem(
          id: id,
          name: (item["name"] as? String) ?? id.uppercased(),
          imagePath: (item["imagePath"] as? String) ?? ""
        )
      }
    }

    if let v = dict["selectedProviderId"] as? String { selectedProviderId = v }
    if let v = dict["selectedProviderName"] as? String { selectedProviderName = v }
    if let v = dict["selectedProviderImage"] as? String { selectedProviderImage = v }

    if let v = dict["smartcardNumber"] as? String, v != smartcardNumber { smartcardNumber = v }
    if let v = dict["verifying"] as? Bool { verifying = v }
    if let v = dict["customerName"] as? String { customerName = v }
    if let v = dict["beneficiaries"] as? [[String: Any]] { beneficiaries = v }

    if let v = dict["loadingPackages"] as? Bool { loadingPackages = v }
    if let rawPkgs = dict["packages"] as? [[String: Any]] {
      packages = rawPkgs.compactMap { item in
        let code = (item["code"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !code.isEmpty else { return nil }
        return NativeCablePackageItem(
          id: code,
          code: code,
          name: (item["name"] as? String) ?? code,
          price: (item["price"] as? String) ?? "₦0"
        )
      }
    }
    if let v = dict["selectedPackageCode"] as? String { selectedPackageCode = v }
    if let v = dict["phone"] as? String, v != phone { phone = v }
    if let v = dict["submitting"] as? Bool { submitting = v }
    if let v = dict["errorMessage"] as? String { errorMessage = v }
  }
}

final class NativeCableViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeCablePlatformView(
      frame: frame,
      viewId: viewId,
      arguments: args,
      messenger: messenger
    )
  }
}

final class NativeCablePlatformView: NSObject, FlutterPlatformView {
  private let state = NativeCableState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeCableView>

  init(
    frame: CGRect,
    viewId: Int64,
    arguments args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    self.channel = FlutterMethodChannel(
      name: "com.vtu.native_ios/cable_view_\(viewId)",
      binaryMessenger: messenger
    )
    if let dict = args as? [String: Any] {
      self.state.apply(dict)
    }

    let capturedChannel = self.channel
    let rootView = NativeCableView(state: self.state) { action, extra in
      var payload = extra
      payload["name"] = action
      capturedChannel.invokeMethod("action", arguments: payload)
    }
    self.hostingController = UIHostingController(rootView: rootView)
    super.init()

    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]

    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.24)) {
            self?.state.apply(dict)
          }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView {
    return hostingController.view
  }
}

struct NativeCableView: View {
  @ObservedObject var state: NativeCableState
  let onAction: (String, [String: Any]) -> Void

  @FocusState private var activeField: Field?
  private enum Field { case smartcard, phone }

  private static var cableLogoCache: [String: UIImage] = [:]

  private func cableLogo(for path: String) -> UIImage? {
    guard !path.isEmpty else { return nil }
    if let cached = Self.cableLogoCache[path] { return cached }
    let key = FlutterDartProject.lookupKey(forAsset: path)
    if let fullPath = Bundle.main.path(forResource: key, ofType: nil),
       let img = UIImage(contentsOfFile: fullPath) {
      Self.cableLogoCache[path] = img
      return img
    }
    return nil
  }

  private var bgColor: Color {
    state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7")
  }

  private var cardBg: Color {
    state.isDark ? Color(hexString: "#172033") : Color.white
  }

  private var subtleStroke: Color {
    state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045)
  }

  private var primaryText: Color {
    state.isDark ? Color.white : Color(hexString: "#0F172A")
  }

  private var secondaryText: Color {
    state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B")
  }

  var body: some View {
    ZStack(alignment: .bottom) {
      bgColor.ignoresSafeArea()

      VStack(spacing: 0) {
        headerBar
          .padding(.horizontal, 16)
          .padding(.top, 6)
          .padding(.bottom, 12)

        ScrollView(.vertical, showsIndicators: false) {
          Group {
            if state.step == 0 {
              providerGridStep
            } else if state.step == 1 {
              smartcardStep
            } else {
              packagesStep
            }
          }
          .padding(.horizontal, 16)
          .padding(.top, 2)
          .padding(.bottom, state.step == 2 ? 116 : 36)
        }
        .onTapGesture { activeField = nil }
      }

      if state.step == 2, let pkg = state.selectedPackage {
        stickyPayBar(pkg: pkg)
          .transition(.move(edge: .bottom).combined(with: .opacity))
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private var headerTitle: String {
    switch state.step {
    case 1: return state.selectedProviderName.isEmpty ? "Smartcard" : state.selectedProviderName
    case 2: return state.selectedProviderName.isEmpty ? "Packages" : state.selectedProviderName
    default: return "Cable TV"
    }
  }

  private var headerBar: some View {
    HStack {
      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        activeField = nil
        if state.step > 0 {
          onAction("stepBack", [:])
        } else {
          onAction("back", [:])
        }
      } label: {
        Image(systemName: "chevron.left")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(primaryText)
          .frame(width: 38, height: 38)
          .background(cardBg)
          .clipShape(Circle())
      }
      .buttonStyle(NativeSpringButtonStyle())

      Spacer()

      VStack(spacing: 1) {
        Text(headerTitle)
          .font(.system(size: 17.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
          .lineLimit(1)
        Text("Balance \(state.walletBalance)")
          .font(.system(size: 11.5, weight: .medium, design: .rounded))
          .monospacedDigit()
          .foregroundColor(secondaryText)
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("openHistory", [:])
      } label: {
        Image(systemName: "clock")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(primaryText)
          .frame(width: 38, height: 38)
          .background(cardBg)
          .clipShape(Circle())
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  private var providerGridStep: some View {
    let columns = [
      GridItem(.flexible(), spacing: 12),
      GridItem(.flexible(), spacing: 12),
    ]
    return VStack(alignment: .leading, spacing: 12) {
      if !state.beneficiaries.isEmpty {
        ScrollView(.horizontal, showsIndicators: false) {
          HStack(spacing: 8) {
            ForEach(Array(state.beneficiaries.enumerated()), id: \.offset) { _, ben in
              let bid = (ben["id"] as? String) ?? ""
              let label = (ben["label"] as? String) ?? ""
              let identifier = (ben["identifier"] as? String) ?? ""
              let provider = (ben["provider"] as? String) ?? ""
              HStack(spacing: 6) {
                Button {
                  UIImpactFeedbackGenerator(style: .light).impactOccurred()
                  onAction("selectBeneficiary", ["identifier": identifier, "provider": provider])
                } label: {
                  HStack(spacing: 5) {
                    Image(systemName: "star.fill")
                      .font(.system(size: 10))
                      .foregroundColor(Color(hexString: "#F59E0B"))
                    Text("\(label) • \(identifier)")
                      .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                      .monospacedDigit()
                      .foregroundColor(primaryText)
                  }
                }
                if !bid.isEmpty {
                  Button {
                    onAction("deleteBeneficiary", ["id": bid])
                  } label: {
                    Image(systemName: "xmark")
                      .font(.system(size: 9.5, weight: .bold))
                      .foregroundColor(secondaryText)
                  }
                }
              }
              .padding(.horizontal, 11)
              .padding(.vertical, 6)
              .background(cardBg)
              .clipShape(Capsule())
              .overlay(Capsule().stroke(subtleStroke, lineWidth: 1))
            }
          }
        }
      }
      LazyVGrid(columns: columns, spacing: 12) {
        ForEach(state.providers) { provider in
          Button {
            UISelectionFeedbackGenerator().selectionChanged()
            onAction("selectProvider", [
              "id": provider.id,
              "name": provider.name,
              "imagePath": provider.imagePath,
            ])
          } label: {
            VStack(spacing: 12) {
              providerAvatar(path: provider.imagePath, size: 58)
              Text(provider.name)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(primaryText)
                .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(subtleStroke, lineWidth: 1))
          }
          .buttonStyle(NativeSpringButtonStyle())
        }
      }
    }
    .padding(.top, 4)
  }

  private var smartcardStep: some View {
    let isShowmax = state.selectedProviderId.lowercased() == "showmax"
    return VStack(spacing: 18) {
      VStack(spacing: 10) {
        providerAvatar(path: state.selectedProviderImage, size: 64)
        Text(state.selectedProviderName)
          .font(.system(size: 17, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
      }
      .padding(.top, 8)

      VStack(alignment: .leading, spacing: 8) {
        Text(isShowmax ? "Phone Number" : "Smartcard / IUC Number")
          .font(.system(size: 12.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)

        HStack(spacing: 8) {
          TextField(isShowmax ? "Enter phone number" : "Enter smartcard number", text: Binding(
            get: { state.smartcardNumber },
            set: { newVal in
              let digits = newVal.filter { $0.isNumber }
              state.smartcardNumber = digits
              onAction("smartcardChanged", ["smartcard": digits])
            }
          ))
          .keyboardType(.numberPad)
          .font(.system(size: 21, weight: .semibold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(primaryText)
          .focused($activeField, equals: .smartcard)

          if state.smartcardNumber.count >= 6 {
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("saveBeneficiary", [:])
            } label: {
              Image(systemName: "bookmark.fill")
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(Color(hexString: "#D97706"))
                .frame(width: 32, height: 32)
                .background(Color(hexString: "#F59E0B").opacity(0.14))
                .clipShape(Circle())
            }
            .buttonStyle(NativeSpringButtonStyle())
          }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(activeField == .smartcard ? state.accent.opacity(0.8) : subtleStroke, lineWidth: activeField == .smartcard ? 1.5 : 1)
        )

        if !state.beneficiaries.isEmpty {
          ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
              ForEach(Array(state.beneficiaries.enumerated()), id: \.offset) { _, ben in
                let bid = (ben["id"] as? String) ?? ""
                let label = (ben["label"] as? String) ?? ""
                let identifier = (ben["identifier"] as? String) ?? ""
                let provider = (ben["provider"] as? String) ?? ""
                let isMatch = state.smartcardNumber == identifier && !identifier.isEmpty
                HStack(spacing: 6) {
                  Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onAction("selectBeneficiary", ["identifier": identifier, "provider": provider])
                  } label: {
                    HStack(spacing: 5) {
                      Image(systemName: "star.fill")
                        .font(.system(size: 10))
                        .foregroundColor(Color(hexString: "#F59E0B"))
                      Text("\(label) • \(identifier)")
                        .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(isMatch ? state.accent : primaryText)
                    }
                  }
                  if !bid.isEmpty {
                    Button {
                      onAction("deleteBeneficiary", ["id": bid])
                    } label: {
                      Image(systemName: "xmark")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundColor(secondaryText)
                    }
                  }
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(isMatch ? state.accent.opacity(0.11) : cardBg)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isMatch ? state.accent : subtleStroke, lineWidth: 1))
              }
            }
          }
        }
      }

      if !state.errorMessage.isEmpty {
        Text(state.errorMessage)
          .font(.system(size: 12.5, weight: .medium, design: .rounded))
          .foregroundColor(.red)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.horizontal, 4)
      }

      Button {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        activeField = nil
        onAction("verifySmartcard", [:])
      } label: {
        HStack(spacing: 8) {
          if state.verifying {
            ProgressView().tint(.white)
          } else {
            Text(isShowmax ? "Continue" : "Verify Smartcard")
              .font(.system(size: 16, weight: .semibold, design: .rounded))
            Image(systemName: isShowmax ? "arrow.right" : "checkmark.shield")
              .font(.system(size: 15, weight: .semibold))
          }
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(state.smartcardNumber.count >= 5 ? state.accent : state.accent.opacity(0.45))
        .clipShape(Capsule())
      }
      .disabled(state.verifying || state.smartcardNumber.count < 5)
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  private var packagesStep: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack(spacing: 12) {
        providerAvatar(path: state.selectedProviderImage, size: 42)
        VStack(alignment: .leading, spacing: 2) {
          HStack(spacing: 5) {
            Text(state.customerName.isEmpty ? state.selectedProviderName : state.customerName)
              .font(.system(size: 14.5, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
              .lineLimit(1)
            if !state.customerName.isEmpty {
              Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 13))
                .foregroundColor(Color(hexString: "#10B981"))
            }
          }
          Text(state.smartcardNumber)
            .font(.system(size: 12))
            .monospacedDigit()
            .foregroundColor(secondaryText)
        }
        Spacer()
      }
      .padding(14)
      .background(cardBg)
      .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
      .overlay(
        RoundedRectangle(cornerRadius: 18, style: .continuous)
          .stroke(
            state.customerName.isEmpty ? subtleStroke : Color(hexString: "#10B981").opacity(0.32),
            lineWidth: 1.2
          )
      )

      VStack(alignment: .leading, spacing: 10) {
        Text("Select Bouquet")
          .font(.system(size: 15, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
          .padding(.horizontal, 2)

        if state.loadingPackages && state.packages.isEmpty {
          VStack(spacing: 10) {
            ProgressView()
            Text("Loading packages...")
              .font(.system(size: 13, design: .rounded))
              .foregroundColor(secondaryText)
          }
          .frame(maxWidth: .infinity)
          .padding(.vertical, 36)
          .background(cardBg)
          .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        } else {
          VStack(spacing: 0) {
            ForEach(Array(state.packages.enumerated()), id: \.element.id) { idx, pkg in
              let isSelected = state.selectedPackage?.code == pkg.code
              Button {
                UISelectionFeedbackGenerator().selectionChanged()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.8)) {
                  state.selectedPackageCode = pkg.code
                }
                onAction("selectPackage", ["code": pkg.code])
              } label: {
                HStack(spacing: 12) {
                  Text(pkg.name)
                    .font(.system(size: 14.5, weight: isSelected ? .bold : .medium, design: .rounded))
                    .foregroundColor(primaryText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                  Spacer(minLength: 8)

                  Text(pkg.price)
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(isSelected ? state.accent : primaryText)

                  if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                      .font(.system(size: 18))
                      .foregroundColor(state.accent)
                  }
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 14)
                .background(isSelected ? state.accent.opacity(state.isDark ? 0.14 : 0.06) : Color.clear)
                .contentShape(Rectangle())
              }
              .buttonStyle(.plain)

              if idx < state.packages.count - 1 {
                Divider()
                  .padding(.horizontal, 15)
                  .opacity(state.isDark ? 0.25 : 0.55)
              }
            }
          }
          .background(cardBg)
          .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
          .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
        }
      }

      VStack(alignment: .leading, spacing: 7) {
        Text("Phone Number")
          .font(.system(size: 12.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)
        TextField("0803 123 4567", text: Binding(
          get: { state.phone },
          set: { newVal in
            state.phone = newVal
            onAction("phoneChanged", ["phone": newVal])
          }
        ))
        .keyboardType(.phonePad)
        .font(.system(size: 17, weight: .semibold, design: .rounded))
        .monospacedDigit()
        .foregroundColor(primaryText)
        .focused($activeField, equals: .phone)
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(activeField == .phone ? state.accent.opacity(0.8) : subtleStroke, lineWidth: activeField == .phone ? 1.5 : 1)
        )
      }

      if !state.errorMessage.isEmpty {
        Text(state.errorMessage)
          .font(.system(size: 12.5, weight: .medium, design: .rounded))
          .foregroundColor(.red)
          .padding(.horizontal, 4)
      }
    }
  }

  private func stickyPayBar(pkg: NativeCablePackageItem) -> some View {
    HStack(spacing: 12) {
      VStack(alignment: .leading, spacing: 1) {
        Text(pkg.name)
          .font(.system(size: 11.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)
          .lineLimit(1)
        Text(pkg.price)
          .font(.system(size: 19, weight: .bold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(primaryText)
      }

      Spacer()

      Button {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        activeField = nil
        onAction("buy", [:])
      } label: {
        HStack(spacing: 6) {
          if state.submitting {
            ProgressView().tint(.white)
          } else {
            Text("Pay Now")
              .font(.system(size: 14.5, weight: .semibold, design: .rounded))
            Image(systemName: "arrow.right")
              .font(.system(size: 12.5, weight: .bold))
          }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 24)
        .frame(height: 48)
        .background(state.accent)
        .clipShape(Capsule())
      }
      .disabled(state.submitting)
      .buttonStyle(NativeSpringButtonStyle())
    }
    .padding(.horizontal, 16)
    .padding(.vertical, 13)
    .background(
      Rectangle()
        .fill(.ultraThinMaterial)
        .overlay(Rectangle().fill(state.isDark ? Color(hexString: "#0F172A").opacity(0.75) : Color.white.opacity(0.80)))
        .ignoresSafeArea(edges: .bottom)
    )
    .overlay(Rectangle().fill(subtleStroke).frame(height: 1), alignment: .top)
  }

  private func providerAvatar(path: String, size: CGFloat) -> some View {
    Group {
      if let img = cableLogo(for: path) {
        Image(uiImage: img)
          .resizable()
          .scaledToFill()
          .frame(width: size, height: size)
          .background(Color.white)
          .clipShape(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
          .overlay(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous).stroke(subtleStroke, lineWidth: 1))
      } else {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
          .fill(Color(hexString: "#7C3AED").opacity(0.14))
          .frame(width: size, height: size)
          .overlay(
            Image(systemName: "tv.fill")
              .font(.system(size: size * 0.42, weight: .bold))
              .foregroundColor(Color(hexString: "#7C3AED"))
          )
      }
    }
  }
}


// MARK: - Native SwiftUI Insufficient Balance Sheet

private struct NativeInsufficientFundsSheetView: View {
  let shortfallFormatted: String
  let accent: Color
  let isDark: Bool
  let onFund: () -> Void
  let onCancel: () -> Void

  @State private var animateIcon = false

  var body: some View {
    VStack(spacing: 20) {
      Spacer(minLength: 6)

      ZStack {
        Circle()
          .fill(Color(hexString: "#EF4444").opacity(isDark ? 0.20 : 0.11))
          .frame(width: 82, height: 82)
          .scaleEffect(animateIcon ? 1.0 : 0.78)
        Circle()
          .stroke(Color(hexString: "#EF4444").opacity(0.24), lineWidth: 1.5)
          .frame(width: 82, height: 82)
        Image(systemName: "wallet.pass.fill")
          .font(.system(size: 34, weight: .semibold))
          .foregroundColor(Color(hexString: "#EF4444"))
          .scaleEffect(animateIcon ? 1.0 : 0.72)
      }
      .animation(.spring(response: 0.42, dampingFraction: 0.68), value: animateIcon)

      VStack(spacing: 8) {
        Text("Insufficient Balance")
          .font(.system(size: 22, weight: .bold, design: .rounded))
          .foregroundColor(isDark ? .white : Color(hexString: "#0F172A"))

        Text("You need an extra \(shortfallFormatted) to complete this transaction.")
          .font(.system(size: 14.5, weight: .regular, design: .rounded))
          .foregroundColor(isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B"))
          .multilineTextAlignment(.center)
          .padding(.horizontal, 12)
      }

      Text("Shortfall: \(shortfallFormatted)")
        .font(.system(size: 13, weight: .bold, design: .rounded))
        .monospacedDigit()
        .foregroundColor(Color(hexString: "#EF4444"))
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(Color(hexString: "#EF4444").opacity(isDark ? 0.18 : 0.10))
        .clipShape(Capsule())

      VStack(spacing: 10) {
        Button {
          UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          onFund()
        } label: {
          HStack(spacing: 7) {
            Image(systemName: "plus")
              .font(.system(size: 14, weight: .bold))
            Text("Fund Wallet Now")
              .font(.system(size: 15.5, weight: .bold, design: .rounded))
          }
          .foregroundColor(.white)
          .frame(maxWidth: .infinity)
          .frame(height: 52)
          .background(accent)
          .clipShape(Capsule())
        }
        .buttonStyle(NativeSpringButtonStyle())

        Button {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          onCancel()
        } label: {
          Text("Cancel")
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundColor(isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B"))
            .frame(maxWidth: .infinity)
            .frame(height: 44)
        }
      }
      .padding(.top, 4)

      Spacer(minLength: 4)
    }
    .padding(.horizontal, 24)
    .padding(.vertical, 16)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(isDark ? Color(hexString: "#0B1120") : Color(.systemBackground))
    .preferredColorScheme(isDark ? .dark : .light)
    .onAppear {
      animateIcon = true
      UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
  }
}


// MARK: - Native SwiftUI Wallet Transfer Page (PlatformView)

final class NativeTransferState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var walletBalance: String = "₦0.00"
  @Published var identifier: String = ""
  @Published var amount: String = ""
  @Published var verifying: Bool = false
  @Published var verifiedName: String = ""
  @Published var verifyError: String = ""
  @Published var submitting: Bool = false

  var accent: Color { Color(hexString: primaryHex) }

  var numericAmount: Int {
    Int(amount.filter { $0.isNumber }) ?? 0
  }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["walletBalance"] as? String { walletBalance = v }
    if let v = dict["identifier"] as? String, v != identifier { identifier = v }
    if let v = dict["amount"] as? String, v != amount { amount = v }
    if let v = dict["verifying"] as? Bool { verifying = v }
    if let v = dict["verifiedName"] as? String { verifiedName = v }
    if let v = dict["verifyError"] as? String { verifyError = v }
    if let v = dict["submitting"] as? Bool { submitting = v }
  }
}

final class NativeTransferViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return NativeTransferPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeTransferPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeTransferState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeTransferView>

  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(name: "com.vtu.native_ios/transfer_view_\(viewId)", binaryMessenger: messenger)
    if let dict = args as? [String: Any] { self.state.apply(dict) }
    let captured = self.channel
    self.hostingController = UIHostingController(rootView: NativeTransferView(state: self.state) { action, extra in
      var p = extra
      p["name"] = action
      captured.invokeMethod("action", arguments: p)
    })
    super.init()
    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(dict) }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView { hostingController.view }
}

struct NativeTransferView: View {
  @ObservedObject var state: NativeTransferState
  let onAction: (String, [String: Any]) -> Void

  @FocusState private var activeField: Field?
  private enum Field { case recipient, amount }

  private let quickAmounts: [Int] = [500, 1000, 2000, 5000, 10000, 20000]

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? Color.white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  private func fmt(_ val: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    return f.string(from: NSNumber(value: val)) ?? "\(val)"
  }

  var body: some View {
    ZStack(alignment: .bottom) {
      bgColor.ignoresSafeArea()

      VStack(spacing: 0) {
        HStack {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onAction("back", [:])
          } label: {
            Image(systemName: "chevron.left")
              .font(.system(size: 16, weight: .semibold))
              .foregroundColor(primaryText)
              .frame(width: 38, height: 38)
              .background(cardBg)
              .clipShape(Circle())
          }
          .buttonStyle(NativeSpringButtonStyle())

          Spacer()

          VStack(spacing: 1) {
            Text("Transfer Funds")
              .font(.system(size: 17.5, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
            Text("Balance \(state.walletBalance)")
              .font(.system(size: 11.5, weight: .medium, design: .rounded))
              .monospacedDigit()
              .foregroundColor(secondaryText)
          }

          Spacer()

          Color.clear.frame(width: 38, height: 38)
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 12)

        ScrollView(.vertical, showsIndicators: false) {
          VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 10) {
              Text("Recipient")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(secondaryText)
                .padding(.horizontal, 2)

              HStack(spacing: 10) {
                Image(systemName: "person.circle.fill")
                  .font(.system(size: 24))
                  .foregroundColor(state.verifiedName.isEmpty ? secondaryText.opacity(0.6) : Color(hexString: "#10B981"))

                TextField("Phone, email, or username", text: Binding(
                  get: { state.identifier },
                  set: { v in
                    state.identifier = v
                    onAction("identifierChanged", ["identifier": v])
                  }
                ))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.system(size: 16.5, weight: .semibold, design: .rounded))
                .foregroundColor(primaryText)
                .focused($activeField, equals: .recipient)

                if state.verifying {
                  ProgressView().scaleEffect(0.85)
                } else if !state.identifier.isEmpty {
                  Button {
                    state.identifier = ""
                    onAction("identifierChanged", ["identifier": ""])
                  } label: {
                    Image(systemName: "xmark.circle.fill")
                      .foregroundColor(secondaryText.opacity(0.5))
                  }
                }
              }
              .padding(.horizontal, 14)
              .padding(.vertical, 14)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                  .stroke(
                    !state.verifiedName.isEmpty
                      ? Color(hexString: "#10B981").opacity(0.55)
                      : (activeField == .recipient ? state.accent.opacity(0.8) : subtleStroke),
                    lineWidth: activeField == .recipient ? 1.5 : 1
                  )
              )

              if !state.verifiedName.isEmpty {
                HStack(spacing: 7) {
                  Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 13))
                    .foregroundColor(Color(hexString: "#10B981"))
                  Text(state.verifiedName)
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hexString: "#10B981"))
                }
                .padding(.horizontal, 6)
              } else if !state.verifyError.isEmpty {
                Text(state.verifyError)
                  .font(.system(size: 12, weight: .medium, design: .rounded))
                  .foregroundColor(.red)
                  .padding(.horizontal, 6)
              }
            }

            let columns = [
              GridItem(.flexible(), spacing: 10),
              GridItem(.flexible(), spacing: 10),
              GridItem(.flexible(), spacing: 10),
            ]
            VStack(alignment: .leading, spacing: 10) {
              Text("Select Amount")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(primaryText)
                .padding(.horizontal, 2)

              LazyVGrid(columns: columns, spacing: 10) {
                ForEach(quickAmounts, id: \.self) { val in
                  let isSelected = state.numericAmount == val
                  Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                    let s = "\(val)"
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) { state.amount = s }
                    onAction("amountChanged", ["amount": s])
                  } label: {
                    Text("₦\(fmt(val))")
                      .font(.system(size: 15, weight: .bold, design: .rounded))
                      .monospacedDigit()
                      .foregroundColor(isSelected ? state.accent : primaryText)
                      .frame(maxWidth: .infinity)
                      .frame(height: 50)
                      .background(isSelected ? state.accent.opacity(state.isDark ? 0.16 : 0.08) : cardBg)
                      .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                      .overlay(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                          .stroke(isSelected ? state.accent : subtleStroke, lineWidth: isSelected ? 1.8 : 1)
                      )
                  }
                  .buttonStyle(NativeSpringButtonStyle())
                }
              }
            }

            VStack(alignment: .leading, spacing: 8) {
              Text("Amount")
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(secondaryText)

              HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("₦")
                  .font(.system(size: 26, weight: .bold, design: .rounded))
                  .foregroundColor(secondaryText)
                TextField("0", text: Binding(
                  get: { state.amount },
                  set: { v in
                    let digits = v.filter { $0.isNumber }
                    state.amount = digits
                    onAction("amountChanged", ["amount": digits])
                  }
                ))
                .keyboardType(.numberPad)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundColor(primaryText)
                .focused($activeField, equals: .amount)
              }

              Divider().opacity(0.45)

              Text("Instant wallet-to-wallet transfer • Zero fees")
                .font(.system(size: 11.5))
                .foregroundColor(secondaryText)
            }
            .padding(16)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
              RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(activeField == .amount ? state.accent.opacity(0.8) : subtleStroke, lineWidth: activeField == .amount ? 1.5 : 1)
            )

            Spacer().frame(height: 112)
          }
          .padding(.horizontal, 16)
          .padding(.top, 2)
        }
        .onTapGesture { activeField = nil }
      }

      HStack(spacing: 12) {
        VStack(alignment: .leading, spacing: 1) {
          Text(state.verifiedName.isEmpty ? "Wallet Transfer" : state.verifiedName)
            .font(.system(size: 11.5, weight: .medium, design: .rounded))
            .foregroundColor(secondaryText)
            .lineLimit(1)
          Text("₦\(fmt(state.numericAmount))")
            .font(.system(size: 19, weight: .bold, design: .rounded))
            .monospacedDigit()
            .foregroundColor(primaryText)
        }

        Spacer()

        Button {
          UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          activeField = nil
          onAction("send", [:])
        } label: {
          HStack(spacing: 6) {
            if state.submitting {
              ProgressView().tint(.white)
            } else {
              Text("Send Money")
                .font(.system(size: 14.5, weight: .semibold, design: .rounded))
              Image(systemName: "arrow.right")
                .font(.system(size: 12.5, weight: .bold))
            }
          }
          .foregroundColor(.white)
          .padding(.horizontal, 22)
          .frame(height: 48)
          .background(!state.verifiedName.isEmpty && state.numericAmount > 0 ? state.accent : state.accent.opacity(0.45))
          .clipShape(Capsule())
        }
        .disabled(state.submitting || state.verifiedName.isEmpty || state.numericAmount <= 0)
        .buttonStyle(NativeSpringButtonStyle())
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 13)
      .background(
        Rectangle()
          .fill(.ultraThinMaterial)
          .overlay(Rectangle().fill(state.isDark ? Color(hexString: "#0F172A").opacity(0.75) : Color.white.opacity(0.80)))
          .ignoresSafeArea(edges: .bottom)
      )
      .overlay(Rectangle().fill(subtleStroke).frame(height: 1), alignment: .top)
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }
}

// MARK: - Native SwiftUI Exam PINs Page (PlatformView)

struct NativeExamPackageItem: Identifiable {
  let id: String
  let code: String
  let name: String
  let price: String
}

final class NativeExamState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var walletBalance: String = "₦0.00"
  @Published var examTypes: [String] = ["waec", "neco", "jamb"]
  @Published var selectedExam: String = "waec"
  @Published var loadingPackages: Bool = false
  @Published var packages: [NativeExamPackageItem] = []
  @Published var selectedPackageCode: String = ""
  @Published var quantity: Int = 1
  @Published var phone: String = ""
  @Published var totalFormatted: String = "₦0.00"
  @Published var submitting: Bool = false
  @Published var errorMessage: String = ""

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["walletBalance"] as? String { walletBalance = v }
    if let v = dict["examTypes"] as? [String], !v.isEmpty { examTypes = v }
    if let v = dict["selectedExam"] as? String, !v.isEmpty { selectedExam = v }
    if let v = dict["loadingPackages"] as? Bool { loadingPackages = v }
    if let rawPkgs = dict["packages"] as? [[String: Any]] {
      packages = rawPkgs.compactMap { item in
        let code = (item["code"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !code.isEmpty else { return nil }
        return NativeExamPackageItem(
          id: code,
          code: code,
          name: (item["name"] as? String) ?? code,
          price: (item["price"] as? String) ?? "₦0.00"
        )
      }
    }
    if let v = dict["selectedPackageCode"] as? String { selectedPackageCode = v }
    if let v = dict["quantity"] as? Int { quantity = v }
    if let v = dict["phone"] as? String, v != phone { phone = v }
    if let v = dict["totalFormatted"] as? String { totalFormatted = v }
    if let v = dict["submitting"] as? Bool { submitting = v }
    if let v = dict["errorMessage"] as? String { errorMessage = v }
  }
}

final class NativeExamViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return NativeExamPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeExamPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeExamState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeExamView>

  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(name: "com.vtu.native_ios/exam_view_\(viewId)", binaryMessenger: messenger)
    if let dict = args as? [String: Any] { self.state.apply(dict) }
    let captured = self.channel
    self.hostingController = UIHostingController(rootView: NativeExamView(state: self.state) { action, extra in
      var p = extra
      p["name"] = action
      captured.invokeMethod("action", arguments: p)
    })
    super.init()
    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(dict) }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView { hostingController.view }
}

struct NativeExamView: View {
  @ObservedObject var state: NativeExamState
  let onAction: (String, [String: Any]) -> Void

  @FocusState private var phoneFocused: Bool

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? Color.white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  private func examColor(_ id: String) -> Color {
    switch id.lowercased() {
    case "waec": return Color(hexString: "#1D4ED8")
    case "neco": return Color(hexString: "#15803D")
    case "nabteb": return Color(hexString: "#D97706")
    case "jamb": return Color(hexString: "#7C3AED")
    default: return state.accent
    }
  }

  var body: some View {
    ZStack(alignment: .bottom) {
      bgColor.ignoresSafeArea()

      VStack(spacing: 0) {
        HStack {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onAction("back", [:])
          } label: {
            Image(systemName: "chevron.left")
              .font(.system(size: 16, weight: .semibold))
              .foregroundColor(primaryText)
              .frame(width: 38, height: 38)
              .background(cardBg)
              .clipShape(Circle())
          }
          .buttonStyle(NativeSpringButtonStyle())

          Spacer()

          VStack(spacing: 1) {
            Text("Exam PINs")
              .font(.system(size: 17.5, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
            Text("Balance \(state.walletBalance)")
              .font(.system(size: 11.5, weight: .medium, design: .rounded))
              .monospacedDigit()
              .foregroundColor(secondaryText)
          }

          Spacer()

          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onAction("openHistory", [:])
          } label: {
            Image(systemName: "clock")
              .font(.system(size: 16, weight: .semibold))
              .foregroundColor(primaryText)
              .frame(width: 38, height: 38)
              .background(cardBg)
              .clipShape(Circle())
          }
          .buttonStyle(NativeSpringButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 12)

        ScrollView(.vertical, showsIndicators: false) {
          VStack(alignment: .leading, spacing: 18) {
            // Exam Body Selector
            HStack(spacing: 10) {
              ForEach(state.examTypes, id: \.self) { exam in
                let isSelected = state.selectedExam.lowercased() == exam.lowercased()
                let col = examColor(exam)
                Button {
                  UISelectionFeedbackGenerator().selectionChanged()
                  onAction("selectExam", ["exam": exam])
                } label: {
                  VStack(spacing: 7) {
                    ZStack {
                      RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(col.opacity(state.isDark ? 0.22 : 0.12))
                        .frame(width: 38, height: 38)
                      Image(systemName: "graduationcap.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(col)
                    }
                    Text(exam.uppercased())
                      .font(.system(size: 11.5, weight: isSelected ? .bold : .semibold, design: .rounded))
                      .foregroundColor(isSelected ? primaryText : secondaryText)
                      .lineLimit(1)
                  }
                  .frame(maxWidth: .infinity)
                  .padding(.vertical, 12)
                  .background(cardBg)
                  .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                  .overlay(
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                      .stroke(isSelected ? col : subtleStroke, lineWidth: isSelected ? 1.8 : 1)
                  )
                }
                .buttonStyle(NativeSpringButtonStyle())
              }
            }

            // Package Selector
            if state.loadingPackages {
              VStack(spacing: 10) {
                ProgressView()
                Text("Loading \(state.selectedExam.uppercased()) PINs...")
                  .font(.system(size: 13, design: .rounded))
                  .foregroundColor(secondaryText)
              }
              .frame(maxWidth: .infinity)
              .padding(.vertical, 32)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            } else if !state.packages.isEmpty {
              VStack(spacing: 0) {
                ForEach(Array(state.packages.enumerated()), id: \.element.id) { idx, pkg in
                  let isSelected = state.selectedPackageCode == pkg.code
                  Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                    onAction("selectPackage", ["code": pkg.code])
                  } label: {
                    HStack(spacing: 12) {
                      Text(pkg.name)
                        .font(.system(size: 14.5, weight: isSelected ? .bold : .medium, design: .rounded))
                        .foregroundColor(primaryText)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                      Spacer(minLength: 8)

                      Text(pkg.price)
                        .font(.system(size: 14.5, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(isSelected ? state.accent : primaryText)

                      if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                          .font(.system(size: 18))
                          .foregroundColor(state.accent)
                      }
                    }
                    .padding(.horizontal, 15)
                    .padding(.vertical, 14)
                    .background(isSelected ? state.accent.opacity(state.isDark ? 0.14 : 0.06) : Color.clear)
                    .contentShape(Rectangle())
                  }
                  .buttonStyle(.plain)

                  if idx < state.packages.count - 1 {
                    Divider()
                      .padding(.horizontal, 15)
                      .opacity(state.isDark ? 0.25 : 0.55)
                  }
                }
              }
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
            }

            // Quantity Stepper
            HStack {
              VStack(alignment: .leading, spacing: 2) {
                Text("Quantity")
                  .font(.system(size: 15, weight: .bold, design: .rounded))
                  .foregroundColor(primaryText)
                Text("1 to 10 PINs per order")
                  .font(.system(size: 11.5))
                  .foregroundColor(secondaryText)
              }

              Spacer()

              HStack(spacing: 14) {
                Button {
                  if state.quantity > 1 {
                    UISelectionFeedbackGenerator().selectionChanged()
                    onAction("quantityChanged", ["quantity": state.quantity - 1])
                  }
                } label: {
                  Image(systemName: "minus")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(state.quantity > 1 ? primaryText : secondaryText.opacity(0.4))
                    .frame(width: 34, height: 34)
                    .background(state.isDark ? Color.white.opacity(0.08) : Color(hexString: "#F1F5F9"))
                    .clipShape(Circle())
                }

                Text("\(state.quantity)")
                  .font(.system(size: 18, weight: .bold, design: .rounded))
                  .monospacedDigit()
                  .foregroundColor(primaryText)
                  .frame(minWidth: 22)

                Button {
                  if state.quantity < 10 {
                    UISelectionFeedbackGenerator().selectionChanged()
                    onAction("quantityChanged", ["quantity": state.quantity + 1])
                  }
                } label: {
                  Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(state.quantity < 10 ? .white : secondaryText.opacity(0.4))
                    .frame(width: 34, height: 34)
                    .background(state.quantity < 10 ? state.accent : Color.gray.opacity(0.2))
                    .clipShape(Circle())
                }
              }
            }
            .padding(16)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            // Optional Phone Number
            VStack(alignment: .leading, spacing: 7) {
              Text("Phone Number (optional)")
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(secondaryText)

              HStack(spacing: 10) {
                TextField("0803 123 4567", text: Binding(
                  get: { state.phone },
                  set: { v in
                    state.phone = v
                    onAction("phoneChanged", ["phone": v])
                  }
                ))
                .keyboardType(.phonePad)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundColor(primaryText)
                .focused($phoneFocused)

                Button {
                  UIImpactFeedbackGenerator(style: .light).impactOccurred()
                  onAction("pickContact", [:])
                } label: {
                  Image(systemName: "person.crop.circle.badge.plus")
                    .font(.system(size: 20))
                    .foregroundColor(state.accent)
                }
              }
              .padding(.horizontal, 14)
              .padding(.vertical, 13)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
              .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                  .stroke(phoneFocused ? state.accent.opacity(0.8) : subtleStroke, lineWidth: phoneFocused ? 1.5 : 1)
              )
            }

            if !state.errorMessage.isEmpty {
              Text(state.errorMessage)
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(.red)
                .padding(.horizontal, 4)
            }

            Spacer().frame(height: 112)
          }
          .padding(.horizontal, 16)
          .padding(.top, 2)
        }
        .onTapGesture { phoneFocused = false }
      }

      HStack(spacing: 12) {
        VStack(alignment: .leading, spacing: 1) {
          Text("\(state.selectedExam.uppercased()) • \(state.quantity) PIN\(state.quantity > 1 ? "s" : "")")
            .font(.system(size: 11.5, weight: .medium, design: .rounded))
            .foregroundColor(secondaryText)
          Text(state.totalFormatted)
            .font(.system(size: 19, weight: .bold, design: .rounded))
            .monospacedDigit()
            .foregroundColor(primaryText)
        }

        Spacer()

        Button {
          UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          phoneFocused = false
          onAction("buy", [:])
        } label: {
          HStack(spacing: 6) {
            if state.submitting {
              ProgressView().tint(.white)
            } else {
              Text("Pay Now")
                .font(.system(size: 14.5, weight: .semibold, design: .rounded))
              Image(systemName: "arrow.right")
                .font(.system(size: 12.5, weight: .bold))
            }
          }
          .foregroundColor(.white)
          .padding(.horizontal, 24)
          .frame(height: 48)
          .background(state.accent)
          .clipShape(Capsule())
        }
        .disabled(state.submitting)
        .buttonStyle(NativeSpringButtonStyle())
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 13)
      .background(
        Rectangle()
          .fill(.ultraThinMaterial)
          .overlay(Rectangle().fill(state.isDark ? Color(hexString: "#0F172A").opacity(0.75) : Color.white.opacity(0.80)))
          .ignoresSafeArea(edges: .bottom)
      )
      .overlay(Rectangle().fill(subtleStroke).frame(height: 1), alignment: .top)
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }
}


// MARK: - Native SwiftUI Senior Men Board (PlatformView)

struct NativeLeaderboardUser: Identifiable {
  let id: Int
  let username: String
  let avatarUrl: String
  let rank: Int
  let scoreFormatted: String
  let isCurrentUser: Bool
}

final class NativeLeaderboardState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var monthLabel: String = "This Month"
  @Published var isLoading: Bool = true
  @Published var errorMessage: String = ""
  @Published var topUsers: [NativeLeaderboardUser] = []
  @Published var currentUser: NativeLeaderboardUser?

  var accent: Color { Color(hexString: primaryHex) }

  private static func parseUser(_ dict: [String: Any], currentId: Int) -> NativeLeaderboardUser? {
    let id = (dict["id"] as? Int) ?? 0
    let rank = (dict["rank"] as? Int) ?? 0
    let name = (dict["username"] as? String ?? "User").trimmingCharacters(in: .whitespacesAndNewlines)
    let avatar = (dict["avatarUrl"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    let score = (dict["scoreFormatted"] as? String ?? "₦0").trimmingCharacters(in: .whitespacesAndNewlines)
    return NativeLeaderboardUser(
      id: id,
      username: name.isEmpty ? "User" : name,
      avatarUrl: avatar,
      rank: rank,
      scoreFormatted: score,
      isCurrentUser: id == currentId && currentId != 0
    )
  }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["monthLabel"] as? String, !v.isEmpty { monthLabel = v }
    if let v = dict["isLoading"] as? Bool { isLoading = v }
    if let v = dict["errorMessage"] as? String { errorMessage = v }

    let currentId = (dict["currentUserId"] as? Int) ?? 0
    if let raw = dict["topUsers"] as? [[String: Any]] {
      topUsers = raw.compactMap { Self.parseUser($0, currentId: currentId) }
    }
    if let cur = dict["currentUser"] as? [String: Any] {
      currentUser = Self.parseUser(cur, currentId: currentId)
    } else {
      currentUser = nil
    }
  }
}

final class NativeLeaderboardViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return NativeLeaderboardPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeLeaderboardPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeLeaderboardState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeLeaderboardView>

  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(name: "com.vtu.native_ios/leaderboard_view_\(viewId)", binaryMessenger: messenger)
    if let dict = args as? [String: Any] { self.state.apply(dict) }
    let captured = self.channel
    self.hostingController = UIHostingController(rootView: NativeLeaderboardView(
      state: self.state,
      onAction: { action, extra in
        var p = extra
        p["name"] = action
        captured.invokeMethod("action", arguments: p)
      },
      onRefresh: {
        await withCheckedContinuation { cont in
          captured.invokeMethod("refresh", arguments: nil) { _ in cont.resume() }
        }
      }
    ))
    super.init()
    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.24)) { self?.state.apply(dict) }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView { hostingController.view }
}

struct NativeLeaderboardView: View {
  @ObservedObject var state: NativeLeaderboardState
  let onAction: (String, [String: Any]) -> Void
  let onRefresh: () async -> Void

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? Color.white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  private var first: NativeLeaderboardUser? { state.topUsers.first(where: { $0.rank == 1 }) }
  private var second: NativeLeaderboardUser? { state.topUsers.first(where: { $0.rank == 2 }) }
  private var third: NativeLeaderboardUser? { state.topUsers.first(where: { $0.rank == 3 }) }
  private var others: [NativeLeaderboardUser] { state.topUsers.filter { $0.rank > 3 } }

  private func ordinal(_ r: Int) -> String {
    switch r {
    case 1: return "1st"
    case 2: return "2nd"
    case 3: return "3rd"
    default: return "\(r)th"
    }
  }

  var body: some View {
    ZStack(alignment: .bottom) {
      bgColor.ignoresSafeArea()

      VStack(spacing: 0) {
        HStack {
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onAction("back", [:])
          } label: {
            Image(systemName: "chevron.left")
              .font(.system(size: 16, weight: .semibold))
              .foregroundColor(primaryText)
              .frame(width: 38, height: 38)
              .background(cardBg)
              .clipShape(Circle())
          }
          .buttonStyle(NativeSpringButtonStyle())

          Spacer()

          VStack(spacing: 1) {
            Text("Senior Men Board")
              .font(.system(size: 17.5, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
            Text(state.monthLabel)
              .font(.system(size: 11.5, weight: .medium, design: .rounded))
              .foregroundColor(secondaryText)
          }

          Spacer()

          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            Task { await onRefresh() }
          } label: {
            Image(systemName: "arrow.clockwise")
              .font(.system(size: 15, weight: .semibold))
              .foregroundColor(primaryText)
              .frame(width: 38, height: 38)
              .background(cardBg)
              .clipShape(Circle())
          }
          .buttonStyle(NativeSpringButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 12)

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 18) {
            if state.isLoading && state.topUsers.isEmpty {
              VStack(spacing: 12) {
                ProgressView()
                Text("Loading rankings...")
                  .font(.system(size: 13.5, design: .rounded))
                  .foregroundColor(secondaryText)
              }
              .frame(maxWidth: .infinity)
              .padding(.vertical, 64)
            } else if !state.errorMessage.isEmpty && state.topUsers.isEmpty {
              VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle")
                  .font(.system(size: 32))
                  .foregroundColor(secondaryText.opacity(0.6))
                Text("Couldn't load leaderboard")
                  .font(.system(size: 15, weight: .bold, design: .rounded))
                  .foregroundColor(primaryText)
                Text(state.errorMessage)
                  .font(.system(size: 12.5))
                  .foregroundColor(secondaryText)
                  .multilineTextAlignment(.center)
                Button("Try Again") {
                  Task { await onRefresh() }
                }
                .font(.system(size: 13.5, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(state.accent)
                .clipShape(Capsule())
              }
              .padding(28)
              .frame(maxWidth: .infinity)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            } else if state.topUsers.isEmpty {
              VStack(spacing: 10) {
                Image(systemName: "trophy")
                  .font(.system(size: 36))
                  .foregroundColor(Color(hexString: "#F59E0B"))
                Text("No rankings yet this month")
                  .font(.system(size: 15, weight: .bold, design: .rounded))
                  .foregroundColor(primaryText)
                Text("Make a purchase to claim the #1 spot!")
                  .font(.system(size: 12.5))
                  .foregroundColor(secondaryText)
              }
              .padding(.vertical, 52)
              .frame(maxWidth: .infinity)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            } else {
              // Top 3 Podium
              HStack(alignment: .bottom, spacing: 10) {
                podiumSlot(user: second, rank: 2, medalColor: Color(hexString: "#94A3B8"), barHeight: 74)
                podiumSlot(user: first, rank: 1, medalColor: Color(hexString: "#F59E0B"), barHeight: 102)
                podiumSlot(user: third, rank: 3, medalColor: Color(hexString: "#D97706"), barHeight: 58)
              }
              .padding(.horizontal, 8)
              .padding(.top, 12)
              .padding(.bottom, 4)

              // Ranks 4-10
              if !others.isEmpty {
                VStack(spacing: 0) {
                  ForEach(Array(others.enumerated()), id: \.element.id) { idx, user in
                    HStack(spacing: 12) {
                      Text("#\(user.rank)")
                        .font(.system(size: 13.5, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(secondaryText)
                        .frame(width: 28, alignment: .leading)

                      avatarCircle(url: user.avatarUrl, name: user.username, size: 38, ringColor: user.isCurrentUser ? state.accent : subtleStroke)

                      HStack(spacing: 6) {
                        Text(user.username)
                          .font(.system(size: 14.5, weight: user.isCurrentUser ? .bold : .semibold, design: .rounded))
                          .foregroundColor(primaryText)
                          .lineLimit(1)
                        if user.isCurrentUser {
                          Text("YOU")
                            .font(.system(size: 9, weight: .black, design: .rounded))
                            .foregroundColor(state.accent)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(state.accent.opacity(0.12))
                            .clipShape(Capsule())
                        }
                      }

                      Spacer()

                      Text(user.scoreFormatted)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(user.isCurrentUser ? state.accent : primaryText)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(user.isCurrentUser ? state.accent.opacity(state.isDark ? 0.14 : 0.06) : Color.clear)

                    if idx < others.count - 1 {
                      Divider()
                        .padding(.leading, 66)
                        .padding(.trailing, 14)
                        .opacity(state.isDark ? 0.25 : 0.55)
                    }
                  }
                }
                .background(cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
              }
            }

            Spacer().frame(height: state.currentUser != nil ? 96 : 30)
          }
          .padding(.horizontal, 16)
        }
        .refreshable {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          await onRefresh()
        }
      }

      if let me = state.currentUser {
        HStack(spacing: 12) {
          Text(ordinal(me.rank))
            .font(.system(size: 14, weight: .black, design: .rounded))
            .foregroundColor(state.accent)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(state.accent.opacity(0.12))
            .clipShape(Capsule())

          avatarCircle(url: me.avatarUrl, name: me.username, size: 38, ringColor: state.accent)

          VStack(alignment: .leading, spacing: 1) {
            Text("Your Standing")
              .font(.system(size: 11, weight: .medium, design: .rounded))
              .foregroundColor(secondaryText)
            Text(me.username)
              .font(.system(size: 14.5, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
              .lineLimit(1)
          }

          Spacer()

          Text(me.scoreFormatted)
            .font(.system(size: 15.5, weight: .heavy, design: .rounded))
            .monospacedDigit()
            .foregroundColor(primaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
          Rectangle()
            .fill(.ultraThinMaterial)
            .overlay(Rectangle().fill(state.isDark ? Color(hexString: "#0F172A").opacity(0.75) : Color.white.opacity(0.84)))
            .ignoresSafeArea(edges: .bottom)
        )
        .overlay(Rectangle().fill(subtleStroke).frame(height: 1), alignment: .top)
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func podiumSlot(user: NativeLeaderboardUser?, rank: Int, medalColor: Color, barHeight: CGFloat) -> some View {
    VStack(spacing: 8) {
      if let u = user {
        ZStack(alignment: .top) {
          if rank == 1 {
            Image(systemName: "crown.fill")
              .font(.system(size: 20, weight: .bold))
              .foregroundColor(Color(hexString: "#F59E0B"))
              .offset(y: -18)
          }
          avatarCircle(url: u.avatarUrl, name: u.username, size: rank == 1 ? 66 : 54, ringColor: medalColor)
        }
        Text(u.username)
          .font(.system(size: rank == 1 ? 14 : 12.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
          .lineLimit(1)
        Text(u.scoreFormatted)
          .font(.system(size: 11.5, weight: .semibold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(secondaryText)
          .lineLimit(1)
      } else {
        Spacer().frame(height: rank == 1 ? 94 : 82)
      }

      RoundedRectangle(cornerRadius: 16, style: .continuous)
        .fill(
          LinearGradient(
            colors: [medalColor.opacity(rank == 1 ? 0.30 : 0.20), medalColor.opacity(0.08)],
            startPoint: .top,
            endPoint: .bottom
          )
        )
        .frame(height: barHeight)
        .overlay(
          Text(ordinal(rank))
            .font(.system(size: rank == 1 ? 20 : 16, weight: .black, design: .rounded))
            .foregroundColor(medalColor)
        )
        .overlay(
          RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(medalColor.opacity(0.32), lineWidth: 1)
        )
    }
    .frame(maxWidth: .infinity)
  }

  private func avatarCircle(url: String, name: String, size: CGFloat, ringColor: Color) -> some View {
    let initials = String(name.prefix(1)).uppercased()
    return ZStack {
      Circle()
        .fill(state.accent.opacity(state.isDark ? 0.24 : 0.14))
        .frame(width: size, height: size)
      if let imgUrl = URL(string: url), !url.isEmpty {
        AsyncImage(url: imgUrl) { image in
          image.resizable().scaledToFill()
        } placeholder: {
          Text(initials)
            .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
            .foregroundColor(state.accent)
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
      } else {
        Text(initials)
          .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
          .foregroundColor(state.accent)
      }
    }
    .overlay(Circle().stroke(ringColor, lineWidth: size >= 50 ? 2.5 : 1.2))
  }
}


// MARK: - Native SwiftUI Services Hub (PlatformView)

struct NativeServiceTileItem: Identifiable {
  let id: String
  let label: String
  let icon: String
  let colorHex: String
  let action: String
}

final class NativeServicesState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var enableData: Bool = true
  @Published var enableAirtime: Bool = true
  @Published var enableElectricity: Bool = true
  @Published var enableWalletTransfer: Bool = true
  @Published var enableCableTv: Bool = true
  @Published var enableExamPins: Bool = true
  @Published var enableLeaderboard: Bool = true
  @Published var enableReferrals: Bool = true

  var accent: Color { Color(hexString: primaryHex) }

  var items: [NativeServiceTileItem] {
    var list: [NativeServiceTileItem] = []
    if enableData {
      list.append(NativeServiceTileItem(id: "data", label: "Buy Data", icon: "wifi", colorHex: "#2457F5", action: "openData"))
    }
    if enableAirtime {
      list.append(NativeServiceTileItem(id: "airtime", label: "Airtime", icon: "iphone", colorHex: "#10B981", action: "openAirtime"))
    }
    if enableElectricity {
      list.append(NativeServiceTileItem(id: "electricity", label: "Electricity", icon: "bolt.fill", colorHex: "#F59E0B", action: "openElectricity"))
    }
    if enableWalletTransfer {
      list.append(NativeServiceTileItem(id: "transfer", label: "Transfer", icon: "paperplane.fill", colorHex: "#14B8A6", action: "openTransfer"))
    }
    if enableCableTv {
      list.append(NativeServiceTileItem(id: "cable", label: "Cable TV", icon: "tv.fill", colorHex: "#8B5CF6", action: "openCable"))
    }
    if enableExamPins {
      list.append(NativeServiceTileItem(id: "exam", label: "Exam PINs", icon: "graduationcap.fill", colorHex: "#EF4444", action: "openExam"))
    }
    if enableLeaderboard {
      list.append(NativeServiceTileItem(id: "leaderboard", label: "Senior Men", icon: "trophy.fill", colorHex: "#EA580C", action: "openLeaderboard"))
    }
    return list
  }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["enableData"] as? Bool { enableData = v }
    if let v = dict["enableAirtime"] as? Bool { enableAirtime = v }
    if let v = dict["enableElectricity"] as? Bool { enableElectricity = v }
    if let v = dict["enableWalletTransfer"] as? Bool { enableWalletTransfer = v }
    if let v = dict["enableCableTv"] as? Bool { enableCableTv = v }
    if let v = dict["enableExamPins"] as? Bool { enableExamPins = v }
    if let v = dict["enableLeaderboard"] as? Bool { enableLeaderboard = v }
    if let v = dict["enableReferrals"] as? Bool { enableReferrals = v }
  }
}

final class NativeServicesViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return NativeServicesPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeServicesPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeServicesState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeServicesView>

  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(name: "com.vtu.native_ios/services_view_\(viewId)", binaryMessenger: messenger)
    if let dict = args as? [String: Any] { self.state.apply(dict) }
    let captured = self.channel
    self.hostingController = UIHostingController(rootView: NativeServicesView(state: self.state) { action in
      captured.invokeMethod("action", arguments: ["name": action])
    })
    super.init()
    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(dict) }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView { hostingController.view }
}

struct NativeServicesView: View {
  @ObservedObject var state: NativeServicesState
  let onAction: (String) -> Void

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? Color.white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()

      ScrollView(.vertical, showsIndicators: false) {
        VStack(alignment: .leading, spacing: 20) {
          VStack(alignment: .leading, spacing: 3) {
            Text("Services")
              .font(.system(size: 30, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
            Text("Everything you need, all in one place")
              .font(.system(size: 13.5, weight: .medium, design: .rounded))
              .foregroundColor(secondaryText)
          }
          .padding(.top, 10)
          .padding(.horizontal, 4)

          let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12),
          ]
          LazyVGrid(columns: columns, spacing: 12) {
            ForEach(state.items) { item in
              let tint = Color(hexString: item.colorHex)
              Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                onAction(item.action)
              } label: {
                VStack(spacing: 11) {
                  ZStack {
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                      .fill(tint.opacity(state.isDark ? 0.20 : 0.11))
                      .frame(width: 50, height: 50)
                    Image(systemName: item.icon)
                      .font(.system(size: 21, weight: .semibold))
                      .foregroundColor(tint)
                  }

                  Text(item.label)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(primaryText)
                    .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
              }
              .buttonStyle(NativeSpringButtonStyle())
            }
          }

          if state.enableReferrals {
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("openReferrals")
            } label: {
              HStack(spacing: 14) {
                ZStack {
                  Circle()
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 46, height: 46)
                  Image(systemName: "gift.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                  Text("Invite & Earn")
                    .font(.system(size: 16.5, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                  Text("Get rewarded for every friend you invite.")
                    .font(.system(size: 12.5))
                    .foregroundColor(.white.opacity(0.9))
                }

                Spacer()

                Image(systemName: "chevron.right")
                  .font(.system(size: 13.5, weight: .bold))
                  .foregroundColor(.white.opacity(0.9))
              }
              .padding(18)
              .background(
                LinearGradient(
                  colors: [Color(hexString: "#EC4899"), Color(hexString: "#BE185D")],
                  startPoint: .topLeading,
                  endPoint: .bottomTrailing
                )
              )
              .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
              .shadow(color: Color(hexString: "#EC4899").opacity(0.24), radius: 14, y: 6)
            }
            .buttonStyle(NativeSpringButtonStyle())
          }

          // 24/7 Support Card
          VStack(spacing: 12) {
            ZStack {
              Circle()
                .fill(state.accent.opacity(state.isDark ? 0.22 : 0.11))
                .frame(width: 52, height: 52)
              Image(systemName: "headphones")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(state.accent)
            }

            VStack(spacing: 4) {
              Text("Need assistance?")
                .font(.system(size: 16.5, weight: .bold, design: .rounded))
                .foregroundColor(primaryText)
              Text("Our support team is available 24/7 to help with any issue.")
                .font(.system(size: 13))
                .foregroundColor(secondaryText)
                .multilineTextAlignment(.center)
            }

            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("openSupport")
            } label: {
              HStack(spacing: 7) {
                Image(systemName: "message.fill")
                  .font(.system(size: 13.5, weight: .semibold))
                Text("Chat on WhatsApp")
                  .font(.system(size: 14.5, weight: .semibold, design: .rounded))
              }
              .foregroundColor(.white)
              .frame(maxWidth: .infinity)
              .frame(height: 46)
              .background(state.accent)
              .clipShape(Capsule())
            }
            .buttonStyle(NativeSpringButtonStyle())
          }
          .padding(20)
          .background(cardBg)
          .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
          .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(subtleStroke, lineWidth: 1))

          Spacer().frame(height: 100)
        }
        .padding(.horizontal, 16)
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }
}


// MARK: - Native SwiftUI Transaction History Page (PlatformView)

struct NativeHistoryItem: Identifiable {
  let id: String
  let index: Int
  let title: String
  let subtitle: String
  let amount: String
  let date: String
  let reference: String
  let status: String
  let isCredit: Bool
  let category: String
}

final class NativeHistoryState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var isTab: Bool = true
  @Published var isLoading: Bool = false
  @Published var errorMessage: String = ""
  @Published var items: [NativeHistoryItem] = []

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["isTab"] as? Bool { isTab = v }
    if let v = dict["isLoading"] as? Bool { isLoading = v }
    if let v = dict["errorMessage"] as? String { errorMessage = v }

    if let raw = dict["items"] as? [[String: Any]] {
      items = raw.enumerated().map { idx, item in
        NativeHistoryItem(
          id: (item["id"] as? String) ?? "\(idx)",
          index: idx,
          title: (item["title"] as? String) ?? "Transaction",
          subtitle: (item["subtitle"] as? String) ?? "",
          amount: (item["amount"] as? String) ?? "₦0.00",
          date: (item["date"] as? String) ?? "",
          reference: (item["reference"] as? String) ?? "",
          status: (item["status"] as? String) ?? "success",
          isCredit: (item["isCredit"] as? Bool) ?? false,
          category: (item["category"] as? String) ?? "general"
        )
      }
    }
  }
}

final class NativeHistoryViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return NativeHistoryPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeHistoryPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeHistoryState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeHistoryView>

  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(name: "com.vtu.native_ios/history_view_\(viewId)", binaryMessenger: messenger)
    if let dict = args as? [String: Any] { self.state.apply(dict) }
    let captured = self.channel
    self.hostingController = UIHostingController(rootView: NativeHistoryView(
      state: self.state,
      onAction: { action, extra in
        var p = extra
        p["name"] = action
        captured.invokeMethod("action", arguments: p)
      },
      onRefresh: {
        await withCheckedContinuation { cont in
          captured.invokeMethod("refresh", arguments: nil) { _ in cont.resume() }
        }
      }
    ))
    super.init()
    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(dict) }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView { hostingController.view }
}

struct NativeHistoryView: View {
  @ObservedObject var state: NativeHistoryState
  let onAction: (String, [String: Any]) -> Void
  let onRefresh: () async -> Void

  @State private var searchQuery: String = ""
  @State private var selectedFilter: String = "all"

  private let filters: [(id: String, label: String)] = [
    ("all", "All"),
    ("data", "Data"),
    ("airtime", "Airtime"),
    ("electricity", "Electricity"),
    ("cable", "Cable"),
    ("credit", "Credits"),
  ]

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? Color.white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  private var filteredItems: [NativeHistoryItem] {
    let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    return state.items.filter { item in
      let matchesFilter: Bool
      switch selectedFilter {
      case "all": matchesFilter = true
      case "credit": matchesFilter = item.isCredit
      default: matchesFilter = item.category == selectedFilter
      }
      if !matchesFilter { return false }
      if q.isEmpty { return true }
      return item.title.lowercased().contains(q)
        || item.subtitle.lowercased().contains(q)
        || item.reference.lowercased().contains(q)
    }
  }

  private func statusColor(_ status: String) -> Color {
    switch status.lowercased() {
    case "success", "completed", "delivered": return Color(hexString: "#10B981")
    case "pending", "processing", "queued": return Color(hexString: "#F59E0B")
    case "refunded": return Color(hexString: "#0EA5E9")
    default: return Color(hexString: "#EF4444")
    }
  }

  private func iconFor(_ item: NativeHistoryItem) -> (String, Color) {
    if item.isCredit { return ("arrow.down.left", Color(hexString: "#16A34A")) }
    switch item.category {
    case "data": return ("wifi", Color(hexString: "#2563EB"))
    case "airtime": return ("iphone", Color(hexString: "#059669"))
    case "electricity": return ("bolt.fill", Color(hexString: "#EA580C"))
    case "cable": return ("tv.fill", Color(hexString: "#7C3AED"))
    case "exam": return ("graduationcap.fill", Color(hexString: "#DC2626"))
    default: return ("arrow.up.right", Color(hexString: "#64748B"))
    }
  }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()

      VStack(spacing: 0) {
        HStack {
          if !state.isTab {
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("back", [:])
            } label: {
              Image(systemName: "chevron.left")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(primaryText)
                .frame(width: 38, height: 38)
                .background(cardBg)
                .clipShape(Circle())
            }
            .buttonStyle(NativeSpringButtonStyle())
            Spacer()
          }

          VStack(alignment: state.isTab ? .leading : .center, spacing: 2) {
            Text("History")
              .font(.system(size: state.isTab ? 30 : 18, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
            if state.isTab {
              Text("\(filteredItems.count) transaction\(filteredItems.count == 1 ? "" : "s")")
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(secondaryText)
            }
          }

          Spacer()

          if !state.isTab {
            Color.clear.frame(width: 38, height: 38)
          }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 10)

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 14) {
            // Search Bar
            HStack(spacing: 9) {
              Image(systemName: "magnifyingglass")
                .foregroundColor(secondaryText)
              TextField("Search phone, plan, or ref", text: $searchQuery)
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(primaryText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
              if !searchQuery.isEmpty {
                Button { searchQuery = "" } label: {
                  Image(systemName: "xmark.circle.fill")
                    .foregroundColor(secondaryText.opacity(0.6))
                }
              }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            // Filter Pills
            ScrollView(.horizontal, showsIndicators: false) {
              HStack(spacing: 8) {
                ForEach(filters, id: \.id) { f in
                  let active = selectedFilter == f.id
                  Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                      selectedFilter = f.id
                    }
                  } label: {
                    Text(f.label)
                      .font(.system(size: 12.5, weight: active ? .semibold : .medium, design: .rounded))
                      .foregroundColor(active ? .white : secondaryText)
                      .padding(.horizontal, 14)
                      .padding(.vertical, 7.5)
                      .background(active ? state.accent : cardBg)
                      .clipShape(Capsule())
                  }
                  .buttonStyle(NativeSpringButtonStyle())
                }
              }
            }

            if state.isLoading && state.items.isEmpty {
              VStack(spacing: 10) {
                ProgressView()
                Text("Loading transactions...")
                  .font(.system(size: 13.5, design: .rounded))
                  .foregroundColor(secondaryText)
              }
              .frame(maxWidth: .infinity)
              .padding(.vertical, 54)
            } else if filteredItems.isEmpty {
              VStack(spacing: 10) {
                Image(systemName: "clock.arrow.circlepath")
                  .font(.system(size: 30))
                  .foregroundColor(secondaryText.opacity(0.55))
                Text("No transactions found")
                  .font(.system(size: 14.5, weight: .semibold, design: .rounded))
                  .foregroundColor(secondaryText)
              }
              .frame(maxWidth: .infinity)
              .padding(.vertical, 48)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
            } else {
              VStack(spacing: 0) {
                ForEach(Array(filteredItems.enumerated()), id: \.element.id) { idx, item in
                  let (icon, tint) = iconFor(item)
                  let dotColor = statusColor(item.status)
                  Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onAction("openReceipt", ["index": item.index])
                  } label: {
                    HStack(spacing: 12) {
                      ZStack {
                        Circle()
                          .fill(tint.opacity(state.isDark ? 0.20 : 0.12))
                          .frame(width: 40, height: 40)
                        Image(systemName: icon)
                          .font(.system(size: 15, weight: .bold))
                          .foregroundColor(tint)
                      }

                      VStack(alignment: .leading, spacing: 3) {
                        Text(item.title)
                          .font(.system(size: 14.5, weight: .semibold, design: .rounded))
                          .foregroundColor(primaryText)
                          .lineLimit(1)
                        Text(item.subtitle.isEmpty ? item.reference : item.subtitle)
                          .font(.system(size: 11.5))
                          .foregroundColor(secondaryText)
                          .lineLimit(1)
                          .truncationMode(.middle)
                      }

                      Spacer(minLength: 8)

                      VStack(alignment: .trailing, spacing: 3) {
                        Text(item.amount)
                          .font(.system(size: 14, weight: .bold, design: .rounded))
                          .monospacedDigit()
                          .foregroundColor(item.isCredit ? Color(hexString: "#16A34A") : primaryText)
                          .lineLimit(1)

                        HStack(spacing: 4) {
                          Circle()
                            .fill(dotColor)
                            .frame(width: 5.5, height: 5.5)
                          Text(item.date)
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(secondaryText.opacity(0.88))
                            .lineLimit(1)
                        }
                      }
                      .layoutPriority(1)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                  }
                  .buttonStyle(.plain)

                  if idx < filteredItems.count - 1 {
                    Divider()
                      .padding(.leading, 66)
                      .padding(.trailing, 14)
                      .opacity(state.isDark ? 0.25 : 0.55)
                  }
                }
              }
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
            }

            Spacer().frame(height: state.isTab ? 104 : 36)
          }
          .padding(.horizontal, 16)
        }
        .refreshable {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          await onRefresh()
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }
}


// MARK: - Native SwiftUI Profile Page (PlatformView)

final class NativeProfileState: ObservableObject {
  @Published var appName: String = "VTU"
  @Published var appVersion: String = "1.3.0"
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false

  @Published var fullName: String = "User"
  @Published var email: String = ""
  @Published var avatarUrl: String = ""
  @Published var initials: String = "U"
  @Published var userState: String = ""
  @Published var roleBadge: String = "" // ADMIN, AGENT, DEV, or ""
  @Published var themeModeTitle: String = "System"
  @Published var pushNotifications: Bool = true

  @Published var isAdmin: Bool = false
  @Published var isAgent: Bool = false
  @Published var enablePromos: Bool = false
  @Published var enableAgentDashboard: Bool = false
  @Published var enableLeaderboard: Bool = true
  @Published var enableAppLock: Bool = true

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ dict: [String: Any]) {
    if let v = dict["appName"] as? String { appName = v }
    if let v = dict["appVersion"] as? String { appVersion = v }
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }

    if let v = dict["fullName"] as? String, !v.isEmpty { fullName = v }
    if let v = dict["email"] as? String { email = v }
    if let v = dict["avatarUrl"] as? String { avatarUrl = v }
    if let v = dict["initials"] as? String, !v.isEmpty { initials = v }
    if let v = dict["userState"] as? String { userState = v }
    if let v = dict["roleBadge"] as? String { roleBadge = v }
    if let v = dict["themeModeTitle"] as? String { themeModeTitle = v }
    if let v = dict["pushNotifications"] as? Bool { pushNotifications = v }

    if let v = dict["isAdmin"] as? Bool { isAdmin = v }
    if let v = dict["isAgent"] as? Bool { isAgent = v }
    if let v = dict["enablePromos"] as? Bool { enablePromos = v }
    if let v = dict["enableAgentDashboard"] as? Bool { enableAgentDashboard = v }
    if let v = dict["enableLeaderboard"] as? Bool { enableLeaderboard = v }
    if let v = dict["enableAppLock"] as? Bool { enableAppLock = v }
  }
}

final class NativeProfileViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return NativeProfilePlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeProfilePlatformView: NSObject, FlutterPlatformView {
  private let state = NativeProfileState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeProfileView>

  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(name: "com.vtu.native_ios/profile_view_\(viewId)", binaryMessenger: messenger)
    if let dict = args as? [String: Any] { self.state.apply(dict) }
    let captured = self.channel
    self.hostingController = UIHostingController(rootView: NativeProfileView(state: self.state) { action, extra in
      var p = extra
      p["name"] = action
      captured.invokeMethod("action", arguments: p)
    })
    super.init()
    self.hostingController.view.frame = frame
    self.hostingController.view.backgroundColor = .clear
    self.hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    self.channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(dict) }
          result(true)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView { hostingController.view }
}

struct NativeProfileView: View {
  @ObservedObject var state: NativeProfileState
  let onAction: (String, [String: Any]) -> Void

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? Color.white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  private var roleColor: Color {
    switch state.roleBadge {
    case "ADMIN": return Color(hexString: "#8B5CF6")
    case "AGENT": return Color(hexString: "#F59E0B")
    default: return state.accent
    }
  }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()

      ScrollView(.vertical, showsIndicators: false) {
        VStack(alignment: .leading, spacing: 20) {
          Text("Profile")
            .font(.system(size: 30, weight: .bold, design: .rounded))
            .foregroundColor(primaryText)
            .padding(.top, 10)
            .padding(.horizontal, 4)

          // Hero Account Card
          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onAction("personalInfo", [:])
          } label: {
            HStack(spacing: 14) {
              ZStack {
                Circle()
                  .fill(
                    LinearGradient(
                      colors: [state.accent, state.accent.opacity(0.76)],
                      startPoint: .topLeading,
                      endPoint: .bottomTrailing
                    )
                  )
                  .frame(width: 62, height: 62)

                if let url = URL(string: state.avatarUrl), !state.avatarUrl.isEmpty {
                  AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                  } placeholder: {
                    Text(state.initials)
                      .font(.system(size: 22, weight: .bold, design: .rounded))
                      .foregroundColor(.white)
                  }
                  .frame(width: 62, height: 62)
                  .clipShape(Circle())
                } else {
                  Text(state.initials)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                }
              }

              VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                  Text(state.fullName)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(primaryText)
                    .lineLimit(1)
                  Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 14))
                    .foregroundColor(roleColor)
                }

                if !state.email.isEmpty {
                  Text(state.email)
                    .font(.system(size: 12.5))
                    .foregroundColor(secondaryText)
                    .lineLimit(1)
                }

                if !state.roleBadge.isEmpty {
                  Text(state.roleBadge)
                    .font(.system(size: 9.5, weight: .black, design: .rounded))
                    .foregroundColor(roleColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2.5)
                    .background(roleColor.opacity(0.13))
                    .clipShape(Capsule())
                }
              }

              Spacer()

              Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(secondaryText.opacity(0.55))
            }
            .padding(16)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(subtleStroke, lineWidth: 1))
          }
          .buttonStyle(NativeSpringButtonStyle())

          // Admin / Agent Tools
          if state.isAdmin || (state.isAgent && state.enableAgentDashboard) {
            sectionGroup(title: "MANAGEMENT") {
              if state.isAdmin {
                profileRow(icon: "megaphone.fill", tint: "#3B82F6", title: "Manage Announcements", action: "adminAnnouncements")
                rowDivider
                profileRow(icon: "person.2.fill", tint: "#0EA5E9", title: "Manage Agents", action: "adminAgents")
                if state.enablePromos {
                  rowDivider
                  profileRow(icon: "tag.fill", tint: "#EC4899", title: "Manage Promos", action: "adminPromos")
                }
              }
              if state.isAgent && state.enableAgentDashboard {
                if state.isAdmin { rowDivider }
                profileRow(icon: "chart.bar.fill", tint: "#F59E0B", title: "Agent Dashboard", action: "agentDashboard")
              }
            }
          }

          // Account & Preferences
          sectionGroup(title: "ACCOUNT & PREFERENCES") {
            profileRow(icon: "circle.lefthalf.filled", tint: "#6366F1", title: "Appearance", value: state.themeModeTitle, action: "appearance")
            rowDivider
            profileRow(icon: "person.text.rectangle.fill", tint: "#2563EB", title: "Personal Info", value: state.userState, action: "personalInfo")
            if state.enableLeaderboard {
              rowDivider
              profileRow(icon: "trophy.fill", tint: "#EA580C", title: "Senior Men Board", action: "leaderboard")
            }
            rowDivider
            // Native SwiftUI Notifications Toggle Row
            HStack(spacing: 13) {
              iconBox("bell.badge.fill", tint: "#EF4444")
              Text("Notifications")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(primaryText)
              Spacer()
              Toggle("", isOn: Binding(
                get: { state.pushNotifications },
                set: { newVal in
                  UISelectionFeedbackGenerator().selectionChanged()
                  state.pushNotifications = newVal
                  onAction("togglePush", ["enabled": newVal])
                }
              ))
              .labelsHidden()
              .tint(state.accent)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            if state.enableAppLock {
              rowDivider
              profileRow(icon: "faceid", tint: "#10B981", title: "Lockscreen", action: "lockscreen")
            }
            rowDivider
            profileRow(icon: "lock.shield.fill", tint: "#059669", title: "Security", action: "security")
          }

          // Support & Legal
          sectionGroup(title: "SUPPORT & LEGAL") {
            profileRow(icon: "info.circle.fill", tint: "#64748B", title: "About", action: "about")
            rowDivider
            profileRow(icon: "hand.raised.fill", tint: "#0284C7", title: "Privacy Policy", external: true, action: "privacy")
            rowDivider
            profileRow(icon: "doc.text.fill", tint: "#475569", title: "Terms of Service", external: true, action: "terms")
            rowDivider
            profileRow(icon: "questionmark.circle.fill", tint: "#0EA5E9", title: "Help & Support", action: "help")
          }

          // Social Media
          sectionGroup(title: "COMMUNITY") {
            profileRow(icon: "message.fill", tint: "#22C55E", title: "WhatsApp Channel", external: true, action: "whatsappChannel")
            rowDivider
            profileRow(icon: "camera.fill", tint: "#EC4899", title: "Instagram", external: true, action: "instagram")
            rowDivider
            profileRow(icon: "play.rectangle.fill", tint: "#111827", title: "TikTok", external: true, action: "tiktok")
          }

          // Danger Zone
          sectionGroup(title: nil) {
            profileRow(icon: "trash.fill", tint: "#EF4444", title: "Delete Account", destructive: true, action: "deleteAccount")
            rowDivider
            profileRow(icon: "rectangle.portrait.and.arrow.right", tint: "#EF4444", title: "Sign Out", destructive: true, action: "signOut")
          }

          HStack {
            Spacer()
            Text("\(state.appName) v\(state.appVersion)")
              .font(.system(size: 11.5, weight: .semibold, design: .rounded))
              .foregroundColor(secondaryText.opacity(0.65))
            Spacer()
          }
          .padding(.top, 2)

          Spacer().frame(height: 104)
        }
        .padding(.horizontal, 16)
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func sectionGroup<Content: View>(title: String?, @ViewBuilder content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: 7) {
      if let title = title {
        Text(title)
          .font(.system(size: 11, weight: .bold, design: .rounded))
          .tracking(0.8)
          .foregroundColor(secondaryText)
          .padding(.horizontal, 8)
      }
      VStack(spacing: 0) {
        content()
      }
      .background(cardBg)
      .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
      .overlay(RoundedRectangle(cornerRadius: 19, style: .continuous).stroke(subtleStroke, lineWidth: 1))
    }
  }

  private func iconBox(_ icon: String, tint: String) -> some View {
    ZStack {
      RoundedRectangle(cornerRadius: 8.5, style: .continuous)
        .fill(Color(hexString: tint).opacity(state.isDark ? 0.24 : 0.14))
        .frame(width: 30, height: 30)
      Image(systemName: icon)
        .font(.system(size: 14, weight: .semibold))
        .foregroundColor(Color(hexString: tint))
    }
  }

  private var rowDivider: some View {
    Divider()
      .padding(.leading, 57)
      .padding(.trailing, 14)
      .opacity(state.isDark ? 0.25 : 0.55)
  }

  private func profileRow(
    icon: String,
    tint: String,
    title: String,
    value: String = "",
    external: Bool = false,
    destructive: Bool = false,
    action: String
  ) -> some View {
    Button {
      UIImpactFeedbackGenerator(style: .light).impactOccurred()
      onAction(action, [:])
    } label: {
      HStack(spacing: 13) {
        iconBox(icon, tint: tint)

        Text(title)
          .font(.system(size: 15, weight: destructive ? .semibold : .medium, design: .rounded))
          .foregroundColor(destructive ? Color(hexString: "#EF4444") : primaryText)

        Spacer(minLength: 8)

        if !value.isEmpty {
          Text(value)
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundColor(secondaryText)
            .lineLimit(1)
        }

        if !destructive {
          Image(systemName: external ? "arrow.up.right" : "chevron.right")
            .font(.system(size: external ? 11.5 : 12.5, weight: .semibold))
            .foregroundColor(secondaryText.opacity(0.5))
        }
      }
      .padding(.horizontal, 14)
      .padding(.vertical, 11.5)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}


// MARK: - Shared Native Subpage Header

private struct NativeSubpageHeader: View {
  let title: String
  var subtitle: String = ""
  let isDark: Bool
  let onBack: () -> Void

  private var cardBg: Color { isDark ? Color(hexString: "#172033") : Color.white }
  private var primaryText: Color { isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    HStack {
      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onBack()
      } label: {
        Image(systemName: "chevron.left")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(primaryText)
          .frame(width: 38, height: 38)
          .background(cardBg)
          .clipShape(Circle())
      }
      .buttonStyle(NativeSpringButtonStyle())

      Spacer()

      VStack(spacing: 1) {
        Text(title)
          .font(.system(size: 17.5, weight: .bold, design: .rounded))
          .foregroundColor(primaryText)
          .lineLimit(1)
        if !subtitle.isEmpty {
          Text(subtitle)
            .font(.system(size: 11.5, weight: .medium, design: .rounded))
            .foregroundColor(secondaryText)
            .lineLimit(1)
        }
      }

      Spacer()

      Color.clear.frame(width: 38, height: 38)
    }
    .padding(.horizontal, 16)
    .padding(.top, 6)
    .padding(.bottom, 12)
  }
}

// MARK: - 1. Native SwiftUI Agent Dashboard

struct NativeCampaignItem: Identifiable {
  let id: Int
  let title: String
  let rewardFormatted: String
  let progress: Double
  let progressLabel: String
  let isQualified: Bool
  let isClaimed: Bool
}

final class NativeAgentDashboardState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var isLoading: Bool = true
  @Published var errorMessage: String = ""
  @Published var walletBalance: String = "₦0.00"
  @Published var todayDataGb: String = "0.0 GB"
  @Published var todayAirtime: String = "₦0"
  @Published var monthDataGb: String = "0.0 GB"
  @Published var monthAirtime: String = "₦0"
  @Published var totalTransactions: Int = 0
  @Published var agentStatus: String = "ACTIVE"
  @Published var performanceSummary: String = ""
  @Published var campaigns: [NativeCampaignItem] = []

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ d: [String: Any]) {
    if let v = d["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = d["isDark"] as? Bool { isDark = v }
    if let v = d["isLoading"] as? Bool { isLoading = v }
    if let v = d["errorMessage"] as? String { errorMessage = v }
    if let v = d["walletBalance"] as? String { walletBalance = v }
    if let v = d["todayDataGb"] as? String { todayDataGb = v }
    if let v = d["todayAirtime"] as? String { todayAirtime = v }
    if let v = d["monthDataGb"] as? String { monthDataGb = v }
    if let v = d["monthAirtime"] as? String { monthAirtime = v }
    if let v = d["totalTransactions"] as? Int { totalTransactions = v }
    if let v = d["agentStatus"] as? String { agentStatus = v }
    if let v = d["performanceSummary"] as? String { performanceSummary = v }
    if let raw = d["campaigns"] as? [[String: Any]] {
      campaigns = raw.compactMap { c in
        let id = (c["id"] as? Int) ?? 0
        return NativeCampaignItem(
          id: id,
          title: (c["title"] as? String) ?? "Campaign",
          rewardFormatted: (c["rewardFormatted"] as? String) ?? "₦0",
          progress: (c["progress"] as? Double) ?? 0,
          progressLabel: (c["progressLabel"] as? String) ?? "",
          isQualified: (c["isQualified"] as? Bool) ?? false,
          isClaimed: (c["isClaimed"] as? Bool) ?? false
        )
      }
    }
  }
}

final class NativeAgentDashboardFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeAgentDashboardPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeAgentDashboardPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeAgentDashboardState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeAgentDashboardView>
  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "com.vtu.native_ios/agent_dashboard_view_\(viewId)", binaryMessenger: messenger)
    if let d = args as? [String: Any] { state.apply(d) }
    let ch = channel
    host = UIHostingController(rootView: NativeAgentDashboardView(
      state: state,
      onAction: { name, extra in var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p) },
      onRefresh: { await withCheckedContinuation { c in ch.invokeMethod("refresh", arguments: nil) { _ in c.resume() } } }
    ))
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeAgentDashboardView: View {
  @ObservedObject var state: NativeAgentDashboardState
  let onAction: (String, [String: Any]) -> Void
  let onRefresh: () async -> Void

  @State private var tab = 0
  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Agent Dashboard", isDark: state.isDark) { onAction("back", [:]) }

        Picker("Section", selection: $tab) {
          Text("Overview").tag(0)
          Text("Campaigns (\(state.campaigns.count))").tag(1)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 16) {
            if state.isLoading {
              ProgressView().padding(.vertical, 60)
            } else if tab == 0 {
              overviewContent
            } else {
              campaignsContent
            }
          }
          .padding(.horizontal, 16)
          .padding(.bottom, 36)
        }
        .refreshable {
          UIImpactFeedbackGenerator(style: .light).impactOccurred()
          await onRefresh()
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private var overviewContent: some View {
    VStack(spacing: 16) {
      VStack(alignment: .leading, spacing: 10) {
        HStack {
          Text("AGENT WALLET")
            .font(.system(size: 10.5, weight: .bold, design: .rounded))
            .tracking(0.9)
            .foregroundColor(.white.opacity(0.82))
          Spacer()
          Text(state.agentStatus.isEmpty ? "ACTIVE" : state.agentStatus.uppercased())
            .font(.system(size: 9.5, weight: .black, design: .rounded))
            .foregroundColor(.white)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Color.white.opacity(0.20))
            .clipShape(Capsule())
        }
        Text(state.walletBalance)
          .font(.system(size: 32, weight: .heavy, design: .rounded))
          .monospacedDigit()
          .foregroundColor(.white)
        if !state.performanceSummary.isEmpty {
          Text(state.performanceSummary)
            .font(.system(size: 12.5))
            .foregroundColor(.white.opacity(0.88))
        }
      }
      .padding(20)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(
        LinearGradient(
          colors: [state.accent, state.accent.opacity(0.76), Color(hexString: "#0F172A")],
          startPoint: .topLeading, endPoint: .bottomTrailing
        )
      )
      .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

      let cols = [GridItem(.flexible(), spacing: 11), GridItem(.flexible(), spacing: 11)]
      LazyVGrid(columns: cols, spacing: 11) {
        statCard(icon: "wifi", tint: "#2563EB", label: "Today Data", value: state.todayDataGb)
        statCard(icon: "iphone", tint: "#10B981", label: "Today Airtime", value: state.todayAirtime)
        statCard(icon: "calendar", tint: "#7C3AED", label: "Month Data", value: state.monthDataGb)
        statCard(icon: "banknote.fill", tint: "#F59E0B", label: "Month Airtime", value: state.monthAirtime)
      }

      HStack(spacing: 12) {
        Image(systemName: "arrow.left.arrow.right.circle.fill")
          .font(.system(size: 24))
          .foregroundColor(state.accent)
        Text("Total Transactions")
          .font(.system(size: 14.5, weight: .semibold, design: .rounded))
          .foregroundColor(primaryText)
        Spacer()
        Text("\(state.totalTransactions)")
          .font(.system(size: 20, weight: .heavy, design: .rounded))
          .monospacedDigit()
          .foregroundColor(state.accent)
      }
      .padding(16)
      .background(cardBg)
      .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
      .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(subtleStroke, lineWidth: 1))

      Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onAction("openReferrals", [:])
      } label: {
        HStack {
          Image(systemName: "gift.fill")
          Text("View Referrals")
            .font(.system(size: 15, weight: .bold, design: .rounded))
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(state.accent)
        .clipShape(Capsule())
      }
      .buttonStyle(NativeSpringButtonStyle())
    }
  }

  private var campaignsContent: some View {
    Group {
      if state.campaigns.isEmpty {
        VStack(spacing: 10) {
          Image(systemName: "sparkles")
            .font(.system(size: 32))
            .foregroundColor(secondaryText.opacity(0.6))
          Text("No active reward campaigns")
            .font(.system(size: 14.5, weight: .semibold, design: .rounded))
            .foregroundColor(secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 52)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
      } else {
        VStack(spacing: 12) {
          ForEach(state.campaigns) { c in
            VStack(alignment: .leading, spacing: 10) {
              HStack {
                Text(c.title)
                  .font(.system(size: 15, weight: .bold, design: .rounded))
                  .foregroundColor(primaryText)
                Spacer()
                Text(c.rewardFormatted)
                  .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                  .foregroundColor(Color(hexString: "#10B981"))
              }

              ProgressView(value: min(max(c.progress, 0), 1))
                .tint(c.isQualified ? Color(hexString: "#10B981") : state.accent)

              HStack {
                Text(c.progressLabel)
                  .font(.system(size: 11.5))
                  .foregroundColor(secondaryText)
                Spacer()
                if c.isClaimed {
                  Text("CLAIMED")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundColor(Color(hexString: "#10B981"))
                } else if c.isQualified {
                  Button("Claim Reward") {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    onAction("claimReward", ["campaignId": c.id])
                  }
                  .font(.system(size: 12, weight: .bold, design: .rounded))
                  .foregroundColor(.white)
                  .padding(.horizontal, 14)
                  .padding(.vertical, 7)
                  .background(Color(hexString: "#10B981"))
                  .clipShape(Capsule())
                }
              }
            }
            .padding(16)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 19, style: .continuous).stroke(subtleStroke, lineWidth: 1))
          }
        }
      }
    }
  }

  private func statCard(icon: String, tint: String, label: String, value: String) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      Image(systemName: icon)
        .font(.system(size: 15, weight: .semibold))
        .foregroundColor(Color(hexString: tint))
        .frame(width: 34, height: 34)
        .background(Color(hexString: tint).opacity(0.14))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
      Text(value)
        .font(.system(size: 19, weight: .heavy, design: .rounded))
        .monospacedDigit()
        .foregroundColor(primaryText)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
      Text(label)
        .font(.system(size: 11.5, weight: .medium, design: .rounded))
        .foregroundColor(secondaryText)
    }
    .padding(14)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(cardBg)
    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(subtleStroke, lineWidth: 1))
  }
}

// MARK: - 2. Native SwiftUI Personal Info

final class NativePersonalInfoState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var fullName: String = ""
  @Published var email: String = ""
  @Published var phone: String = ""
  @Published var stateName: String = ""
  @Published var avatarUrl: String = ""
  @Published var saving: Bool = false
  @Published var uploadingImage: Bool = false

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ d: [String: Any]) {
    if let v = d["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = d["isDark"] as? Bool { isDark = v }
    if let v = d["fullName"] as? String, v != fullName { fullName = v }
    if let v = d["email"] as? String { email = v }
    if let v = d["phone"] as? String { phone = v }
    if let v = d["stateName"] as? String { stateName = v }
    if let v = d["avatarUrl"] as? String { avatarUrl = v }
    if let v = d["saving"] as? Bool { saving = v }
    if let v = d["uploadingImage"] as? Bool { uploadingImage = v }
  }
}

final class NativePersonalInfoFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativePersonalInfoPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativePersonalInfoPlatformView: NSObject, FlutterPlatformView {
  private let state = NativePersonalInfoState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativePersonalInfoView>
  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "com.vtu.native_ios/personal_info_view_\(viewId)", binaryMessenger: messenger)
    if let d = args as? [String: Any] { state.apply(d) }
    let ch = channel
    host = UIHostingController(rootView: NativePersonalInfoView(state: state) { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    })
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativePersonalInfoView: View {
  @ObservedObject var state: NativePersonalInfoState
  let onAction: (String, [String: Any]) -> Void
  @FocusState private var nameFocused: Bool

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Personal Info", isDark: state.isDark) { onAction("back", [:]) }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 20) {
            // Avatar Picker
            VStack(spacing: 10) {
              Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                onAction("pickImage", [:])
              } label: {
                ZStack(alignment: .bottomTrailing) {
                  ZStack {
                    Circle()
                      .fill(state.accent.opacity(0.16))
                      .frame(width: 92, height: 92)
                    if let url = URL(string: state.avatarUrl), !state.avatarUrl.isEmpty {
                      AsyncImage(url: url) { img in img.resizable().scaledToFill() } placeholder: {
                        Text(String(state.fullName.prefix(1)).uppercased())
                          .font(.system(size: 32, weight: .bold, design: .rounded))
                          .foregroundColor(state.accent)
                      }
                      .frame(width: 92, height: 92)
                      .clipShape(Circle())
                    } else {
                      Text(String(state.fullName.prefix(1)).uppercased())
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(state.accent)
                    }
                    if state.uploadingImage {
                      Circle().fill(Color.black.opacity(0.35)).frame(width: 92, height: 92)
                      ProgressView().tint(.white)
                    }
                  }
                  Image(systemName: "camera.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(state.accent)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(bgColor, lineWidth: 2))
                }
              }
              .buttonStyle(NativeSpringButtonStyle())

              Text("Tap to change photo")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(secondaryText)
            }
            .padding(.top, 8)

            VStack(spacing: 0) {
              VStack(alignment: .leading, spacing: 5) {
                Text("FULL NAME")
                  .font(.system(size: 10.5, weight: .bold, design: .rounded))
                  .tracking(0.8)
                  .foregroundColor(secondaryText)
                TextField("Your full name", text: Binding(
                  get: { state.fullName },
                  set: { v in state.fullName = v; onAction("nameChanged", ["fullName": v]) }
                ))
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(primaryText)
                .focused($nameFocused)
              }
              .padding(15)

              Divider().padding(.leading, 15).opacity(state.isDark ? 0.25 : 0.6)

              Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                nameFocused = false
                onAction("selectState", [:])
              } label: {
                HStack {
                  VStack(alignment: .leading, spacing: 4) {
                    Text("STATE")
                      .font(.system(size: 10.5, weight: .bold, design: .rounded))
                      .tracking(0.8)
                      .foregroundColor(secondaryText)
                    Text(state.stateName.isEmpty ? "Select your state" : state.stateName)
                      .font(.system(size: 16, weight: .semibold, design: .rounded))
                      .foregroundColor(state.stateName.isEmpty ? secondaryText : primaryText)
                  }
                  Spacer()
                  Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(secondaryText.opacity(0.6))
                }
                .padding(15)
                .contentShape(Rectangle())
              }
              .buttonStyle(.plain)

              Divider().padding(.leading, 15).opacity(state.isDark ? 0.25 : 0.6)

              readOnlyRow(label: "EMAIL ADDRESS", value: state.email)
              Divider().padding(.leading, 15).opacity(state.isDark ? 0.25 : 0.6)
              readOnlyRow(label: "PHONE NUMBER", value: state.phone)
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            Button {
              UIImpactFeedbackGenerator(style: .medium).impactOccurred()
              nameFocused = false
              onAction("save", [:])
            } label: {
              HStack(spacing: 8) {
                if state.saving { ProgressView().tint(.white) }
                Text(state.saving ? "Saving..." : "Save Changes")
                  .font(.system(size: 16, weight: .bold, design: .rounded))
              }
              .foregroundColor(.white)
              .frame(maxWidth: .infinity)
              .frame(height: 52)
              .background(state.accent)
              .clipShape(Capsule())
            }
            .disabled(state.saving)
            .buttonStyle(NativeSpringButtonStyle())
          }
          .padding(.horizontal, 16)
          .padding(.bottom, 36)
        }
        .onTapGesture { nameFocused = false }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func readOnlyRow(label: String, value: String) -> some View {
    HStack {
      VStack(alignment: .leading, spacing: 4) {
        Text(label)
          .font(.system(size: 10.5, weight: .bold, design: .rounded))
          .tracking(0.8)
          .foregroundColor(secondaryText)
        Text(value.isEmpty ? "—" : value)
          .font(.system(size: 15.5, weight: .medium, design: .rounded))
          .foregroundColor(secondaryText)
      }
      Spacer()
      Image(systemName: "lock.fill")
        .font(.system(size: 12))
        .foregroundColor(secondaryText.opacity(0.45))
    }
    .padding(15)
  }
}

// MARK: - 3. Native SwiftUI Lockscreen Settings

final class NativeLockscreenState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var appLockEnabled: Bool = false
  @Published var txAuthEnabled: Bool = false
  @Published var biometricLabel: String = "Face ID"
  @Published var busy: Bool = false

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ d: [String: Any]) {
    if let v = d["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = d["isDark"] as? Bool { isDark = v }
    if let v = d["appLockEnabled"] as? Bool { appLockEnabled = v }
    if let v = d["txAuthEnabled"] as? Bool { txAuthEnabled = v }
    if let v = d["biometricLabel"] as? String, !v.isEmpty { biometricLabel = v }
    if let v = d["busy"] as? Bool { busy = v }
  }
}

final class NativeLockscreenFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeLockscreenPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeLockscreenPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeLockscreenState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeLockscreenSettingsView>
  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "com.vtu.native_ios/lockscreen_view_\(viewId)", binaryMessenger: messenger)
    if let d = args as? [String: Any] { state.apply(d) }
    let ch = channel
    host = UIHostingController(rootView: NativeLockscreenSettingsView(state: state) { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    })
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeLockscreenSettingsView: View {
  @ObservedObject var state: NativeLockscreenState
  let onAction: (String, [String: Any]) -> Void

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Lockscreen", isDark: state.isDark) { onAction("back", [:]) }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 18) {
            VStack(spacing: 0) {
              HStack(spacing: 13) {
                Image(systemName: "faceid")
                  .font(.system(size: 18, weight: .semibold))
                  .foregroundColor(Color(hexString: "#10B981"))
                  .frame(width: 34, height: 34)
                  .background(Color(hexString: "#10B981").opacity(0.14))
                  .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                  Text("Unlock with \(state.biometricLabel)")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(primaryText)
                  Text("Require verification when opening the app")
                    .font(.system(size: 11.5))
                    .foregroundColor(secondaryText)
                }
                Spacer()
                Toggle("", isOn: Binding(
                  get: { state.appLockEnabled },
                  set: { v in UISelectionFeedbackGenerator().selectionChanged(); onAction("toggleAppLock", ["enabled": v]) }
                ))
                .labelsHidden()
                .tint(state.accent)
                .disabled(state.busy)
              }
              .padding(14)

              Divider().padding(.leading, 61).opacity(state.isDark ? 0.25 : 0.6)

              HStack(spacing: 13) {
                Image(systemName: "touchid")
                  .font(.system(size: 18, weight: .semibold))
                  .foregroundColor(state.accent)
                  .frame(width: 34, height: 34)
                  .background(state.accent.opacity(0.14))
                  .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                  Text("Pay with \(state.biometricLabel)")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(primaryText)
                  Text("Skip entering PIN during purchases")
                    .font(.system(size: 11.5))
                    .foregroundColor(secondaryText)
                }
                Spacer()
                Toggle("", isOn: Binding(
                  get: { state.txAuthEnabled },
                  set: { v in UISelectionFeedbackGenerator().selectionChanged(); onAction("toggleTxAuth", ["enabled": v]) }
                ))
                .labelsHidden()
                .tint(state.accent)
              }
              .padding(14)
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("managePin", [:])
            } label: {
              HStack(spacing: 13) {
                Image(systemName: "number.square.fill")
                  .font(.system(size: 18))
                  .foregroundColor(Color(hexString: "#6366F1"))
                  .frame(width: 34, height: 34)
                  .background(Color(hexString: "#6366F1").opacity(0.14))
                  .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                Text("Change 4-Digit PIN")
                  .font(.system(size: 15, weight: .semibold, design: .rounded))
                  .foregroundColor(primaryText)
                Spacer()
                Image(systemName: "chevron.right")
                  .font(.system(size: 13, weight: .semibold))
                  .foregroundColor(secondaryText.opacity(0.55))
              }
              .padding(14)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
            }
            .buttonStyle(NativeSpringButtonStyle())
          }
          .padding(.horizontal, 16)
          .padding(.bottom, 36)
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }
}

// MARK: - 4. Native SwiftUI Security Center

final class NativeSecurityCenterState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var isPinSet: Bool = true
  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ d: [String: Any]) {
    if let v = d["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = d["isDark"] as? Bool { isDark = v }
    if let v = d["isPinSet"] as? Bool { isPinSet = v }
  }
}

final class NativeSecurityCenterFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeSecurityCenterPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeSecurityCenterPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeSecurityCenterState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeSecurityCenterView>
  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "com.vtu.native_ios/security_view_\(viewId)", binaryMessenger: messenger)
    if let d = args as? [String: Any] { state.apply(d) }
    let ch = channel
    host = UIHostingController(rootView: NativeSecurityCenterView(state: state) { name in
      ch.invokeMethod("action", arguments: ["name": name])
    })
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeSecurityCenterView: View {
  @ObservedObject var state: NativeSecurityCenterState
  let onAction: (String) -> Void

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Security Center", isDark: state.isDark) { onAction("back") }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 18) {
            VStack(spacing: 10) {
              Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 40))
                .foregroundColor(Color(hexString: "#10B981"))
              Text("Account Protected")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(primaryText)
              Text("Manage your password and 4-digit transaction PIN.")
                .font(.system(size: 13))
                .foregroundColor(secondaryText)
                .multilineTextAlignment(.center)
            }
            .padding(22)
            .frame(maxWidth: .infinity)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            VStack(spacing: 0) {
              secRow(icon: "key.fill", tint: "#2563EB", title: "Change Password", subtitle: "Update your login password", action: "changePassword")
              Divider().padding(.leading, 61).opacity(state.isDark ? 0.25 : 0.6)
              secRow(
                icon: "lock.fill",
                tint: "#7C3AED",
                title: state.isPinSet ? "Change Transaction PIN" : "Set Transaction PIN",
                subtitle: state.isPinSet ? "Update your 4-digit purchase PIN" : "Create a PIN to secure purchases",
                action: "managePin"
              )
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
          }
          .padding(.horizontal, 16)
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func secRow(icon: String, tint: String, title: String, subtitle: String, action: String) -> some View {
    Button {
      UIImpactFeedbackGenerator(style: .light).impactOccurred()
      onAction(action)
    } label: {
      HStack(spacing: 13) {
        Image(systemName: icon)
          .font(.system(size: 15, weight: .semibold))
          .foregroundColor(Color(hexString: tint))
          .frame(width: 34, height: 34)
          .background(Color(hexString: tint).opacity(0.14))
          .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        VStack(alignment: .leading, spacing: 2) {
          Text(title)
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundColor(primaryText)
          Text(subtitle)
            .font(.system(size: 11.5))
            .foregroundColor(secondaryText)
        }
        Spacer()
        Image(systemName: "chevron.right")
          .font(.system(size: 13, weight: .semibold))
          .foregroundColor(secondaryText.opacity(0.55))
      }
      .padding(14)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}

// MARK: - 5. Native SwiftUI About Page

final class NativeAboutState: ObservableObject {
  @Published var appName: String = "VTU"
  @Published var version: String = "1.3.0"
  @Published var buildNumber: String = "46"
  @Published var logoAsset: String = ""
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ d: [String: Any]) {
    if let v = d["appName"] as? String { appName = v }
    if let v = d["version"] as? String { version = v }
    if let v = d["buildNumber"] as? String { buildNumber = v }
    if let v = d["logoAsset"] as? String { logoAsset = v }
    if let v = d["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = d["isDark"] as? Bool { isDark = v }
  }
}

final class NativeAboutFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeAboutPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeAboutPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeAboutState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeAboutView>
  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "com.vtu.native_ios/about_view_\(viewId)", binaryMessenger: messenger)
    if let d = args as? [String: Any] { state.apply(d) }
    let ch = channel
    host = UIHostingController(rootView: NativeAboutView(state: state) { name in
      ch.invokeMethod("action", arguments: ["name": name])
    })
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { self?.state.apply(d); result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeAboutView: View {
  @ObservedObject var state: NativeAboutState
  let onAction: (String) -> Void

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  private func logoImage() -> UIImage? {
    guard !state.logoAsset.isEmpty else { return nil }
    let key = FlutterDartProject.lookupKey(forAsset: state.logoAsset)
    if let path = Bundle.main.path(forResource: key, ofType: nil) { return UIImage(contentsOfFile: path) }
    return nil
  }

  private func cacLogoImage() -> UIImage? {
    let key = FlutterDartProject.lookupKey(forAsset: "assets/brand/cac_logo.jpg")
    if let path = Bundle.main.path(forResource: key, ofType: nil) { return UIImage(contentsOfFile: path) }
    return nil
  }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "About", isDark: state.isDark) { onAction("back") }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 18) {
            VStack(spacing: 12) {
              if let img = logoImage() {
                Image(uiImage: img)
                  .resizable()
                  .scaledToFit()
                  .frame(width: 72, height: 72)
                  .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                  .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
              }
              Text(state.appName)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(primaryText)
              Text("v\(state.version) (Build \(state.buildNumber))")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(state.accent)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(state.accent.opacity(0.11))
                .clipShape(Capsule())
            }
            .padding(.vertical, 16)

            VStack(spacing: 0) {
              infoRow(label: "Status", value: "Up to date", valueColor: Color(hexString: "#10B981"))
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              linkRow(label: "Privacy Policy", action: "privacy")
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              linkRow(label: "Terms of Service", action: "terms")
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              linkRow(label: "Contact Support", action: "support")
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            if let cac = cacLogoImage() {
              VStack(spacing: 10) {
                Text("Certified by")
                  .font(.system(size: 13, weight: .semibold, design: .rounded))
                  .foregroundColor(secondaryText)
                Image(uiImage: cac)
                  .resizable()
                  .scaledToFit()
                  .frame(height: 58)
                  .padding(.horizontal, 18)
                  .padding(.vertical, 12)
                  .background(Color.white)
                  .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                  .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(subtleStroke, lineWidth: 1))
              }
              .padding(.top, 10)
            }

            Text("© 2026 \(state.appName). All rights reserved.")
              .font(.system(size: 11.5))
              .foregroundColor(secondaryText.opacity(0.7))
              .padding(.top, 4)
          }
          .padding(.horizontal, 16)
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func infoRow(label: String, value: String, valueColor: Color) -> some View {
    HStack {
      Text(label)
        .font(.system(size: 15, weight: .medium, design: .rounded))
        .foregroundColor(primaryText)
      Spacer()
      Text(value)
        .font(.system(size: 14, weight: .semibold, design: .rounded))
        .foregroundColor(valueColor)
    }
    .padding(16)
  }

  private func linkRow(label: String, action: String) -> some View {
    Button {
      UIImpactFeedbackGenerator(style: .light).impactOccurred()
      onAction(action)
    } label: {
      HStack {
        Text(label)
          .font(.system(size: 15, weight: .medium, design: .rounded))
          .foregroundColor(primaryText)
        Spacer()
        Image(systemName: "arrow.up.right")
          .font(.system(size: 12, weight: .semibold))
          .foregroundColor(secondaryText.opacity(0.55))
      }
      .padding(16)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}


// MARK: - Native SwiftUI Theme & Appearance Picker Sheet

private struct NativeThemePickerSheetView: View {
  let currentMode: String
  let appName: String
  let accent: Color
  let isDark: Bool
  let onSelect: (String) -> Void
  let onDismiss: () -> Void

  private let options: [(id: String, title: String, subtitle: String, icon: String, tint: String)] = [
    ("system", "System Default", "Follows your iPhone appearance automatically", "circle.lefthalf.filled", "#10B981"),
    ("light", "Light Mode", "Bright, crisp interface for daytime use", "sun.max.fill", "#F59E0B"),
    ("dark", "Dark Mode", "Easy on the eyes in low light", "moon.stars.fill", "#6366F1"),
  ]

  var body: some View {
    VStack(spacing: 18) {
      HStack {
        VStack(alignment: .leading, spacing: 3) {
          Text("Appearance")
            .font(.system(size: 22, weight: .bold, design: .rounded))
            .foregroundColor(isDark ? .white : Color(hexString: "#0F172A"))
          Text("Choose how \(appName) looks on your iPhone")
            .font(.system(size: 13))
            .foregroundColor(isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B"))
        }
        Spacer()
        Button(action: onDismiss) {
          Image(systemName: "xmark.circle.fill")
            .font(.system(size: 24))
            .foregroundColor(Color.gray.opacity(0.45))
        }
      }
      .padding(.top, 8)

      VStack(spacing: 10) {
        ForEach(options, id: \.id) { opt in
          let selected = currentMode.lowercased() == opt.id
          let tint = Color(hexString: opt.tint)
          Button {
            UISelectionFeedbackGenerator().selectionChanged()
            onSelect(opt.id)
          } label: {
            HStack(spacing: 14) {
              Image(systemName: opt.icon)
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 42, height: 42)
                .background(tint.opacity(isDark ? 0.22 : 0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

              VStack(alignment: .leading, spacing: 2) {
                Text(opt.title)
                  .font(.system(size: 15.5, weight: .bold, design: .rounded))
                  .foregroundColor(isDark ? .white : Color(hexString: "#0F172A"))
                Text(opt.subtitle)
                  .font(.system(size: 12))
                  .foregroundColor(isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B"))
                  .lineLimit(1)
              }

              Spacer()

              Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 22))
                .foregroundColor(selected ? accent : Color.gray.opacity(0.35))
            }
            .padding(14)
            .background(isDark ? Color(hexString: "#172033") : Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
              RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(selected ? accent : Color.clear, lineWidth: 1.8)
            )
          }
          .buttonStyle(NativeSpringButtonStyle())
        }
      }

      Spacer()
    }
    .padding(.horizontal, 20)
    .padding(.vertical, 16)
    .background(isDark ? Color(hexString: "#0B1120") : Color(.systemGroupedBackground))
    .preferredColorScheme(isDark ? .dark : .light)
  }
}

// MARK: - Native SwiftUI Referral Page

struct NativeReferralFriend: Identifiable {
  let id: String
  let name: String
  let date: String
  let status: String
  let isRewarded: Bool
  let reward: String
}

final class NativeReferralState: ObservableObject {
  @Published var appName: String = "VTU"
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var isLoading: Bool = true
  @Published var code: String = ""
  @Published var referralLink: String = ""
  @Published var totalInvited: Int = 0
  @Published var rewardedCount: Int = 0
  @Published var pendingCount: Int = 0
  @Published var totalEarned: String = "₦0.00"
  @Published var bonusPerInvite: String = ""
  @Published var friends: [NativeReferralFriend] = []

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ d: [String: Any]) {
    if let v = d["appName"] as? String { appName = v }
    if let v = d["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = d["isDark"] as? Bool { isDark = v }
    if let v = d["isLoading"] as? Bool { isLoading = v }
    if let v = d["code"] as? String { code = v }
    if let v = d["referralLink"] as? String { referralLink = v }
    if let v = d["totalInvited"] as? Int { totalInvited = v }
    if let v = d["rewardedCount"] as? Int { rewardedCount = v }
    if let v = d["pendingCount"] as? Int { pendingCount = v }
    if let v = d["totalEarned"] as? String { totalEarned = v }
    if let v = d["bonusPerInvite"] as? String { bonusPerInvite = v }
    if let raw = d["friends"] as? [[String: Any]] {
      friends = raw.enumerated().map { idx, f in
        let status = (f["status"] as? String) ?? "Pending"
        let isRew = (f["isRewarded"] as? Bool) ?? (status.lowercased() == "rewarded")
        return NativeReferralFriend(
          id: (f["id"] as? String) ?? "\(idx)",
          name: (f["name"] as? String) ?? "Friend",
          date: (f["date"] as? String) ?? "",
          status: status,
          isRewarded: isRew,
          reward: (f["reward"] as? String) ?? ""
        )
      }
    }
  }
}

final class NativeReferralFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeReferralPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeReferralPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeReferralState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeReferralView>
  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "com.vtu.native_ios/referral_view_\(viewId)", binaryMessenger: messenger)
    if let d = args as? [String: Any] { state.apply(d) }
    let ch = channel
    host = UIHostingController(rootView: NativeReferralView(state: state) { name in
      ch.invokeMethod("action", arguments: ["name": name])
    })
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeReferralView: View {
  @ObservedObject var state: NativeReferralState
  let onAction: (String) -> Void
  @State private var copied = false

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Invite & Earn", isDark: state.isDark) { onAction("back") }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 18) {
            // Gradient Hero
            VStack(spacing: 12) {
              ZStack {
                Circle().fill(Color.white.opacity(0.20)).frame(width: 60, height: 60)
                Image(systemName: "gift.fill")
                  .font(.system(size: 26, weight: .bold))
                  .foregroundColor(.white)
              }
              Text("Invite Friends & Earn")
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
              Text(state.bonusPerInvite.isEmpty
                   ? "Share your code and earn bonus credit on every active friend."
                   : "Earn \(state.bonusPerInvite) when your friends join \(state.appName)!")
                .font(.system(size: 13.5))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

              if !state.code.isEmpty {
                HStack(spacing: 12) {
                  Text(state.code)
                    .font(.system(size: 18, weight: .heavy, design: .monospaced))
                    .foregroundColor(.white)
                  Button {
                    UIPasteboard.general.string = state.code
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    withAnimation { copied = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                      withAnimation { copied = false }
                    }
                    onAction("copyCode")
                  } label: {
                    Image(systemName: copied ? "checkmark.circle.fill" : "doc.on.doc.fill")
                      .font(.system(size: 16))
                      .foregroundColor(copied ? Color(hexString: "#BBF7D0") : .white)
                  }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.18))
                .clipShape(Capsule())
              }

              Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                onAction("shareInvite")
              } label: {
                HStack(spacing: 7) {
                  Image(systemName: "square.and.arrow.up")
                  Text("Share Invite Link")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                }
                .foregroundColor(state.accent)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color.white)
                .clipShape(Capsule())
              }
              .buttonStyle(NativeSpringButtonStyle())
              .padding(.top, 4)
            }
            .padding(22)
            .background(
              LinearGradient(
                colors: [state.accent, Color(hexString: "#7C3AED")],
                startPoint: .topLeading, endPoint: .bottomTrailing
              )
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

            // Stats Row
            HStack(spacing: 12) {
              VStack(spacing: 4) {
                Text("\(state.totalInvited)")
                  .font(.system(size: 24, weight: .heavy, design: .rounded))
                  .monospacedDigit()
                  .foregroundColor(primaryText)
                Text("Friends Invited")
                  .font(.system(size: 12, weight: .medium, design: .rounded))
                  .foregroundColor(secondaryText)
              }
              .frame(maxWidth: .infinity)
              .padding(.vertical, 18)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(subtleStroke, lineWidth: 1))

              VStack(spacing: 4) {
                Text(state.totalEarned)
                  .font(.system(size: 22, weight: .heavy, design: .rounded))
                  .monospacedDigit()
                  .foregroundColor(Color(hexString: "#10B981"))
                  .lineLimit(1)
                  .minimumScaleFactor(0.7)
                Text("Total Earned")
                  .font(.system(size: 12, weight: .medium, design: .rounded))
                  .foregroundColor(secondaryText)
              }
              .frame(maxWidth: .infinity)
              .padding(.vertical, 18)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(subtleStroke, lineWidth: 1))
            }

            // Milestone & Breakdown Card
            let nextTier: Int = state.totalInvited < 5 ? 5 : (state.totalInvited < 10 ? 10 : (state.totalInvited < 25 ? 25 : 50))
            let progress = min(1.0, Double(state.totalInvited) / Double(nextTier))
            VStack(alignment: .leading, spacing: 12) {
              HStack {
                Text("Referral Progress")
                  .font(.system(size: 14, weight: .bold, design: .rounded))
                  .foregroundColor(primaryText)
                Spacer()
                Text("\(state.totalInvited)/\(nextTier) invites")
                  .font(.system(size: 12, weight: .bold, design: .rounded))
                  .foregroundColor(state.accent)
              }
              GeometryReader { geo in
                ZStack(alignment: .leading) {
                  Capsule().fill(subtleStroke).frame(height: 7)
                  Capsule().fill(state.accent).frame(width: max(8, geo.size.width * progress), height: 7)
                }
              }
              .frame(height: 7)

              HStack(spacing: 10) {
                HStack(spacing: 6) {
                  Circle().fill(Color(hexString: "#10B981")).frame(width: 7, height: 7)
                  Text("\(state.rewardedCount) Rewarded")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(primaryText)
                }
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Color(hexString: "#10B981").opacity(0.10))
                .clipShape(Capsule())

                HStack(spacing: 6) {
                  Circle().fill(Color(hexString: "#F59E0B")).frame(width: 7, height: 7)
                  Text("\(state.pendingCount) Pending")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(primaryText)
                }
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Color(hexString: "#F59E0B").opacity(0.10))
                .clipShape(Capsule())
                Spacer()
              }
            }
            .padding(16)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            // Recent Referrals
            if !state.friends.isEmpty {
              VStack(alignment: .leading, spacing: 8) {
                Text("YOUR REFERRALS")
                  .font(.system(size: 11, weight: .bold, design: .rounded))
                  .tracking(0.8)
                  .foregroundColor(secondaryText)
                  .padding(.horizontal, 6)

                VStack(spacing: 0) {
                  ForEach(Array(state.friends.enumerated()), id: \.element.id) { idx, f in
                    HStack(spacing: 12) {
                      Circle()
                        .fill(state.accent.opacity(0.14))
                        .frame(width: 38, height: 38)
                        .overlay(
                          Text(String(f.name.prefix(1)).uppercased())
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(state.accent)
                        )
                      VStack(alignment: .leading, spacing: 2) {
                        Text(f.name)
                          .font(.system(size: 14.5, weight: .semibold, design: .rounded))
                          .foregroundColor(primaryText)
                        if !f.date.isEmpty {
                          Text(f.date).font(.system(size: 11.5)).foregroundColor(secondaryText)
                        }
                      }
                      Spacer()
                      VStack(alignment: .trailing, spacing: 3) {
                        if !f.reward.isEmpty {
                          Text(f.reward)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hexString: "#10B981"))
                        }
                        Text(f.status)
                          .font(.system(size: 11, weight: .bold, design: .rounded))
                          .foregroundColor(f.isRewarded ? Color(hexString: "#10B981") : Color(hexString: "#D97706"))
                          .padding(.horizontal, 9)
                          .padding(.vertical, 4)
                          .background((f.isRewarded ? Color(hexString: "#10B981") : Color(hexString: "#F59E0B")).opacity(0.12))
                          .clipShape(Capsule())
                      }
                    }
                    .padding(14)
                    if idx < state.friends.count - 1 {
                      Divider().padding(.leading, 64).opacity(state.isDark ? 0.25 : 0.6)
                    }
                  }
                }
                .background(cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
              }
            }
          }
          .padding(.horizontal, 16)
          .padding(.bottom, 36)
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }
}

// MARK: - Native SwiftUI Change PIN Page

final class NativeChangePinState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var saving: Bool = false
  @Published var errorMessage: String = ""

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ d: [String: Any]) {
    if let v = d["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = d["isDark"] as? Bool { isDark = v }
    if let v = d["saving"] as? Bool { saving = v }
    if let v = d["errorMessage"] as? String { errorMessage = v }
  }
}

final class NativeChangePinFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeChangePinPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeChangePinPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeChangePinState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeChangePinView>
  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "com.vtu.native_ios/change_pin_view_\(viewId)", binaryMessenger: messenger)
    if let d = args as? [String: Any] { state.apply(d) }
    let ch = channel
    host = UIHostingController(rootView: NativeChangePinView(state: state) { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    })
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeChangePinView: View {
  @ObservedObject var state: NativeChangePinState
  let onAction: (String, [String: Any]) -> Void

  @State private var currentPin = ""
  @State private var newPin = ""
  @State private var confirmPin = ""
  @State private var showCurrent = false
  @State private var showNew = false
  @State private var showConfirm = false

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Change PIN", isDark: state.isDark) { onAction("back", [:]) }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 18) {
            VStack(spacing: 0) {
              pinRow(label: "CURRENT PIN", text: $currentPin, show: $showCurrent)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              pinRow(label: "NEW 4-DIGIT PIN", text: $newPin, show: $showNew)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              pinRow(label: "CONFIRM NEW PIN", text: $confirmPin, show: $showConfirm)
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            if !state.errorMessage.isEmpty {
              Text(state.errorMessage)
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(.red)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 6)
            }

            Button {
              UIImpactFeedbackGenerator(style: .medium).impactOccurred()
              onAction("submit", [
                "current": currentPin,
                "newPin": newPin,
                "confirm": confirmPin,
              ])
            } label: {
              HStack(spacing: 8) {
                if state.saving { ProgressView().tint(.white) }
                Text(state.saving ? "Updating..." : "Update PIN")
                  .font(.system(size: 16, weight: .bold, design: .rounded))
              }
              .foregroundColor(.white)
              .frame(maxWidth: .infinity)
              .frame(height: 52)
              .background(state.accent)
              .clipShape(Capsule())
            }
            .disabled(state.saving)
            .buttonStyle(NativeSpringButtonStyle())

            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("forgotPin", [:])
            } label: {
              Text("Forgot PIN? Send reset link")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(state.accent)
            }
            .padding(.top, 4)
          }
          .padding(.horizontal, 16)
          .padding(.top, 6)
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func pinRow(label: String, text: Binding<String>, show: Binding<Bool>) -> some View {
    HStack {
      VStack(alignment: .leading, spacing: 5) {
        Text(label)
          .font(.system(size: 10.5, weight: .bold, design: .rounded))
          .tracking(0.8)
          .foregroundColor(secondaryText)
        Group {
          if show.wrappedValue {
            TextField("••••", text: text)
          } else {
            SecureField("••••", text: text)
          }
        }
        .keyboardType(.numberPad)
        .font(.system(size: 19, weight: .bold, design: .rounded))
        .foregroundColor(primaryText)
      }
      Button { show.wrappedValue.toggle() } label: {
        Image(systemName: show.wrappedValue ? "eye.slash" : "eye")
          .foregroundColor(secondaryText)
      }
    }
    .padding(16)
  }
}

// MARK: - Native SwiftUI Change Password Page

final class NativeChangePasswordState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var saving: Bool = false
  @Published var errorMessage: String = ""

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ d: [String: Any]) {
    if let v = d["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = d["isDark"] as? Bool { isDark = v }
    if let v = d["saving"] as? Bool { saving = v }
    if let v = d["errorMessage"] as? String { errorMessage = v }
  }
}

final class NativeChangePasswordFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeChangePasswordPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeChangePasswordPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeChangePasswordState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeChangePasswordView>
  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "com.vtu.native_ios/change_password_view_\(viewId)", binaryMessenger: messenger)
    if let d = args as? [String: Any] { state.apply(d) }
    let ch = channel
    host = UIHostingController(rootView: NativeChangePasswordView(state: state) { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    })
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeChangePasswordView: View {
  @ObservedObject var state: NativeChangePasswordState
  let onAction: (String, [String: Any]) -> Void

  @State private var currentPw = ""
  @State private var newPw = ""
  @State private var confirmPw = ""
  @State private var showCurrent = false
  @State private var showNew = false
  @State private var showConfirm = false

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Change Password", isDark: state.isDark) { onAction("back", [:]) }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 18) {
            VStack(spacing: 0) {
              pwRow(label: "CURRENT PASSWORD", text: $currentPw, show: $showCurrent)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              pwRow(label: "NEW PASSWORD", text: $newPw, show: $showNew)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              pwRow(label: "CONFIRM NEW PASSWORD", text: $confirmPw, show: $showConfirm)
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            if !state.errorMessage.isEmpty {
              Text(state.errorMessage)
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(.red)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 6)
            }

            Button {
              UIImpactFeedbackGenerator(style: .medium).impactOccurred()
              onAction("submit", [
                "current": currentPw,
                "newPassword": newPw,
                "confirm": confirmPw,
              ])
            } label: {
              HStack(spacing: 8) {
                if state.saving { ProgressView().tint(.white) }
                Text(state.saving ? "Updating..." : "Update Password")
                  .font(.system(size: 16, weight: .bold, design: .rounded))
              }
              .foregroundColor(.white)
              .frame(maxWidth: .infinity)
              .frame(height: 52)
              .background(state.accent)
              .clipShape(Capsule())
            }
            .disabled(state.saving)
            .buttonStyle(NativeSpringButtonStyle())
          }
          .padding(.horizontal, 16)
          .padding(.top, 6)
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func pwRow(label: String, text: Binding<String>, show: Binding<Bool>) -> some View {
    HStack {
      VStack(alignment: .leading, spacing: 5) {
        Text(label)
          .font(.system(size: 10.5, weight: .bold, design: .rounded))
          .tracking(0.8)
          .foregroundColor(secondaryText)
        Group {
          if show.wrappedValue {
            TextField("••••••••", text: text)
          } else {
            SecureField("••••••••", text: text)
          }
        }
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .font(.system(size: 16, weight: .semibold, design: .rounded))
        .foregroundColor(primaryText)
      }
      Button { show.wrappedValue.toggle() } label: {
        Image(systemName: show.wrappedValue ? "eye.slash" : "eye")
          .foregroundColor(secondaryText)
      }
    }
    .padding(16)
  }
}


// MARK: - Native Notifications View

final class NativeNotificationsState: ObservableObject {
  @Published var isDark: Bool = false
  @Published var accent: Color = Color(hexString: "#0B4FD2")
  @Published var loading: Bool = false
  @Published var filter: String = "all"
  @Published var unreadCount: Int = 0
  @Published var items: [[String: Any]] = []

  func apply(_ d: [String: Any]) {
    isDark = (d["isDark"] as? Bool) ?? isDark
    if let h = d["primaryHex"] as? String, !h.isEmpty { accent = Color(hexString: h) }
    if let l = d["loading"] as? Bool { loading = l }
    if let f = d["filter"] as? String, !f.isEmpty { filter = f }
    if let u = d["unreadCount"] as? Int { unreadCount = u }
    if let list = d["items"] as? [[String: Any]] { items = list }
  }
}

final class NativeNotificationsFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeNotificationsController(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}

final class NativeNotificationsController: NSObject, FlutterPlatformView {
  private let state = NativeNotificationsState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeNotificationsView>
  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let ch = FlutterMethodChannel(name: "com.vtu.native_ios/notifications_view_\(viewId)", binaryMessenger: messenger)
    self.channel = ch
    if let d = args as? [String: Any] { state.apply(d) }
    self.host = UIHostingController(rootView: NativeNotificationsView(state: state, onAction: { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    }, onRefresh: {
      ch.invokeMethod("refresh", arguments: nil)
    }))
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeNotificationsView: View {
  @ObservedObject var state: NativeNotificationsState
  let onAction: (String, [String: Any]) -> Void
  let onRefresh: () -> Void

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  private let tabs: [(id: String, label: String)] = [
    ("all", "All"),
    ("unread", "Unread"),
    ("broadcast", "Broadcasts"),
    ("transaction", "Transactions"),
  ]

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Notifications", isDark: state.isDark) { onAction("back", [:]) }

        // Filter pills + Mark All Read
        HStack(spacing: 10) {
          ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
              ForEach(tabs, id: \.id) { tab in
                let active = state.filter == tab.id
                Button {
                  UIImpactFeedbackGenerator(style: .light).impactOccurred()
                  onAction("filter", ["filter": tab.id])
                } label: {
                  HStack(spacing: 5) {
                    Text(tab.label)
                      .font(.system(size: 13, weight: .semibold, design: .rounded))
                    if tab.id == "unread" && state.unreadCount > 0 {
                      Text("\(state.unreadCount)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(active ? Color.white.opacity(0.25) : state.accent.opacity(0.14))
                        .clipShape(Capsule())
                    }
                  }
                  .foregroundColor(active ? .white : primaryText)
                  .padding(.horizontal, 14)
                  .padding(.vertical, 8)
                  .background(active ? state.accent : cardBg)
                  .clipShape(Capsule())
                  .overlay(Capsule().stroke(active ? Color.clear : subtleStroke, lineWidth: 1))
                }
                .buttonStyle(.plain)
              }
            }
            .padding(.horizontal, 16)
          }
        }
        .padding(.bottom, 10)

        if state.unreadCount > 0 {
          HStack {
            Text("\(state.unreadCount) unread")
              .font(.system(size: 12.5, weight: .medium, design: .rounded))
              .foregroundColor(secondaryText)
            Spacer()
            Button {
              UIImpactFeedbackGenerator(style: .light).impactOccurred()
              onAction("markAllRead", [:])
            } label: {
              Text("Mark all read")
                .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                .foregroundColor(state.accent)
            }
          }
          .padding(.horizontal, 20)
          .padding(.bottom, 8)
        }

        ScrollView(.vertical, showsIndicators: false) {
          if state.loading && state.items.isEmpty {
            VStack(spacing: 12) {
              ProgressView().scaleEffect(1.1)
              Text("Loading notifications...")
                .font(.system(size: 13.5, design: .rounded))
                .foregroundColor(secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 90)
          } else if state.items.isEmpty {
            VStack(spacing: 12) {
              Image(systemName: "bell.slash")
                .font(.system(size: 36, weight: .light))
                .foregroundColor(secondaryText.opacity(0.55))
              Text("All caught up")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(primaryText)
              Text("No notifications in this view right now.")
                .font(.system(size: 13.5, design: .rounded))
                .foregroundColor(secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 90)
          } else {
            LazyVStack(spacing: 10) {
              ForEach(Array(state.items.enumerated()), id: \.offset) { _, item in
                let id = (item["id"] as? String) ?? ""
                let title = (item["title"] as? String) ?? "Notification"
                let desc = (item["description"] as? String) ?? ""
                let date = (item["date"] as? String) ?? ""
                let kind = (item["kind"] as? String) ?? "info"
                let unread = (item["unread"] as? Bool) ?? false
                let statusLabel = (item["statusLabel"] as? String) ?? ""
                let accentHex = (item["accentHex"] as? String) ?? "#0B4FD2"
                let imageUrl = (item["imageUrl"] as? String) ?? ""
                let itemColor = Color(hexString: accentHex)

                Button {
                  UIImpactFeedbackGenerator(style: .light).impactOccurred()
                  onAction("openItem", ["id": id])
                } label: {
                  HStack(alignment: .top, spacing: 12) {
                    ZStack {
                      Circle()
                        .fill(itemColor.opacity(state.isDark ? 0.2 : 0.12))
                        .frame(width: 40, height: 40)
                      Image(systemName: iconForKind(kind))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(itemColor)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                      HStack(spacing: 6) {
                        Text(title)
                          .font(.system(size: 14.5, weight: unread ? .bold : .semibold, design: .rounded))
                          .foregroundColor(primaryText)
                          .lineLimit(1)
                        if unread {
                          Circle().fill(state.accent).frame(width: 7, height: 7)
                        }
                        Spacer(minLength: 4)
                        if !statusLabel.isEmpty {
                          Text(statusLabel)
                            .font(.system(size: 10.5, weight: .bold, design: .rounded))
                            .foregroundColor(itemColor)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(itemColor.opacity(0.12))
                            .clipShape(Capsule())
                        }
                      }
                      Text(desc)
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(secondaryText)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                      if !imageUrl.isEmpty, let url = URL(string: imageUrl) {
                        AsyncImage(url: url) { phase in
                          if case .success(let img) = phase {
                            img
                              .resizable()
                              .scaledToFill()
                              .frame(maxWidth: .infinity)
                              .frame(height: 130)
                              .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                              .padding(.top, 4)
                          }
                        }
                      }
                      Text(date)
                        .font(.system(size: 11.5, weight: .medium, design: .rounded))
                        .foregroundColor(secondaryText.opacity(0.75))
                        .padding(.top, 1)
                    }
                  }
                  .padding(14)
                  .background(cardBg)
                  .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                  .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                      .stroke(unread ? state.accent.opacity(0.28) : subtleStroke, lineWidth: 1)
                  )
                }
                .buttonStyle(NativeSpringButtonStyle())
              }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
          }
        }
        .refreshable {
          onRefresh()
          try? await Task.sleep(nanoseconds: 550_000_000)
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func iconForKind(_ kind: String) -> String {
    switch kind {
    case "transaction": return "bolt.fill"
    case "wallet": return "wallet.pass.fill"
    case "security": return "shield.lefthalf.filled"
    case "broadcast": return "megaphone.fill"
    default: return "bell.fill"
    }
  }
}

// MARK: - Native Promo Codes View

final class NativePromosState: ObservableObject {
  @Published var isDark: Bool = false
  @Published var accent: Color = Color(hexString: "#0B4FD2")
  @Published var loading: Bool = false
  @Published var claiming: Bool = false
  @Published var errorMessage: String = ""
  @Published var successMessage: String = ""
  @Published var promos: [[String: Any]] = []

  func apply(_ d: [String: Any]) {
    isDark = (d["isDark"] as? Bool) ?? isDark
    if let h = d["primaryHex"] as? String, !h.isEmpty { accent = Color(hexString: h) }
    if let l = d["loading"] as? Bool { loading = l }
    if let c = d["claiming"] as? Bool { claiming = c }
    if let e = d["errorMessage"] as? String { errorMessage = e }
    if let s = d["successMessage"] as? String { successMessage = s }
    if let list = d["promos"] as? [[String: Any]] { promos = list }
  }
}

final class NativePromosFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativePromosController(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}

final class NativePromosController: NSObject, FlutterPlatformView {
  private let state = NativePromosState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativePromosView>
  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let ch = FlutterMethodChannel(name: "com.vtu.native_ios/promos_view_\(viewId)", binaryMessenger: messenger)
    self.channel = ch
    if let d = args as? [String: Any] { state.apply(d) }
    self.host = UIHostingController(rootView: NativePromosView(state: state, onAction: { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    }, onRefresh: {
      ch.invokeMethod("refresh", arguments: nil)
    }))
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativePromosView: View {
  @ObservedObject var state: NativePromosState
  let onAction: (String, [String: Any]) -> Void
  let onRefresh: () -> Void

  @State private var codeInput = ""

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Promo Codes", isDark: state.isDark) { onAction("back", [:]) }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 16) {
            // Claim card
            VStack(alignment: .leading, spacing: 12) {
              Text("REDEEM VOUCHER")
                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                .tracking(0.8)
                .foregroundColor(secondaryText)

              HStack(spacing: 10) {
                TextField("Enter promo code", text: $codeInput)
                  .textInputAutocapitalization(.characters)
                  .autocorrectionDisabled()
                  .font(.system(size: 15, weight: .semibold, design: .rounded))
                  .foregroundColor(primaryText)
                  .padding(.horizontal, 14)
                  .frame(height: 46)
                  .background(state.isDark ? Color.white.opacity(0.06) : Color(hexString: "#F1F5F9"))
                  .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Button {
                  UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                  onAction("claim", ["code": codeInput.trimmingCharacters(in: .whitespacesAndNewlines)])
                } label: {
                  HStack(spacing: 6) {
                    if state.claiming { ProgressView().tint(.white).scaleEffect(0.85) }
                    Text(state.claiming ? "..." : "Claim")
                      .font(.system(size: 14.5, weight: .bold, design: .rounded))
                  }
                  .foregroundColor(.white)
                  .padding(.horizontal, 18)
                  .frame(height: 46)
                  .background(state.accent)
                  .clipShape(Capsule())
                }
                .disabled(state.claiming || codeInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(NativeSpringButtonStyle())
              }

              if !state.errorMessage.isEmpty {
                Text(state.errorMessage)
                  .font(.system(size: 12.5, weight: .medium, design: .rounded))
                  .foregroundColor(.red)
              }
              if !state.successMessage.isEmpty {
                Text(state.successMessage)
                  .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                  .foregroundColor(Color(hexString: "#10B981"))
              }
            }
            .padding(16)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            HStack {
              Text("YOUR PROMOS")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(0.8)
                .foregroundColor(secondaryText)
              Spacer()
            }
            .padding(.horizontal, 4)

            if state.loading && state.promos.isEmpty {
              ProgressView().padding(.top, 36)
            } else if state.promos.isEmpty {
              VStack(spacing: 10) {
                Image(systemName: "tag.slash")
                  .font(.system(size: 32, weight: .light))
                  .foregroundColor(secondaryText.opacity(0.55))
                Text("No active promos yet")
                  .font(.system(size: 16, weight: .bold, design: .rounded))
                  .foregroundColor(primaryText)
                Text("Claim a voucher code above to save on data or airtime.")
                  .font(.system(size: 13, design: .rounded))
                  .foregroundColor(secondaryText)
                  .multilineTextAlignment(.center)
              }
              .padding(.vertical, 48)
              .padding(.horizontal, 20)
            } else {
              ForEach(Array(state.promos.enumerated()), id: \.offset) { _, p in
                let code = (p["code"] as? String) ?? ""
                let desc = (p["description"] as? String) ?? ""
                let discountLabel = (p["discountLabel"] as? String) ?? ""
                let network = (p["network"] as? String) ?? "ALL"
                let status = (p["status"] as? String) ?? "active"
                let expires = (p["expiresLabel"] as? String) ?? ""
                let isUsed = status.lowercased() == "used" || status.lowercased() == "expired"

                VStack(alignment: .leading, spacing: 12) {
                  HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                      HStack(spacing: 8) {
                        Text(code)
                          .font(.system(size: 17, weight: .heavy, design: .monospaced))
                          .foregroundColor(primaryText)
                        Button {
                          UIImpactFeedbackGenerator(style: .light).impactOccurred()
                          onAction("copy", ["code": code])
                        } label: {
                          Image(systemName: "doc.on.doc")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(secondaryText)
                        }
                      }
                      if !desc.isEmpty {
                        Text(desc)
                          .font(.system(size: 13, design: .rounded))
                          .foregroundColor(secondaryText)
                      }
                    }
                    Spacer()
                    Text(discountLabel)
                      .font(.system(size: 13, weight: .bold, design: .rounded))
                      .foregroundColor(isUsed ? secondaryText : state.accent)
                      .padding(.horizontal, 10)
                      .padding(.vertical, 5)
                      .background((isUsed ? secondaryText : state.accent).opacity(0.12))
                      .clipShape(Capsule())
                  }

                  HStack {
                    Text(network == "ALL" ? "All networks" : network)
                      .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                      .foregroundColor(secondaryText)
                    if !expires.isEmpty {
                      Text("• \(expires)")
                        .font(.system(size: 11.5, design: .rounded))
                        .foregroundColor(secondaryText.opacity(0.8))
                    }
                    Spacer()
                    if !isUsed {
                      Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        onAction("use", ["code": code, "network": network])
                      } label: {
                        Text("Use Promo")
                          .font(.system(size: 12.5, weight: .bold, design: .rounded))
                          .foregroundColor(.white)
                          .padding(.horizontal, 14)
                          .padding(.vertical, 7)
                          .background(state.accent)
                          .clipShape(Capsule())
                      }
                      .buttonStyle(NativeSpringButtonStyle())
                    } else {
                      Text(status.capitalized)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(secondaryText.opacity(0.7))
                    }
                  }
                }
                .padding(16)
                .background(cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
                .opacity(isUsed ? 0.65 : 1)
              }
            }
          }
          .padding(.horizontal, 16)
          .padding(.bottom, 28)
        }
        .refreshable {
          onRefresh()
          try? await Task.sleep(nanoseconds: 550_000_000)
        }
      }
    }
    .onChange(of: state.successMessage) { newVal in
      if !newVal.isEmpty { codeInput = "" }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }
}

// MARK: - Native Forgot Password View

final class NativeForgotPasswordState: ObservableObject {
  @Published var isDark: Bool = false
  @Published var accent: Color = Color(hexString: "#0B4FD2")
  @Published var step: Int = 0
  @Published var loading: Bool = false
  @Published var sendingOtp: Bool = false
  @Published var maskedEmail: String = ""
  @Published var countdown: Int = 0
  @Published var errorMessage: String = ""
  @Published var pastedOtp: String = ""

  func apply(_ d: [String: Any]) {
    isDark = (d["isDark"] as? Bool) ?? isDark
    if let h = d["primaryHex"] as? String, !h.isEmpty { accent = Color(hexString: h) }
    if let s = d["step"] as? Int { step = s }
    if let l = d["loading"] as? Bool { loading = l }
    if let so = d["sendingOtp"] as? Bool { sendingOtp = so }
    if let me = d["maskedEmail"] as? String { maskedEmail = me }
    if let c = d["countdown"] as? Int { countdown = c }
    if let e = d["errorMessage"] as? String { errorMessage = e }
    if let p = d["pastedOtp"] as? String, !p.isEmpty { pastedOtp = p }
  }
}

final class NativeForgotPasswordFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeForgotPasswordController(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}

final class NativeForgotPasswordController: NSObject, FlutterPlatformView {
  private let state = NativeForgotPasswordState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeForgotPasswordView>
  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let ch = FlutterMethodChannel(name: "com.vtu.native_ios/forgot_password_view_\(viewId)", binaryMessenger: messenger)
    self.channel = ch
    if let d = args as? [String: Any] { state.apply(d) }
    self.host = UIHostingController(rootView: NativeForgotPasswordView(state: state, onAction: { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    }))
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeForgotPasswordView: View {
  @ObservedObject var state: NativeForgotPasswordState
  let onAction: (String, [String: Any]) -> Void

  @State private var otp = ""
  @State private var newPw = ""
  @State private var confirmPw = ""
  @State private var showNew = false
  @State private var showConfirm = false

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: state.step == 0 ? "Verify Code" : "New Password", isDark: state.isDark) {
          onAction("back", [:])
        }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 20) {
            if state.step == 0 {
              VStack(alignment: .leading, spacing: 8) {
                Text("Enter the 6-digit code")
                  .font(.system(size: 24, weight: .bold, design: .rounded))
                  .foregroundColor(primaryText)
                Text(state.maskedEmail.isEmpty
                     ? "We sent a verification code to your email address."
                     : "We sent a verification code to \(state.maskedEmail).")
                  .font(.system(size: 14, design: .rounded))
                  .foregroundColor(secondaryText)
              }
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding(.top, 8)

              VStack(spacing: 12) {
                TextField("••••••", text: $otp)
                  .keyboardType(.numberPad)
                  .multilineTextAlignment(.center)
                  .font(.system(size: 30, weight: .bold, design: .monospaced))
                  .foregroundColor(primaryText)
                  .padding(.vertical, 16)
                  .onChange(of: otp) { val in
                    let digits = val.filter { $0.isNumber }
                    otp = String(digits.prefix(6))
                    if otp.count == 6 && !state.loading {
                      onAction("verifyOtp", ["otp": otp])
                    }
                  }

                HStack {
                  Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onAction("pasteOtp", [:])
                  } label: {
                    Label("Paste code", systemImage: "doc.on.clipboard")
                      .font(.system(size: 13, weight: .semibold, design: .rounded))
                      .foregroundColor(state.accent)
                  }
                  Spacer()
                  if state.countdown > 0 {
                    Text("Resend in \(state.countdown)s")
                      .font(.system(size: 13, weight: .medium, design: .rounded))
                      .foregroundColor(secondaryText)
                  } else {
                    Button {
                      UIImpactFeedbackGenerator(style: .light).impactOccurred()
                      onAction("resendOtp", [:])
                    } label: {
                      Text(state.sendingOtp ? "Sending..." : "Resend code")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(state.accent)
                    }
                    .disabled(state.sendingOtp)
                  }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
              }
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

              if !state.errorMessage.isEmpty {
                Text(state.errorMessage)
                  .font(.system(size: 12.5, weight: .medium, design: .rounded))
                  .foregroundColor(.red)
                  .frame(maxWidth: .infinity, alignment: .leading)
              }

              Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                onAction("verifyOtp", ["otp": otp])
              } label: {
                HStack(spacing: 8) {
                  if state.loading { ProgressView().tint(.white) }
                  Text(state.loading ? "Verifying..." : "Verify Code")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(state.accent)
                .clipShape(Capsule())
              }
              .disabled(state.loading || otp.count != 6)
              .buttonStyle(NativeSpringButtonStyle())
            } else {
              VStack(alignment: .leading, spacing: 8) {
                Text("Create a new password")
                  .font(.system(size: 24, weight: .bold, design: .rounded))
                  .foregroundColor(primaryText)
                Text("Choose a strong password with at least 6 characters.")
                  .font(.system(size: 14, design: .rounded))
                  .foregroundColor(secondaryText)
              }
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding(.top, 8)

              VStack(spacing: 0) {
                pwField(label: "NEW PASSWORD", text: $newPw, show: $showNew)
                Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
                pwField(label: "CONFIRM PASSWORD", text: $confirmPw, show: $showConfirm)
              }
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

              if !state.errorMessage.isEmpty {
                Text(state.errorMessage)
                  .font(.system(size: 12.5, weight: .medium, design: .rounded))
                  .foregroundColor(.red)
                  .frame(maxWidth: .infinity, alignment: .leading)
              }

              Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                onAction("resetPassword", ["newPassword": newPw, "confirm": confirmPw])
              } label: {
                HStack(spacing: 8) {
                  if state.loading { ProgressView().tint(.white) }
                  Text(state.loading ? "Updating..." : "Update Password")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(state.accent)
                .clipShape(Capsule())
              }
              .disabled(state.loading)
              .buttonStyle(NativeSpringButtonStyle())
            }
          }
          .padding(.horizontal, 16)
          .padding(.bottom, 28)
        }
      }
    }
    .onChange(of: state.pastedOtp) { code in
      if !code.isEmpty { otp = String(code.prefix(6)) }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func pwField(label: String, text: Binding<String>, show: Binding<Bool>) -> some View {
    HStack {
      VStack(alignment: .leading, spacing: 5) {
        Text(label)
          .font(.system(size: 10.5, weight: .bold, design: .rounded))
          .tracking(0.8)
          .foregroundColor(secondaryText)
        Group {
          if show.wrappedValue {
            TextField("••••••••", text: text)
          } else {
            SecureField("••••••••", text: text)
          }
        }
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .font(.system(size: 16, weight: .semibold, design: .rounded))
        .foregroundColor(primaryText)
      }
      Button { show.wrappedValue.toggle() } label: {
        Image(systemName: show.wrappedValue ? "eye.slash" : "eye")
          .foregroundColor(secondaryText)
      }
    }
    .padding(16)
  }
}

// MARK: - Native Set Transaction PIN View

final class NativeSetPinState: ObservableObject {
  @Published var isDark: Bool = false
  @Published var accent: Color = Color(hexString: "#0B4FD2")
  @Published var saving: Bool = false
  @Published var errorMessage: String = ""

  func apply(_ d: [String: Any]) {
    isDark = (d["isDark"] as? Bool) ?? isDark
    if let h = d["primaryHex"] as? String, !h.isEmpty { accent = Color(hexString: h) }
    if let s = d["saving"] as? Bool { saving = s }
    if let e = d["errorMessage"] as? String { errorMessage = e }
  }
}

final class NativeSetPinFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeSetPinController(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}

final class NativeSetPinController: NSObject, FlutterPlatformView {
  private let state = NativeSetPinState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeSetPinView>
  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let ch = FlutterMethodChannel(name: "com.vtu.native_ios/set_pin_view_\(viewId)", binaryMessenger: messenger)
    self.channel = ch
    if let d = args as? [String: Any] { state.apply(d) }
    self.host = UIHostingController(rootView: NativeSetPinView(state: state, onAction: { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    }))
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeSetPinView: View {
  @ObservedObject var state: NativeSetPinState
  let onAction: (String, [String: Any]) -> Void

  @State private var pin = ""
  @State private var confirmPin = ""
  @State private var showPin = false
  @State private var showConfirm = false

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      ScrollView(.vertical, showsIndicators: false) {
        VStack(alignment: .leading, spacing: 20) {
          ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
              .fill(state.accent.opacity(0.14))
              .frame(width: 54, height: 54)
            Image(systemName: "lock.shield.fill")
              .font(.system(size: 24, weight: .semibold))
              .foregroundColor(state.accent)
          }
          .padding(.top, 26)

          VStack(alignment: .leading, spacing: 8) {
            Text("Set Your\nTransaction PIN")
              .font(.system(size: 30, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
            Text("A 4-digit PIN is required to authorize data purchases and wallet transfers.")
              .font(.system(size: 14.5, design: .rounded))
              .foregroundColor(secondaryText)
          }

          VStack(spacing: 0) {
            pinRow(label: "ENTER 4-DIGIT PIN", text: $pin, show: $showPin)
            Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
            pinRow(label: "CONFIRM 4-DIGIT PIN", text: $confirmPin, show: $showConfirm)
          }
          .background(cardBg)
          .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
          .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

          if !state.errorMessage.isEmpty {
            Text(state.errorMessage)
              .font(.system(size: 12.5, weight: .medium, design: .rounded))
              .foregroundColor(.red)
              .padding(.horizontal, 4)
          }

          Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            onAction("submit", ["pin": pin, "confirm": confirmPin])
          } label: {
            HStack(spacing: 8) {
              if state.saving { ProgressView().tint(.white) }
              Text(state.saving ? "Saving..." : "Save PIN")
                .font(.system(size: 16, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(state.accent)
            .clipShape(Capsule())
          }
          .disabled(state.saving)
          .buttonStyle(NativeSpringButtonStyle())
          .padding(.top, 4)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 32)
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func pinRow(label: String, text: Binding<String>, show: Binding<Bool>) -> some View {
    HStack {
      VStack(alignment: .leading, spacing: 5) {
        Text(label)
          .font(.system(size: 10.5, weight: .bold, design: .rounded))
          .tracking(0.8)
          .foregroundColor(secondaryText)
        Group {
          if show.wrappedValue {
            TextField("••••", text: text)
          } else {
            SecureField("••••", text: text)
          }
        }
        .keyboardType(.numberPad)
        .font(.system(size: 20, weight: .bold, design: .monospaced))
        .foregroundColor(primaryText)
        .onChange(of: text.wrappedValue) { val in
          let digits = val.filter { $0.isNumber }
          text.wrappedValue = String(digits.prefix(4))
        }
      }
      Button { show.wrappedValue.toggle() } label: {
        Image(systemName: show.wrappedValue ? "eye.slash" : "eye")
          .foregroundColor(secondaryText)
      }
    }
    .padding(16)
  }
}


// MARK: - Native Admin Create Promo View

final class NativeAdminPromoState: ObservableObject {
  @Published var isDark: Bool = false
  @Published var accent: Color = Color(hexString: "#0B4FD2")
  @Published var saving: Bool = false
  @Published var errorMessage: String = ""

  func apply(_ d: [String: Any]) {
    isDark = (d["isDark"] as? Bool) ?? isDark
    if let h = d["primaryHex"] as? String, !h.isEmpty { accent = Color(hexString: h) }
    if let s = d["saving"] as? Bool { saving = s }
    if let e = d["errorMessage"] as? String { errorMessage = e }
  }
}

final class NativeAdminPromoFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeAdminPromoController(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}

final class NativeAdminPromoController: NSObject, FlutterPlatformView {
  private let state = NativeAdminPromoState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeAdminPromoView>
  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let ch = FlutterMethodChannel(name: "com.vtu.native_ios/admin_promo_view_\(viewId)", binaryMessenger: messenger)
    self.channel = ch
    if let d = args as? [String: Any] { state.apply(d) }
    self.host = UIHostingController(rootView: NativeAdminPromoView(state: state, onAction: { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    }))
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeAdminPromoView: View {
  @ObservedObject var state: NativeAdminPromoState
  let onAction: (String, [String: Any]) -> Void

  @State private var code = ""
  @State private var desc = ""
  @State private var discount = ""
  @State private var isPercentage = false
  @State private var isFixedPrice = false
  @State private var maxUsesUser = "1"
  @State private var maxUsesTotal = "100"
  @State private var network = "ALL"
  @State private var planSize = "ALL"
  @State private var audience = "ALL"
  @State private var isActive = true

  private let networks = ["ALL", "MTN", "GLO", "AIRTEL", "9MOBILE"]
  private let audiences = [("ALL", "All Users"), ("NEW_USERS", "New Users Only")]

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Create Promo Code", isDark: state.isDark) { onAction("back", [:]) }

        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 16) {
            VStack(spacing: 0) {
              fieldRow(label: "PROMO CODE", placeholder: "LAUNCH20", text: $code, caps: true)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              fieldRow(label: "DESCRIPTION", placeholder: "Optional note", text: $desc, caps: false)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              fieldRow(label: "DISCOUNT AMOUNT", placeholder: "e.g. 50 or 10", text: $discount, keyboard: .decimalPad)
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            VStack(spacing: 0) {
              toggleRow("Percentage discount", isOn: $isPercentage)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              toggleRow("Fixed price override", isOn: $isFixedPrice)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              toggleRow("Active immediately", isOn: $isActive)
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            VStack(spacing: 0) {
              fieldRow(label: "MAX USES PER USER", placeholder: "1", text: $maxUsesUser, keyboard: .numberPad)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              fieldRow(label: "TOTAL MAX USES", placeholder: "100", text: $maxUsesTotal, keyboard: .numberPad)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              fieldRow(label: "PLAN SIZE", placeholder: "ALL or 1GB", text: $planSize, caps: true)
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            VStack(spacing: 0) {
              HStack {
                Text("Network")
                  .font(.system(size: 15, weight: .medium, design: .rounded))
                  .foregroundColor(primaryText)
                Spacer()
                Picker("Network", selection: $network) {
                  ForEach(networks, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.menu)
                .tint(state.accent)
              }
              .padding(16)
              Divider().padding(.leading, 16).opacity(state.isDark ? 0.25 : 0.6)
              HStack {
                Text("Audience")
                  .font(.system(size: 15, weight: .medium, design: .rounded))
                  .foregroundColor(primaryText)
                Spacer()
                Picker("Audience", selection: $audience) {
                  ForEach(audiences, id: \.0) { Text($0.1).tag($0.0) }
                }
                .pickerStyle(.menu)
                .tint(state.accent)
              }
              .padding(16)
            }
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

            if !state.errorMessage.isEmpty {
              Text(state.errorMessage)
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(.red)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }

            Button {
              UIImpactFeedbackGenerator(style: .medium).impactOccurred()
              onAction("submit", [
                "code": code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                "description": desc.trimmingCharacters(in: .whitespacesAndNewlines),
                "discount": discount.trimmingCharacters(in: .whitespacesAndNewlines),
                "isPercentage": isPercentage,
                "isFixedPrice": isFixedPrice,
                "maxUsesUser": maxUsesUser.trimmingCharacters(in: .whitespacesAndNewlines),
                "maxUsesTotal": maxUsesTotal.trimmingCharacters(in: .whitespacesAndNewlines),
                "network": network,
                "planSize": planSize.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                "audience": audience,
                "isActive": isActive,
              ])
            } label: {
              HStack(spacing: 8) {
                if state.saving { ProgressView().tint(.white) }
                Text(state.saving ? "Creating..." : "Create Promo")
                  .font(.system(size: 16, weight: .bold, design: .rounded))
              }
              .foregroundColor(.white)
              .frame(maxWidth: .infinity)
              .frame(height: 52)
              .background(state.accent)
              .clipShape(Capsule())
            }
            .disabled(state.saving)
            .buttonStyle(NativeSpringButtonStyle())
          }
          .padding(.horizontal, 16)
          .padding(.bottom, 32)
        }
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  private func fieldRow(label: String, placeholder: String, text: Binding<String>, caps: Bool = false, keyboard: UIKeyboardType = .default) -> some View {
    VStack(alignment: .leading, spacing: 5) {
      Text(label)
        .font(.system(size: 10.5, weight: .bold, design: .rounded))
        .tracking(0.8)
        .foregroundColor(secondaryText)
      TextField(placeholder, text: text)
        .keyboardType(keyboard)
        .textInputAutocapitalization(caps ? .characters : .sentences)
        .autocorrectionDisabled(caps)
        .font(.system(size: 15.5, weight: .semibold, design: .rounded))
        .foregroundColor(primaryText)
    }
    .padding(16)
  }

  private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
    Toggle(isOn: isOn) {
      Text(title)
        .font(.system(size: 15, weight: .medium, design: .rounded))
        .foregroundColor(primaryText)
    }
    .tint(state.accent)
    .padding(.horizontal, 16)
    .padding(.vertical, 12)
  }
}

// MARK: - Native Admin Announcements View

final class NativeAdminAnnouncementsState: ObservableObject {
  @Published var isDark: Bool = false
  @Published var accent: Color = Color(hexString: "#0B4FD2")
  @Published var loading: Bool = false
  @Published var errorMessage: String = ""
  @Published var items: [[String: Any]] = []

  func apply(_ d: [String: Any]) {
    isDark = (d["isDark"] as? Bool) ?? isDark
    if let h = d["primaryHex"] as? String, !h.isEmpty { accent = Color(hexString: h) }
    if let l = d["loading"] as? Bool { loading = l }
    if let e = d["errorMessage"] as? String { errorMessage = e }
    if let list = d["items"] as? [[String: Any]] { items = list }
  }
}

final class NativeAdminAnnouncementsFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeAdminAnnouncementsController(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}

final class NativeAdminAnnouncementsController: NSObject, FlutterPlatformView {
  private let state = NativeAdminAnnouncementsState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeAdminAnnouncementsView>
  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let ch = FlutterMethodChannel(name: "com.vtu.native_ios/admin_announcements_view_\(viewId)", binaryMessenger: messenger)
    self.channel = ch
    if let d = args as? [String: Any] { state.apply(d) }
    self.host = UIHostingController(rootView: NativeAdminAnnouncementsView(state: state, onAction: { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    }, onRefresh: {
      ch.invokeMethod("refresh", arguments: nil)
    }))
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeAdminAnnouncementsView: View {
  @ObservedObject var state: NativeAdminAnnouncementsState
  let onAction: (String, [String: Any]) -> Void
  let onRefresh: () -> Void

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack(alignment: .bottomTrailing) {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Announcements", isDark: state.isDark) { onAction("back", [:]) }

        ScrollView(.vertical, showsIndicators: false) {
          if !state.errorMessage.isEmpty {
            Text(state.errorMessage)
              .font(.system(size: 13, weight: .medium, design: .rounded))
              .foregroundColor(.red)
              .padding(16)
          }
          if state.loading && state.items.isEmpty {
            ProgressView().padding(.top, 90)
          } else if state.items.isEmpty {
            VStack(spacing: 10) {
              Image(systemName: "megaphone")
                .font(.system(size: 36, weight: .light))
                .foregroundColor(secondaryText.opacity(0.55))
              Text("No announcements yet")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(primaryText)
              Text("Tap + New to publish your first announcement.")
                .font(.system(size: 13.5, design: .rounded))
                .foregroundColor(secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 90)
          } else {
            LazyVStack(spacing: 12) {
              ForEach(Array(state.items.enumerated()), id: \.offset) { _, a in
                let id = (a["id"] as? Int) ?? 0
                let title = (a["title"] as? String) ?? "Untitled"
                let message = (a["message"] as? String) ?? ""
                let type = (a["type"] as? String) ?? "banner"
                let isActive = (a["isActive"] as? Bool) ?? false
                let dateLabel = (a["dateLabel"] as? String) ?? ""
                let updating = (a["updating"] as? Bool) ?? false

                VStack(alignment: .leading, spacing: 10) {
                  HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                      Text(title)
                        .font(.system(size: 15.5, weight: .bold, design: .rounded))
                        .foregroundColor(primaryText)
                      Text(type.uppercased())
                        .font(.system(size: 10.5, weight: .bold, design: .rounded))
                        .foregroundColor(state.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(state.accent.opacity(0.12))
                        .clipShape(Capsule())
                    }
                    Spacer()
                    if updating {
                      ProgressView().scaleEffect(0.85)
                    } else {
                      Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onAction("toggle", ["id": id, "current": isActive])
                      } label: {
                        Text(isActive ? "Active" : "Paused")
                          .font(.system(size: 11.5, weight: .bold, design: .rounded))
                          .foregroundColor(isActive ? Color(hexString: "#10B981") : secondaryText)
                          .padding(.horizontal, 10)
                          .padding(.vertical, 5)
                          .background((isActive ? Color(hexString: "#10B981") : secondaryText).opacity(0.13))
                          .clipShape(Capsule())
                      }
                      .buttonStyle(.plain)
                    }
                  }

                  if !message.isEmpty {
                    Text(message)
                      .font(.system(size: 13.5, design: .rounded))
                      .foregroundColor(secondaryText)
                      .lineLimit(3)
                  }

                  HStack {
                    if !dateLabel.isEmpty {
                      Text(dateLabel)
                        .font(.system(size: 11.5, design: .rounded))
                        .foregroundColor(secondaryText.opacity(0.75))
                    }
                    Spacer()
                    Button {
                      UIImpactFeedbackGenerator(style: .light).impactOccurred()
                      onAction("edit", ["id": id])
                    } label: {
                      Label("Edit", systemImage: "pencil")
                        .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                        .foregroundColor(state.accent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(state.accent.opacity(0.11))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(NativeSpringButtonStyle())
                  }
                }
                .padding(16)
                .background(cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
              }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 96)
          }
        }
        .refreshable {
          onRefresh()
          try? await Task.sleep(nanoseconds: 550_000_000)
        }
      }

      Button {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        onAction("create", [:])
      } label: {
        HStack(spacing: 6) {
          Image(systemName: "plus")
            .font(.system(size: 14, weight: .bold))
          Text("New")
            .font(.system(size: 15, weight: .bold, design: .rounded))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 20)
        .frame(height: 48)
        .background(state.accent)
        .clipShape(Capsule())
        .shadow(color: state.accent.opacity(0.32), radius: 12, y: 5)
      }
      .buttonStyle(NativeSpringButtonStyle())
      .padding(.trailing, 20)
      .padding(.bottom, 26)
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }
}

// MARK: - Native Admin Agents View

final class NativeAdminAgentsState: ObservableObject {
  @Published var isDark: Bool = false
  @Published var accent: Color = Color(hexString: "#0B4FD2")
  @Published var tab: Int = 0
  @Published var campaignsLoading: Bool = false
  @Published var agentsLoading: Bool = false
  @Published var campaignsError: String = ""
  @Published var agentsError: String = ""
  @Published var campaigns: [[String: Any]] = []
  @Published var agents: [[String: Any]] = []

  func apply(_ d: [String: Any]) {
    isDark = (d["isDark"] as? Bool) ?? isDark
    if let h = d["primaryHex"] as? String, !h.isEmpty { accent = Color(hexString: h) }
    if let t = d["tab"] as? Int { tab = t }
    if let cl = d["campaignsLoading"] as? Bool { campaignsLoading = cl }
    if let al = d["agentsLoading"] as? Bool { agentsLoading = al }
    if let ce = d["campaignsError"] as? String { campaignsError = ce }
    if let ae = d["agentsError"] as? String { agentsError = ae }
    if let list = d["campaigns"] as? [[String: Any]] { campaigns = list }
    if let list = d["agents"] as? [[String: Any]] { agents = list }
  }
}

final class NativeAdminAgentsFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeAdminAgentsController(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}

final class NativeAdminAgentsController: NSObject, FlutterPlatformView {
  private let state = NativeAdminAgentsState()
  private let channel: FlutterMethodChannel
  private let host: UIHostingController<NativeAdminAgentsView>
  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let ch = FlutterMethodChannel(name: "com.vtu.native_ios/admin_agents_view_\(viewId)", binaryMessenger: messenger)
    self.channel = ch
    if let d = args as? [String: Any] { state.apply(d) }
    self.host = UIHostingController(rootView: NativeAdminAgentsView(state: state, onAction: { name, extra in
      var p = extra; p["name"] = name; ch.invokeMethod("action", arguments: p)
    }, onRefresh: {
      ch.invokeMethod("refresh", arguments: nil)
    }))
    super.init()
    host.view.frame = frame; host.view.backgroundColor = .clear; host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let d = call.arguments as? [String: Any] {
        DispatchQueue.main.async { withAnimation(.easeInOut(duration: 0.2)) { self?.state.apply(d) }; result(true) }
      } else { result(FlutterMethodNotImplemented) }
    }
  }
  func view() -> UIView { host.view }
}

struct NativeAdminAgentsView: View {
  @ObservedObject var state: NativeAdminAgentsState
  let onAction: (String, [String: Any]) -> Void
  let onRefresh: () -> Void

  @State private var searchQuery = ""

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#172033") : Color.white }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.045) }
  private var primaryText: Color { state.isDark ? .white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }

  var body: some View {
    ZStack(alignment: .bottomTrailing) {
      bgColor.ignoresSafeArea()
      VStack(spacing: 0) {
        NativeSubpageHeader(title: "Manage Agents", isDark: state.isDark) { onAction("back", [:]) }

        Picker("Section", selection: Binding(
          get: { state.tab },
          set: { onAction("tab", ["tab": $0]) }
        )) {
          Text("Campaigns").tag(0)
          Text("Agents").tag(1)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)

        if state.tab == 1 {
          HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
              .foregroundColor(secondaryText)
            TextField("Search agents by name or email...", text: $searchQuery)
              .textInputAutocapitalization(.never)
              .autocorrectionDisabled()
              .font(.system(size: 14.5, design: .rounded))
              .foregroundColor(primaryText)
              .onSubmit { onAction("search", ["query": searchQuery]) }
            if !searchQuery.isEmpty {
              Button {
                searchQuery = ""
                onAction("search", ["query": ""])
              } label: {
                Image(systemName: "xmark.circle.fill").foregroundColor(secondaryText)
              }
            }
          }
          .padding(.horizontal, 14)
          .frame(height: 42)
          .background(cardBg)
          .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
          .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(subtleStroke, lineWidth: 1))
          .padding(.horizontal, 16)
          .padding(.bottom, 10)
        }

        ScrollView(.vertical, showsIndicators: false) {
          if state.tab == 0 {
            campaignsSection
          } else {
            agentsSection
          }
        }
        .refreshable {
          onRefresh()
          try? await Task.sleep(nanoseconds: 550_000_000)
        }
      }

      if state.tab == 0 {
        Button {
          UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          onAction("createCampaign", [:])
        } label: {
          HStack(spacing: 6) {
            Image(systemName: "plus").font(.system(size: 14, weight: .bold))
            Text("Campaign").font(.system(size: 15, weight: .bold, design: .rounded))
          }
          .foregroundColor(.white)
          .padding(.horizontal, 20)
          .frame(height: 48)
          .background(state.accent)
          .clipShape(Capsule())
          .shadow(color: state.accent.opacity(0.32), radius: 12, y: 5)
        }
        .buttonStyle(NativeSpringButtonStyle())
        .padding(.trailing, 20)
        .padding(.bottom, 26)
      }
    }
    .preferredColorScheme(state.isDark ? .dark : .light)
  }

  @ViewBuilder
  private var campaignsSection: some View {
    if !state.campaignsError.isEmpty {
      Text(state.campaignsError).font(.system(size: 13)).foregroundColor(.red).padding(16)
    }
    if state.campaignsLoading && state.campaigns.isEmpty {
      ProgressView().padding(.top, 90)
    } else if state.campaigns.isEmpty {
      Text("No campaigns yet.")
        .font(.system(size: 15, design: .rounded))
        .foregroundColor(secondaryText)
        .padding(.top, 80)
    } else {
      LazyVStack(spacing: 12) {
        ForEach(Array(state.campaigns.enumerated()), id: \.offset) { _, c in
          let id = (c["id"] as? Int) ?? 0
          let title = (c["title"] as? String) ?? "Campaign"
          let metric = (c["targetLabel"] as? String) ?? ""
          let reward = (c["rewardLabel"] as? String) ?? ""
          let isActive = (c["isActive"] as? Bool) ?? false

          VStack(alignment: .leading, spacing: 10) {
            HStack {
              Text(title)
                .font(.system(size: 15.5, weight: .bold, design: .rounded))
                .foregroundColor(primaryText)
              Spacer()
              Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                onAction("toggleCampaign", ["id": id])
              } label: {
                Text(isActive ? "Active" : "Paused")
                  .font(.system(size: 11.5, weight: .bold, design: .rounded))
                  .foregroundColor(isActive ? Color(hexString: "#10B981") : secondaryText)
                  .padding(.horizontal, 10)
                  .padding(.vertical, 5)
                  .background((isActive ? Color(hexString: "#10B981") : secondaryText).opacity(0.13))
                  .clipShape(Capsule())
              }
              .buttonStyle(.plain)
            }

            HStack(spacing: 10) {
              Text("Target: \(metric)")
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(secondaryText)
              Text("•")
                .foregroundColor(secondaryText.opacity(0.5))
              Text("Reward: \(reward)")
                .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                .foregroundColor(state.accent)
            }

            HStack(spacing: 8) {
              Spacer()
              Button {
                onAction("editCampaign", ["id": id])
              } label: {
                Label("Edit", systemImage: "pencil")
                  .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                  .foregroundColor(state.accent)
                  .padding(.horizontal, 12)
                  .padding(.vertical, 6)
                  .background(state.accent.opacity(0.11))
                  .clipShape(Capsule())
              }
              Button {
                onAction("deleteCampaign", ["id": id])
              } label: {
                Label("Delete", systemImage: "trash")
                  .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                  .foregroundColor(.red)
                  .padding(.horizontal, 12)
                  .padding(.vertical, 6)
                  .background(Color.red.opacity(0.1))
                  .clipShape(Capsule())
              }
            }
          }
          .padding(16)
          .background(cardBg)
          .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
          .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
        }
      }
      .padding(.horizontal, 16)
      .padding(.bottom, 96)
    }
  }

  @ViewBuilder
  private var agentsSection: some View {
    if !state.agentsError.isEmpty {
      Text(state.agentsError).font(.system(size: 13)).foregroundColor(.red).padding(16)
    }
    if state.agentsLoading && state.agents.isEmpty {
      ProgressView().padding(.top, 90)
    } else if state.agents.isEmpty {
      Text("No agents found.")
        .font(.system(size: 15, design: .rounded))
        .foregroundColor(secondaryText)
        .padding(.top, 80)
    } else {
      LazyVStack(spacing: 12) {
        ForEach(Array(state.agents.enumerated()), id: \.offset) { _, a in
          let id = (a["id"] as? Int) ?? 0
          let name = (a["name"] as? String) ?? "Agent"
          let email = (a["email"] as? String) ?? ""
          let statsLabel = (a["statsLabel"] as? String) ?? ""

          VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
              Text(name)
                .font(.system(size: 15.5, weight: .bold, design: .rounded))
                .foregroundColor(primaryText)
              Text(email)
                .font(.system(size: 12.5, design: .rounded))
                .foregroundColor(secondaryText)
            }

            Text(statsLabel)
              .font(.system(size: 12.5, weight: .medium, design: .rounded))
              .foregroundColor(state.accent)

            HStack(spacing: 8) {
              agentPill("Override", icon: "slider.horizontal.3") { onAction("overrideAgent", ["id": id]) }
              agentPill("Reward", icon: "gift.fill") { onAction("rewardAgent", ["id": id]) }
              agentPill("History", icon: "clock") { onAction("historyAgent", ["id": id]) }
            }
          }
          .padding(16)
          .background(cardBg)
          .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
          .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))
        }
      }
      .padding(.horizontal, 16)
      .padding(.bottom, 32)
    }
  }

  private func agentPill(_ label: String, icon: String, action: @escaping () -> Void) -> some View {
    Button {
      UIImpactFeedbackGenerator(style: .light).impactOccurred()
      action()
    } label: {
      Label(label, systemImage: icon)
        .font(.system(size: 12, weight: .semibold, design: .rounded))
        .foregroundColor(primaryText)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(state.isDark ? Color.white.opacity(0.08) : Color(hexString: "#F1F5F9"))
        .clipShape(Capsule())
    }
    .buttonStyle(NativeSpringButtonStyle())
  }
}

// MARK: - Native Pay with OPay (Paystack Channel)

struct NativeOpayLogoMark: View {
  var ringSize: CGFloat = 20
  var textColor: Color? = nil

  private let opayGreen = Color(hexString: "#00C48C")
  private let opayNavy = Color(hexString: "#0E1B3A")

  var body: some View {
    HStack(spacing: 3) {
      ZStack(alignment: .leading) {
        Circle()
          .trim(from: 0.07, to: 0.93)
          .stroke(opayGreen, style: StrokeStyle(lineWidth: ringSize * 0.22, lineCap: .round))
          .rotationEffect(.degrees(180))
          .frame(width: ringSize, height: ringSize)

        RoundedRectangle(cornerRadius: 2)
          .fill(opayNavy)
          .frame(width: ringSize * 0.34, height: ringSize * 0.17)
          .offset(x: -1)
      }
      if let textColor = textColor {
        Text("Pay")
          .font(.system(size: ringSize * 0.85, weight: .heavy, design: .rounded))
          .foregroundColor(textColor)
      }
    }
  }
}

final class NativeOpayFundState: ObservableObject {
  @Published var primaryHex: String = "#1E64F8"
  @Published var isDark: Bool = false
  @Published var amount: String = ""
  @Published var stage: String = "input"
  @Published var checkoutUrl: String = ""
  @Published var callbackUrl: String = "https://meledata.ng/payment/callback"
  @Published var errorMessage: String = ""
  @Published var creditedAmount: String = ""

  var accent: Color { Color(hexString: primaryHex) }

  func apply(_ dict: [String: Any]) {
    if let v = dict["primaryHex"] as? String, !v.isEmpty { primaryHex = v }
    if let v = dict["isDark"] as? Bool { isDark = v }
    if let v = dict["amount"] as? String, v != amount { amount = v }
    if let v = dict["stage"] as? String { stage = v }
    if let v = dict["checkoutUrl"] as? String { checkoutUrl = v }
    if let v = dict["callbackUrl"] as? String, !v.isEmpty { callbackUrl = v }
    if let v = dict["errorMessage"] as? String { errorMessage = v }
    if let v = dict["creditedAmount"] as? String { creditedAmount = v }
  }
}

final class NativeOpayFundFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger; super.init() }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    NativeOpayFundPlatformView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }
}

final class NativeOpayFundPlatformView: NSObject, FlutterPlatformView {
  private let state = NativeOpayFundState()
  private let channel: FlutterMethodChannel
  private let hostingController: UIHostingController<NativeOpayFundView>

  init(frame: CGRect, viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    let ch = FlutterMethodChannel(name: "com.vtu.native_ios/opay_fund_view_\(viewId)", binaryMessenger: messenger)
    self.channel = ch
    let capturedState = state
    if let dict = args as? [String: Any] { capturedState.apply(dict) }
    let root = NativeOpayFundView(state: capturedState) { action, payload in
      ch.invokeMethod("action", arguments: ["name": action, "args": payload])
    }
    self.hostingController = UIHostingController(rootView: root)
    self.hostingController.view.backgroundColor = .clear
    super.init()
    ch.setMethodCallHandler { [weak self] call, result in
      if call.method == "updateData", let dict = call.arguments as? [String: Any] {
        DispatchQueue.main.async { self?.state.apply(dict) }
      }
      result(nil)
    }
  }
  func view() -> UIView { hostingController.view }
}

struct OpayCheckoutWebView: UIViewRepresentable {
  let urlString: String
  let callbackUrl: String
  let onCallbackReached: () -> Void
  @Binding var isLoading: Bool

  func makeCoordinator() -> Coordinator { Coordinator(self) }

  func makeUIView(context: Context) -> WKWebView {
    let config = WKWebViewConfiguration()
    let webView = WKWebView(frame: .zero, configuration: config)
    webView.navigationDelegate = context.coordinator
    if let url = URL(string: urlString) {
      webView.load(URLRequest(url: url))
    }
    return webView
  }

  func updateUIView(_ uiView: WKWebView, context: Context) {}

  final class Coordinator: NSObject, WKNavigationDelegate {
    let parent: OpayCheckoutWebView
    private var didTriggerCallback = false

    init(_ parent: OpayCheckoutWebView) {
      self.parent = parent
    }

    func webView(
      _ webView: WKWebView,
      decidePolicyFor navigationAction: WKNavigationAction,
      decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
      if let url = navigationAction.request.url {
        let abs = url.absoluteString
        if abs.hasPrefix(parent.callbackUrl) || abs.contains("/payment/callback") {
          if !didTriggerCallback {
            didTriggerCallback = true
            DispatchQueue.main.async { self.parent.onCallbackReached() }
          }
          decisionHandler(.cancel)
          return
        }
        if let scheme = url.scheme?.lowercased(), scheme != "http", scheme != "https" {
          UIApplication.shared.open(url)
          decisionHandler(.cancel)
          return
        }
      }
      decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
      DispatchQueue.main.async { self.parent.isLoading = true }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
      DispatchQueue.main.async { self.parent.isLoading = false }
    }
  }
}

struct NativeOpayFundView: View {
  @ObservedObject var state: NativeOpayFundState
  let onAction: (String, [String: Any]) -> Void
  @State private var localAmount: String = ""
  @State private var webLoading: Bool = true
  @State private var pulseProgress: Bool = false

  private let opayGreen = Color(hexString: "#00C48C")
  private let quickAmounts = ["500", "1000", "2000", "5000", "9999", "10000"]

  private var bgColor: Color { state.isDark ? Color(hexString: "#0B1120") : Color(hexString: "#F2F2F7") }
  private var cardBg: Color { state.isDark ? Color(hexString: "#151F32") : Color.white }
  private var primaryText: Color { state.isDark ? Color.white : Color(hexString: "#0F172A") }
  private var secondaryText: Color { state.isDark ? Color(hexString: "#94A3B8") : Color(hexString: "#64748B") }
  private var subtleStroke: Color { state.isDark ? Color.white.opacity(0.08) : Color(hexString: "#E2E8F0") }

  private var numericAmount: Double {
    Double(localAmount.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces)) ?? 0
  }

  private func formatNumber(_ value: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    return f.string(from: NSNumber(value: value)) ?? "\(value)"
  }

  var body: some View {
    ZStack {
      bgColor.ignoresSafeArea()

      if state.stage == "checkout", !state.checkoutUrl.isEmpty {
        ZStack(alignment: .topLeading) {
          OpayCheckoutWebView(
            urlString: state.checkoutUrl,
            callbackUrl: state.callbackUrl,
            onCallbackReached: { onAction("verifyCheckout", [:]) },
            isLoading: $webLoading
          )
          .ignoresSafeArea(edges: .bottom)

          if webLoading {
            ProgressView()
              .tint(opayGreen)
              .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
              .padding(.top, 16)
          }

          Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onAction("cancelCheckout", [:])
          } label: {
            Image(systemName: "xmark")
              .font(.system(size: 14, weight: .bold))
              .foregroundColor(.white)
              .frame(width: 36, height: 36)
              .background(Color.black.opacity(0.65))
              .clipShape(Circle())
          }
          .padding(.leading, 16)
          .padding(.top, 10)
        }
      } else if state.stage == "connecting" || state.stage == "verifying" {
        ZStack(alignment: .topLeading) {
          VStack(spacing: 16) {
            Spacer()
            ZStack {
              Circle()
                .fill(opayGreen.opacity(0.14))
                .frame(width: 86, height: 86)
                .overlay(Circle().stroke(opayGreen.opacity(0.35), lineWidth: 1.5))
              NativeOpayLogoMark(ringSize: 36)
            }
            Text(state.stage == "verifying" ? "Confirming Payment..." : "Connecting to OPay...")
              .font(.system(size: 20, weight: .bold, design: .rounded))
              .foregroundColor(primaryText)
            Text(
              state.stage == "verifying"
                ? "Hold on — we're verifying your OPay transfer."
                : "Hold on — we're setting up your payment."
            )
            .font(.system(size: 13.5, weight: .regular, design: .rounded))
            .foregroundColor(secondaryText)
            .multilineTextAlignment(.center)

            ZStack(alignment: .leading) {
              Capsule()
                .fill(subtleStroke)
                .frame(width: 180, height: 4)
              Capsule()
                .fill(state.accent)
                .frame(width: pulseProgress ? 140 : 48, height: 4)
                .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulseProgress)
            }
            .onAppear { pulseProgress = true }
            Spacer()
          }
          .frame(maxWidth: .infinity)
          .padding(.horizontal, 28)

          Button {
            onAction("back", [:])
          } label: {
            Image(systemName: "xmark")
              .font(.system(size: 14, weight: .bold))
              .foregroundColor(primaryText)
              .frame(width: 36, height: 36)
              .background(cardBg)
              .clipShape(Circle())
          }
          .padding(.leading, 16)
          .padding(.top, 10)
        }
      } else if state.stage == "success" {
        VStack(spacing: 16) {
          Spacer()
          ZStack {
            Circle()
              .fill(opayGreen.opacity(0.15))
              .frame(width: 78, height: 78)
            Image(systemName: "checkmark.circle.fill")
              .font(.system(size: 46))
              .foregroundColor(opayGreen)
          }
          Text("Wallet Funded!")
            .font(.system(size: 22, weight: .bold, design: .rounded))
            .foregroundColor(primaryText)
          Text("₦\(state.creditedAmount) has been added to your wallet via OPay.")
            .font(.system(size: 14, design: .rounded))
            .foregroundColor(secondaryText)
            .multilineTextAlignment(.center)

          Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            onAction("done", [:])
          } label: {
            Text("Done")
              .font(.system(size: 16, weight: .bold, design: .rounded))
              .foregroundColor(.white)
              .frame(maxWidth: .infinity)
              .frame(height: 52)
              .background(state.accent)
              .clipShape(Capsule())
          }
          .buttonStyle(NativeSpringButtonStyle())
          .padding(.top, 12)
          Spacer()
        }
        .padding(.horizontal, 24)
      } else {
        VStack(spacing: 0) {
          NativeSubpageHeader(title: "Fund Wallet", isDark: state.isDark) {
            onAction("back", [:])
          }

          ScrollView {
            VStack(spacing: 16) {
              VStack(alignment: .leading, spacing: 12) {
                HStack {
                  Text("Amount")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(secondaryText)
                  Spacer()
                  Text("No transaction fees")
                    .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                    .foregroundColor(opayGreen)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(opayGreen.opacity(0.14))
                    .clipShape(Capsule())
                }

                HStack(spacing: 6) {
                  Text("₦")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(secondaryText)
                  TextField("0", text: $localAmount)
                    .keyboardType(.numberPad)
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundColor(primaryText)
                    .onChange(of: localAmount) { val in
                      let filtered = val.filter { $0.isNumber }
                      if filtered != val { localAmount = filtered }
                      onAction("amountChanged", ["amount": filtered])
                    }
                }
              }
              .padding(18)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(subtleStroke, lineWidth: 1))

              LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3),
                spacing: 10
              ) {
                ForEach(quickAmounts, id: \.self) { amt in
                  let isSelected = localAmount == amt
                  Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    localAmount = amt
                    onAction("amountChanged", ["amount": amt])
                  } label: {
                    Text("₦\(formatNumber(Int(amt) ?? 0))")
                      .font(.system(size: 14, weight: .bold, design: .rounded))
                      .foregroundColor(isSelected ? state.accent : primaryText)
                      .frame(maxWidth: .infinity)
                      .frame(height: 46)
                      .background(isSelected ? state.accent.opacity(0.12) : cardBg)
                      .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                      .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                          .stroke(isSelected ? state.accent : subtleStroke, lineWidth: isSelected ? 1.6 : 1)
                      )
                  }
                  .buttonStyle(NativeSpringButtonStyle())
                }
              }

              HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                  .fill(state.isDark ? Color(hexString: "#0F172A") : Color(hexString: "#F1F5F9"))
                  .frame(width: 44, height: 44)
                  .overlay(NativeOpayLogoMark(ringSize: 22))

                VStack(alignment: .leading, spacing: 2) {
                  Text("Powered by OPay")
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
                    .foregroundColor(primaryText)
                  Text("Instant funding · No transaction fees")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundColor(secondaryText)
                }
                Spacer()
              }
              .padding(14)
              .background(cardBg)
              .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
              .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(subtleStroke, lineWidth: 1))

              if !state.errorMessage.isEmpty {
                Text(state.errorMessage)
                  .font(.system(size: 12.5, weight: .medium, design: .rounded))
                  .foregroundColor(.red)
                  .frame(maxWidth: .infinity, alignment: .leading)
                  .padding(.horizontal, 4)
              }

              let canSubmit = numericAmount >= 100
              Button {
                guard canSubmit else { return }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                onAction("submit", ["amount": localAmount])
              } label: {
                Text(canSubmit ? "Pay ₦\(formatNumber(Int(numericAmount))) with OPay" : "Enter an amount")
                  .font(.system(size: 15.5, weight: .bold, design: .rounded))
                  .foregroundColor(.white)
                  .frame(maxWidth: .infinity)
                  .frame(height: 52)
                  .background(canSubmit ? state.accent : state.accent.opacity(0.45))
                  .clipShape(Capsule())
              }
              .disabled(!canSubmit)
              .buttonStyle(NativeSpringButtonStyle())
              .padding(.top, 4)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
          }
        }
        .onAppear { localAmount = state.amount }
      }
    }
  }
}
