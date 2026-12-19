import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'state/session.dart';
import 'state/theme_controller.dart';
import 'theme/app_theme.dart';
import 'config.dart';
import 'screens/reset_pin_screen.dart';
import 'screens/shell_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/force_update_screen.dart';
import 'screens/maintenance_screen.dart';
import 'screens/security_preference_screen.dart';
import 'screens/app_lock_screen.dart';
import 'screens/auth_password_screen.dart';
import 'screens/set_pin_screen.dart';
import 'screens/signup_wizard_screen.dart';
import 'services/push_notification_service.dart';
import 'services/biometric_service.dart';
import 'services/config_service.dart';

class AxisVTUApp extends StatelessWidget {
  const AxisVTUApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionController()..bootstrap()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
      ],
      child: Builder(
        builder: (context) {
          final mode = context.watch<ThemeController>().mode;
          return MaterialApp(
            navigatorKey: PushNotificationService.navigatorKey,
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
            ),
            themeMode: mode,
            builder: (context, child) {
              final media = MediaQuery.of(context);
              // Use textScaleFactor for better compatibility
              final scale = media.textScaleFactor.clamp(0.95, 1.12);
              
              final session = context.watch<SessionController>();
              Widget content = child ?? const SizedBox.shrink();
              
              if (session.isBootstrapped && session.isAuthenticated && session.isLocked) {
                content = Stack(
                  children: [
                    content,
                    const Positioned.fill(child: AppLockScreen()),
                  ],
                );
              }
              
              return MediaQuery(
                data: media.copyWith(textScaleFactor: scale),
                child: content,
              );
            },
            routes: {
              '/splash': (_) => const SplashScreen(),
              WelcomeScreen.route: (_) => const WelcomeScreen(),
              '/register': (_) => const WelcomeScreen(),
              ShellScreen.route: (_) => const ShellScreen(),
              SecurityPreferenceScreen.route: (_) => const SecurityPreferenceScreen(),
              AuthPasswordScreen.route: (_) => const AuthPasswordScreen(identifier: ''),
              SetPinScreen.route: (_) => const SetPinScreen(),
              SignupWizardScreen.route: (_) => const SignupWizardScreen(phone: ''),
            },
            home: const AppEntryGate(),
          );
        },
      ),
    );
  }
}

class AppEntryGate extends StatefulWidget {
  const AppEntryGate({super.key});

  @override
  State<AppEntryGate> createState() => _AppEntryGateState();
}

class _AppEntryGateState extends State<AppEntryGate> with WidgetsBindingObserver {
  bool _splashDone = false;
  bool _onboardingDone = false;
  bool _onboardingLoaded = false;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _splashTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() => _splashDone = true);
    });
    _loadInitialState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _splashTimer?.cancel();
    super.dispose();
  }

  DateTime? _pausedAt;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If native biometric prompt is active, ignore lifecycle events because
    // Android/iOS system dialogs cause inactive/paused events.
    if (BiometricService.isAuthenticating) {
      return;
    }

    final session = context.read<SessionController>();
    if (state == AppLifecycleState.resumed) {
      // Refresh remote feature flags silently so admin toggles apply on resume
      ConfigService.fetchRemoteFeatures().then((remote) {
        if (remote != null && mounted) {
          AppConfig.setRemoteFeatures(remote);
          setState(() {});
        }
      });

      if (session.isAuthenticated) {
        session.refreshBalance();

        // If biometric auth just completed within the last 3 seconds, do NOT lock!
        final justUnlocked = BiometricService.lastSuccessfulAuthAt != null &&
            DateTime.now().difference(BiometricService.lastSuccessfulAuthAt!) < const Duration(seconds: 3);

        // Maximum security: whenever app security is on, user must authenticate on return
        if (!justUnlocked && session.securityPreference == 'max' && _pausedAt != null) {
          session.lock();
        }
        _pausedAt = null;
      }
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden || state == AppLifecycleState.inactive) {
      _pausedAt = DateTime.now();
      if (session.isAuthenticated && session.securityPreference == 'max') {
        session.lock();
      }
    }
  }

  Future<void> _loadInitialState() async {
    final prefs = await SharedPreferences.getInstance();
    final onboarding = prefs.getBool(OnboardingScreen.seenKey) ?? false;
    if (!mounted) return;
    setState(() {
      _onboardingDone = onboarding;
      _onboardingLoaded = true;
    });

    // Initialize push notifications & topics immediately on app launch
    try {
      final session = context.read<SessionController>();
      PushNotificationService.initialize(session);
    } catch (e) {
      debugPrint('[App] Failed to initialize push notifications: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final uri = Uri.base;
    final token = uri.queryParameters['token'];
    final flow =
        (uri.queryParameters['flow'] ?? uri.queryParameters['kind'] ?? '')
            .toLowerCase();
    final resetFlag = (uri.queryParameters['reset'] ?? '').toLowerCase();
    final path = uri.path.toLowerCase();
    if (token != null && token.isNotEmpty) {
      final isPinReset = flow == 'pin' ||
          resetFlag == '1' ||
          resetFlag == 'pin' ||
          path.contains('reset-pin') ||
          path.contains('pin/reset');

      if (isPinReset) {
        return ResetPinScreen(token: token);
      }
    }

    final session = context.watch<SessionController>();
    if (!session.isBootstrapped || !_splashDone || !_onboardingLoaded) {
      return const SplashScreen();
    }

    if (session.maintenanceMode) {
      return MaintenanceScreen(
        message: session.maintenanceMessage,
        supportPhone: session.supportPhone,
        supportWhatsApp: session.supportWhatsApp,
        onRetry: () => session.bootstrap(),
      );
    }

    if (session.updateRequired) {
      return ForceUpdateScreen(
        playStoreUrl: session.playStoreUrl,
        appStoreUrl: session.appStoreUrl,
        releaseNotes: session.releaseNotes,
      );
    }

    if (session.isAuthenticated) {
      if (BrandConfig.current.brand != AppBrand.mzData && !session.hasSecurityPreference) {
        return const SecurityPreferenceScreen();
      }
      return const ShellScreen();
    }

    if (!_onboardingDone) {
      return const OnboardingScreen();
    }
    if (session.lastUser != null) {
      final phone = (session.lastUser?['phone_number'] ??
              session.lastUser?['phone'] ??
              session.lastUser?['email'] ??
              '')
          .toString();
      if (phone.isNotEmpty) {
        return AuthPasswordScreen(
          identifier: phone,
          autoPromptBiometrics: true,
        );
      }
      return const WelcomeScreen();
    }
    return const WelcomeScreen();
  }
}

// Theme now lives in lib/theme/app_theme.dart
