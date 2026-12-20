package com.mmtech.kullomadata.compose

import io.flutter.embedding.engine.FlutterEngine

object ComposeRegistry {
    fun register(flutterEngine: FlutterEngine) {
        val registry = flutterEngine.platformViewsController.registry
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // Phase 2: Homepage, Floating Tab Bar, Services Hub
        registry.registerViewFactory(
            "com.vtu.native_android/home_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/home_view") { payload, onAction, onRefresh ->
                ComposeHomeScreen(payload = payload, onAction = onAction, onRefresh = onRefresh)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/tab_bar",
            ComposeTabBarFactory(messenger),
        )
        registry.registerViewFactory(
            "com.vtu.native_android/services_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/services_view") { payload, onAction, _ ->
                ComposeServicesScreen(payload = payload, onAction = onAction)
            },
        )

        // Phase 3: Purchase Flows (Data, Airtime, Electricity, Cable, Transfer, Exam)
        registry.registerViewFactory(
            "com.vtu.native_android/data_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/data_view") { payload, onAction, onRefresh ->
                ComposeDataScreen(payload = payload, onAction = onAction, onRefresh = onRefresh)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/airtime_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/airtime_view") { payload, onAction, _ ->
                ComposeAirtimeScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/electricity_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/electricity_view") { payload, onAction, _ ->
                ComposeElectricityScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/cable_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/cable_view") { payload, onAction, _ ->
                ComposeCableScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/transfer_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/transfer_view") { payload, onAction, _ ->
                ComposeTransferScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/exam_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/exam_view") { payload, onAction, _ ->
                ComposeExamScreen(payload = payload, onAction = onAction)
            },
        )

        // Phase 4: History, Senior Men Board, Notifications, Promos
        registry.registerViewFactory(
            "com.vtu.native_android/history_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/history_view") { payload, onAction, onRefresh ->
                ComposeHistoryScreen(payload = payload, onAction = onAction, onRefresh = onRefresh)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/leaderboard_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/leaderboard_view") { payload, onAction, onRefresh ->
                ComposeLeaderboardScreen(payload = payload, onAction = onAction, onRefresh = onRefresh)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/notifications_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/notifications_view") { payload, onAction, onRefresh ->
                ComposeNotificationsScreen(payload = payload, onAction = onAction, onRefresh = onRefresh)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/promos_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/promos_view") { payload, onAction, onRefresh ->
                ComposePromosScreen(payload = payload, onAction = onAction, onRefresh = onRefresh)
            },
        )

        // Phase 5: Profile, Sub-pages, Auth/PIN, Admin Screens
        registry.registerViewFactory(
            "com.vtu.native_android/profile_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/profile_view") { payload, onAction, _ ->
                ComposeProfileScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/agent_dashboard_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/agent_dashboard_view") { payload, onAction, _ ->
                ComposeAgentDashboardScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/personal_info_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/personal_info_view") { payload, onAction, _ ->
                ComposePersonalInfoScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/lockscreen_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/lockscreen_view") { payload, onAction, _ ->
                ComposeLockscreenScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/security_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/security_view") { payload, onAction, _ ->
                ComposeSecurityScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/about_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/about_view") { payload, onAction, _ ->
                ComposeAboutScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/referral_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/referral_view") { payload, onAction, _ ->
                ComposeReferralScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/change_pin_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/change_pin_view") { payload, onAction, _ ->
                ComposeChangePinScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/change_password_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/change_password_view") { payload, onAction, _ ->
                ComposeChangePasswordScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/forgot_password_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/forgot_password_view") { payload, onAction, _ ->
                ComposeForgotPasswordScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/set_pin_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/set_pin_view") { payload, onAction, _ ->
                ComposeSetPinScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/admin_promo_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/admin_promo_view") { payload, onAction, _ ->
                ComposeAdminPromoScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/admin_announcements_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/admin_announcements_view") { payload, onAction, onRefresh ->
                ComposeAdminAnnouncementsScreen(payload = payload, onAction = onAction, onRefresh = onRefresh)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/admin_agents_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/admin_agents_view") { payload, onAction, onRefresh ->
                ComposeAdminAgentsScreen(payload = payload, onAction = onAction, onRefresh = onRefresh)
            },
        )

        // Onboarding, Welcome, Password Login, Signup Wizard & App Lock
        registry.registerViewFactory(
            "com.vtu.native_android/onboarding_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/onboarding_view") { payload, onAction, _ ->
                ComposeOnboardingScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/welcome_phone_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/welcome_phone_view") { payload, onAction, _ ->
                ComposeWelcomePhoneScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/password_login_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/password_login_view") { payload, onAction, _ ->
                ComposePasswordLoginScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/signup_wizard_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/signup_wizard_view") { payload, onAction, _ ->
                ComposeSignupWizardScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/app_lock_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/app_lock_view") { payload, onAction, _ ->
                ComposeAppLockScreen(payload = payload, onAction = onAction)
            },
        )
        registry.registerViewFactory(
            "com.vtu.native_android/opay_fund_view",
            ComposeSubpageFactory(messenger, "com.vtu.native_android/opay_fund_view") { payload, onAction, _ ->
                ComposeOpayFundScreen(payload = payload, onAction = onAction)
            },
        )
    }
}
