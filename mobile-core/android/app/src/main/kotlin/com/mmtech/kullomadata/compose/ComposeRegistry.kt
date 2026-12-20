package com.mmtech.kullomadata.compose

import io.flutter.embedding.engine.FlutterEngine

object ComposeRegistry {
    fun register(flutterEngine: FlutterEngine) {
        val registry = flutterEngine.platformViewsController.registry
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // Compose views are registered phase-by-phase here.
    }
}
