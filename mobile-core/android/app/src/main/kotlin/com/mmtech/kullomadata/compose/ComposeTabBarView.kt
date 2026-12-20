package com.mmtech.kullomadata.compose

import android.content.Context
import android.view.HapticFeedbackConstants
import android.view.View
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.ComposeView
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.ViewCompositionStrategy
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

private data class TabItem(val label: String, val icon: ImageVector)

class ComposeTabBarFactory(
    private val messenger: BinaryMessenger,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        @Suppress("UNCHECKED_CAST")
        val initial = (args as? Map<String, Any?>) ?: emptyMap()
        return ComposeTabBarPlatformView(context, messenger, viewId, initial)
    }
}

private class ComposeTabBarPlatformView(
    context: Context,
    messenger: BinaryMessenger,
    viewId: Int,
    initial: Map<String, Any?>,
) : PlatformView {
    private val state = mutableStateOf(initial)
    private val channel = MethodChannel(messenger, "com.vtu.native_android/tab_bar_$viewId")

    private val composeView = ComposeView(context).apply {
        setViewCompositionStrategy(ViewCompositionStrategy.DisposeOnDetachedFromWindow)
        setContent {
            val data by state
            val selected = (data["selectedIndex"] as? Number)?.toInt() ?: 0
            val isDark = data["isDark"] as? Boolean ?: false
            val accent = ComposeTokens.parseHex(data["primaryHex"] as? String)
            ComposeTabBarContent(
                selectedIndex = selected,
                isDark = isDark,
                accent = accent,
                onSelect = { idx -> channel.invokeMethod("selectTab", mapOf("index" to idx)) },
            )
        }
    }

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "updateTab") {
                @Suppress("UNCHECKED_CAST")
                state.value = (call.arguments as? Map<String, Any?>) ?: emptyMap()
                result.success(true)
            } else {
                result.notImplemented()
            }
        }
    }

    override fun getView(): View = composeView

    override fun dispose() {
        channel.setMethodCallHandler(null)
    }
}

@Composable
private fun ComposeTabBarContent(
    selectedIndex: Int,
    isDark: Boolean,
    accent: Color,
    onSelect: (Int) -> Unit,
) {
    val view = LocalView.current
    val tabs = remember {
        listOf(
            TabItem("Home", Icons.Rounded.Home),
            TabItem("Services", Icons.Rounded.GridView),
            TabItem("History", Icons.Rounded.ReceiptLong),
            TabItem("Profile", Icons.Rounded.Person),
        )
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .padding(horizontal = 16.dp, vertical = 2.dp),
        contentAlignment = Alignment.Center,
    ) {
        Surface(
            modifier = Modifier
                .fillMaxWidth()
                .height(60.dp),
            shape = CircleShape,
            color = if (isDark) Color(0xEB131D2E) else Color(0xEBFFFFFF),
            border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
            shadowElevation = 10.dp,
        ) {
            Row(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(horizontal = 8.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                tabs.forEachIndexed { idx, tab ->
                    val active = idx == selectedIndex
                    val scale by animateFloatAsState(
                        targetValue = if (active) 1.03f else 1f,
                        animationSpec = spring(dampingRatio = 0.72f, stiffness = 460f),
                        label = "tabScale",
                    )
                    val fg by animateColorAsState(
                        targetValue = if (active) accent else ComposeTokens.secondaryText(isDark),
                        label = "tabFg",
                    )
                    Box(
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxHeight()
                            .padding(vertical = 6.dp)
                            .scale(scale)
                            .clip(CircleShape)
                            .background(if (active) accent.copy(alpha = 0.12f) else Color.Transparent)
                            .clickable(
                                interactionSource = remember { MutableInteractionSource() },
                                indication = null,
                            ) {
                                view.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
                                onSelect(idx)
                            },
                        contentAlignment = Alignment.Center,
                    ) {
                        Column(
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.spacedBy(2.dp),
                        ) {
                            Icon(tab.icon, contentDescription = tab.label, tint = fg, modifier = Modifier.size(20.dp))
                            Text(
                                text = tab.label,
                                color = fg,
                                fontSize = 10.5.sp,
                                fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                            )
                        }
                    }
                }
            }
        }
    }
}
