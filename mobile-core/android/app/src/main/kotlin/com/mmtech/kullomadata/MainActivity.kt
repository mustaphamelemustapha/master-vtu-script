package com.mmtech.kullomadata

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.ContentResolver
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import android.os.Bundle
import com.mmtech.kullomadata.compose.ComposeRegistry
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ComposeRegistry.register(flutterEngine)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager = getSystemService(NotificationManager::class.java)

            // 1. High Importance Channel (announcements, broadcasts, standard push alerts)
            val highImportanceChannel = NotificationChannel(
                "high_importance_channel",
                "Important Notifications",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "High priority notifications for transactions, announcements, and alerts"
                enableVibration(true)
                setShowBadge(true)
            }
            notificationManager.createNotificationChannel(highImportanceChannel)

            // 2. Custom Sound Channel (balance success, money in)
            val customSoundChannelId = "custom_sound_channel"
            val soundUri = Uri.parse(ContentResolver.SCHEME_ANDROID_RESOURCE + "://" + packageName + "/raw/balance_success")
            val audioAttributes = AudioAttributes.Builder()
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .build()
                
            val customChannel = NotificationChannel(
                customSoundChannelId,
                "Transaction Alerts",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Notifications with custom audio alerts"
                setSound(soundUri, audioAttributes)
                enableVibration(true)
                setShowBadge(true)
            }
            notificationManager.createNotificationChannel(customChannel)
        }
    }
}
