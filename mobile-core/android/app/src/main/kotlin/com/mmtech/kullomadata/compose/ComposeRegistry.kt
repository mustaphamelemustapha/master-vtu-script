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
    }
}
