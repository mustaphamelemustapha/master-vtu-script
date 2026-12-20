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
    }
}
