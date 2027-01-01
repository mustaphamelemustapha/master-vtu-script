package com.mmtech.kullomadata.compose

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.view.HapticFeedbackConstants
import android.view.View
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.ConcurrentHashMap
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.KeyboardArrowLeft
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.ComposeView
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.ViewCompositionStrategy
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

object ComposeTokens {
    fun bg(isDark: Boolean) = if (isDark) Color(0xFF0B1120) else Color(0xFFF2F2F7)
    fun card(isDark: Boolean) = if (isDark) Color(0xFF172033) else Color.White
    fun stroke(isDark: Boolean) = if (isDark) Color.White.copy(alpha = 0.08f) else Color(0xFFE2E8F0)
    fun primaryText(isDark: Boolean) = if (isDark) Color.White else Color(0xFF0F172A)
    fun secondaryText(isDark: Boolean) = if (isDark) Color(0xFF94A3B8) else Color(0xFF64748B)
    val emerald = Color(0xFF10B981)
    val danger = Color(0xFFEF4444)

    fun parseHex(hex: String?, fallback: Color = Color(0xFF0B4FD2)): Color {
        val raw = (hex ?: "").trim().removePrefix("#")
        if (raw.length != 6 && raw.length != 8) return fallback
        return try {
            val value = raw.toLong(16)
            if (raw.length == 6) Color(0xFF000000L or value) else Color(value)
        } catch (_: Throwable) {
            fallback
        }
    }

    private val remoteImageCache = ConcurrentHashMap<String, ImageBitmap>()

    fun loadFlutterAsset(context: Context, assetPath: String): ImageBitmap? {
        if (assetPath.isBlank()) return null
        return try {
            val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(assetPath)
            context.assets.open(key).use { stream ->
                val bmp: Bitmap? = BitmapFactory.decodeStream(stream)
                bmp?.asImageBitmap()
            }
        } catch (_: Throwable) {
            null
        }
    }

    suspend fun fetchRemoteBitmap(urlString: String): ImageBitmap? {
        val clean = urlString.trim()
        if (clean.isEmpty()) return null
        remoteImageCache[clean]?.let { return it }
        return withContext(Dispatchers.IO) {
            try {
                val conn = (URL(clean).openConnection() as HttpURLConnection).apply {
                    connectTimeout = 8000
                    readTimeout = 8000
                    instanceFollowRedirects = true
                }
                conn.inputStream.use { stream ->
                    val bmp = BitmapFactory.decodeStream(stream)?.asImageBitmap()
                    if (bmp != null) remoteImageCache[clean] = bmp
                    bmp
                }
            } catch (_: Throwable) {
                null
            }
        }
    }
}

@Composable
fun rememberRemoteImageBitmap(url: String): ImageBitmap? {
    var bmp by remember(url) { mutableStateOf<ImageBitmap?>(null) }
    LaunchedEffect(url) {
        bmp = ComposeTokens.fetchRemoteBitmap(url)
    }
    return bmp
}

@Composable
fun SpringPressable(
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    content: @Composable () -> Unit,
) {
    val view = LocalView.current
    val interactionSource = remember { MutableInteractionSource() }
    val pressed by interactionSource.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed && enabled) 0.97f else 1f,
        animationSpec = spring(dampingRatio = 0.72f, stiffness = 480f),
        label = "springPress",
    )
    Box(
        modifier = modifier
            .scale(scale)
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                enabled = enabled,
                onClick = {
                    view.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
                    onClick()
                },
            ),
    ) {
        content()
    }
}

@Composable
fun CalmCard(
    isDark: Boolean,
    modifier: Modifier = Modifier,
    cornerRadius: Dp = 20.dp,
    borderColor: Color? = null,
    content: @Composable ColumnScope.() -> Unit,
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(cornerRadius),
        color = ComposeTokens.card(isDark),
        border = BorderStroke(1.dp, borderColor ?: ComposeTokens.stroke(isDark)),
        shadowElevation = 0.dp,
    ) {
        Column(content = content)
    }
}

@Composable
fun ComposeSubpageHeader(
    title: String,
    isDark: Boolean,
    onBack: () -> Unit,
    subtitle: String = "",
    trailing: (@Composable () -> Unit)? = null,
) {
    val view = LocalView.current
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .statusBarsPadding()
            .padding(horizontal = 16.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Surface(
            modifier = Modifier
                .size(38.dp)
                .clip(CircleShape)
                .clickable {
                    view.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
                    onBack()
                },
            shape = CircleShape,
            color = ComposeTokens.card(isDark),
            border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
        ) {
            Box(contentAlignment = Alignment.Center) {
                Icon(
                    imageVector = Icons.AutoMirrored.Rounded.KeyboardArrowLeft,
                    contentDescription = "Back",
                    tint = ComposeTokens.primaryText(isDark),
                    modifier = Modifier.size(22.dp),
                )
            }
        }

        Column(
            modifier = Modifier.weight(1f),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Text(
                text = title,
                color = ComposeTokens.primaryText(isDark),
                fontSize = 17.5.sp,
                fontWeight = FontWeight.Bold,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            if (subtitle.isNotEmpty()) {
                Text(
                    text = subtitle,
                    color = ComposeTokens.secondaryText(isDark),
                    fontSize = 11.5.sp,
                    fontWeight = FontWeight.Medium,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
            }
        }

        if (trailing != null) {
            trailing()
        } else {
            Spacer(modifier = Modifier.size(38.dp))
        }
    }
}

@Composable
fun PrimaryCapsuleButton(
    label: String,
    accent: Color,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    loading: Boolean = false,
    enabled: Boolean = true,
) {
    SpringPressable(
        onClick = onClick,
        enabled = enabled && !loading,
        modifier = modifier
            .fillMaxWidth()
            .height(52.dp)
            .clip(CircleShape)
            .background(if (enabled) accent else accent.copy(alpha = 0.45f)),
    ) {
        Box(
            modifier = Modifier.fillMaxSize(),
            contentAlignment = Alignment.Center,
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                if (loading) {
                    CircularProgressIndicator(
                        modifier = Modifier.size(18.dp),
                        color = Color.White,
                        strokeWidth = 2.dp,
                    )
                }
                Text(
                    text = label,
                    color = Color.White,
                    fontSize = 16.sp,
                    fontWeight = FontWeight.Bold,
                )
            }
        }
    }
}

class ComposeSubpageFactory(
    private val messenger: BinaryMessenger,
    private val viewType: String,
    private val content: @Composable (
        payload: Map<String, Any?>,
        onAction: (String, Map<String, Any?>) -> Unit,
        onRefresh: () -> Unit,
    ) -> Unit,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        @Suppress("UNCHECKED_CAST")
        val initial = (args as? Map<String, Any?>) ?: emptyMap()
        return ComposeSubpagePlatformView(context, messenger, viewType, viewId, initial, content)
    }
}

private class ComposeSubpagePlatformView(
    context: Context,
    messenger: BinaryMessenger,
    viewType: String,
    viewId: Int,
    initialPayload: Map<String, Any?>,
    private val content: @Composable (
        payload: Map<String, Any?>,
        onAction: (String, Map<String, Any?>) -> Unit,
        onRefresh: () -> Unit,
    ) -> Unit,
) : PlatformView {
    private val payloadState = mutableStateOf(initialPayload)
    private val channel = MethodChannel(messenger, "${viewType}_$viewId")
    private val composeView = ComposeView(context).apply {
        setViewCompositionStrategy(ViewCompositionStrategy.DisposeOnDetachedFromWindow)
        setContent {
            val payload by payloadState
            content(
                payload,
                { name, extra ->
                    val args = extra.toMutableMap()
                    args["action"] = name
                    if (!args.containsKey("name")) {
                        args["name"] = name
                    }
                    channel.invokeMethod("action", args)
                },
                {
                    channel.invokeMethod("refresh", null)
                },
            )
        }
    }

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "updateData") {
                @Suppress("UNCHECKED_CAST")
                val data = (call.arguments as? Map<String, Any?>) ?: emptyMap()
                payloadState.value = data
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
