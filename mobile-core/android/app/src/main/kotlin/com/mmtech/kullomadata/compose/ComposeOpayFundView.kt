package com.mmtech.kullomadata.compose

import android.annotation.SuppressLint
import android.content.Intent
import android.net.Uri
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.compose.animation.core.*
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.viewinterop.AndroidView
import java.text.NumberFormat
import java.util.Locale

private val OpayGreen = Color(0xFF00C48C)
private val OpayNavy = Color(0xFF0E1B3A)

@Composable
fun OpayLogoMark(modifier: Modifier = Modifier, size: Dp = 20.dp, textColor: Color? = null) {
    Row(
        modifier = modifier,
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(3.dp),
    ) {
        Canvas(modifier = Modifier.size(size)) {
            val strokeWidth = this.size.minDimension * 0.22f
            val inset = strokeWidth / 2f
            drawArc(
                color = OpayGreen,
                startAngle = 25f,
                sweepAngle = 310f,
                useCenter = false,
                topLeft = Offset(inset, inset),
                size = Size(this.size.width - strokeWidth, this.size.height - strokeWidth),
                style = Stroke(width = strokeWidth, cap = StrokeCap.Round),
            )
            // Left horizontal notch
            drawLine(
                color = OpayNavy,
                start = Offset(0f, this.size.height / 2f),
                end = Offset(this.size.width * 0.34f, this.size.height / 2f),
                strokeWidth = strokeWidth * 0.72f,
                cap = StrokeCap.Round,
            )
        }
        if (textColor != null) {
            Text(
                text = "Pay",
                color = textColor,
                fontSize = (size.value * 0.78f).sp,
                fontWeight = FontWeight.ExtraBold,
                letterSpacing = (-0.3).sp,
            )
        }
    }
}

@SuppressLint("SetJavaScriptEnabled")
@Composable
fun ComposeOpayFundScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val context = LocalContext.current
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val stage = (payload["stage"] as? String) ?: "input"
    val amountFromPayload = (payload["amount"] as? String) ?: ""
    val checkoutUrl = (payload["checkoutUrl"] as? String) ?: ""
    val callbackUrl = (payload["callbackUrl"] as? String) ?: "https://meledata.ng/payment/callback"
    val errorMessage = (payload["errorMessage"] as? String) ?: ""
    val creditedAmount = (payload["creditedAmount"] as? String) ?: ""

    var localAmount by remember(amountFromPayload) { mutableStateOf(amountFromPayload) }
    val numericAmount = localAmount.replace(",", "").trim().toDoubleOrNull() ?: 0.0

    val quickAmounts = remember { listOf("500", "1000", "2000", "5000", "9999", "10000") }

    if (stage == "checkout" && checkoutUrl.isNotEmpty()) {
        var callbackHandled by remember(checkoutUrl) { mutableStateOf(false) }
        var pageLoading by remember(checkoutUrl) { mutableStateOf(true) }

        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(if (isDark) Color(0xFF0B1120) else Color.White),
        ) {
            AndroidView(
                factory = { ctx ->
                    WebView(ctx).apply {
                        settings.javaScriptEnabled = true
                        settings.domStorageEnabled = true
                        settings.javaScriptCanOpenWindowsAutomatically = true
                        webViewClient = object : WebViewClient() {
                            override fun shouldOverrideUrlLoading(
                                view: WebView?,
                                request: WebResourceRequest?,
                            ): Boolean {
                                val url = request?.url?.toString() ?: return false
                                if (url.startsWith(callbackUrl) || url.contains("/payment/callback")) {
                                    if (!callbackHandled) {
                                        callbackHandled = true
                                        onAction("verifyCheckout", emptyMap())
                                    }
                                    return true
                                }
                                if (!url.startsWith("http://") && !url.startsWith("https://")) {
                                    try {
                                        ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                                    } catch (_: Exception) {
                                    }
                                    return true
                                }
                                return false
                            }

                            override fun onPageFinished(view: WebView?, url: String?) {
                                pageLoading = false
                                if (url != null && (url.startsWith(callbackUrl) || url.contains("/payment/callback"))) {
                                    if (!callbackHandled) {
                                        callbackHandled = true
                                        onAction("verifyCheckout", emptyMap())
                                    }
                                }
                            }
                        }
                        loadUrl(checkoutUrl)
                    }
                },
                modifier = Modifier.fillMaxSize(),
            )

            if (pageLoading) {
                LinearProgressIndicator(
                    color = OpayGreen,
                    trackColor = OpayGreen.copy(alpha = 0.2f),
                    modifier = Modifier
                        .align(Alignment.TopCenter)
                        .fillMaxWidth()
                        .height(3.dp),
                )
            }

            Surface(
                shape = CircleShape,
                color = Color(0xFF1E293B).copy(alpha = 0.78f),
                modifier = Modifier
                    .align(Alignment.TopStart)
                    .padding(14.dp)
                    .size(38.dp)
                    .clip(CircleShape)
                    .clickable { onAction("cancelCheckout", emptyMap()) },
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = Icons.Rounded.Close,
                        contentDescription = "Close checkout",
                        tint = Color.White,
                        modifier = Modifier.size(20.dp),
                    )
                }
            }
        }
        return
    }

    if (stage == "connecting" || stage == "verifying") {
        val transition = rememberInfiniteTransition(label = "opay_pulse")
        val progress by transition.animateFloat(
            initialValue = 0.15f,
            targetValue = 0.85f,
            animationSpec = infiniteRepeatable(
                animation = tween(1100, easing = FastOutSlowInEasing),
                repeatMode = RepeatMode.Reverse,
            ),
            label = "progress",
        )

        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(ComposeTokens.bg(isDark)),
        ) {
            Surface(
                shape = CircleShape,
                color = ComposeTokens.card(isDark),
                shadowElevation = 2.dp,
                modifier = Modifier
                    .align(Alignment.TopStart)
                    .padding(16.dp)
                    .size(38.dp)
                    .clip(CircleShape)
                    .clickable { onAction("back", emptyMap()) },
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = Icons.Rounded.Close,
                        contentDescription = "Cancel",
                        tint = ComposeTokens.primaryText(isDark),
                        modifier = Modifier.size(19.dp),
                    )
                }
            }

            Column(
                modifier = Modifier
                    .align(Alignment.Center)
                    .padding(horizontal = 32.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(16.dp),
            ) {
                Surface(
                    shape = CircleShape,
                    color = OpayGreen.copy(alpha = 0.14f),
                    border = BorderStroke(1.5.dp, OpayGreen.copy(alpha = 0.35f)),
                    modifier = Modifier.size(84.dp),
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        OpayLogoMark(size = 36.dp)
                    }
                }
                Text(
                    text = if (stage == "verifying") "Confirming Payment..." else "Connecting to OPay...",
                    color = ComposeTokens.primaryText(isDark),
                    fontSize = 20.sp,
                    fontWeight = FontWeight.Bold,
                )
                Text(
                    text = if (stage == "verifying")
                        "Hold on — we're verifying your OPay transfer."
                    else
                        "Hold on — we're setting up your payment.",
                    color = ComposeTokens.secondaryText(isDark),
                    fontSize = 13.5.sp,
                    textAlign = TextAlign.Center,
                )
                Box(
                    modifier = Modifier
                        .width(180.dp)
                        .height(4.dp)
                        .clip(CircleShape)
                        .background(ComposeTokens.stroke(isDark)),
                ) {
                    Box(
                        modifier = Modifier
                            .fillMaxHeight()
                            .fillMaxWidth(progress)
                            .clip(CircleShape)
                            .background(accent),
                    )
                }
            }
        }
        return
    }

    if (stage == "success") {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(ComposeTokens.bg(isDark))
                .padding(24.dp),
        ) {
            Column(
                modifier = Modifier.align(Alignment.Center),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(14.dp),
            ) {
                Surface(
                    shape = CircleShape,
                    color = OpayGreen.copy(alpha = 0.15f),
                    modifier = Modifier.size(76.dp),
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Icon(
                            imageVector = Icons.Rounded.CheckCircle,
                            contentDescription = null,
                            tint = OpayGreen,
                            modifier = Modifier.size(44.dp),
                        )
                    }
                }
                Text(
                    text = "Wallet Funded!",
                    color = ComposeTokens.primaryText(isDark),
                    fontSize = 22.sp,
                    fontWeight = FontWeight.Bold,
                )
                Text(
                    text = "₦$creditedAmount has been added to your wallet via OPay.",
                    color = ComposeTokens.secondaryText(isDark),
                    fontSize = 14.sp,
                    textAlign = TextAlign.Center,
                )
                Spacer(Modifier.height(10.dp))
                SpringPressable(
                    onClick = { onAction("done", emptyMap()) },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(52.dp)
                        .clip(CircleShape)
                        .background(accent),
                ) {
                    Box(contentAlignment = Alignment.Center, modifier = Modifier.fillMaxSize()) {
                        Text("Done", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 15.5.sp)
                    }
                }
            }
        }
        return
    }

    // Default stage: "input"
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        ComposeSubpageHeader(
            title = "Fund Wallet",
            isDark = isDark,
            onBack = { onAction("back", emptyMap()) },
        )

        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 18.dp, vertical = 12.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            CalmCard(isDark = isDark, modifier = Modifier.fillMaxWidth()) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(18.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Text(
                            text = "Amount",
                            color = ComposeTokens.secondaryText(isDark),
                            fontSize = 13.sp,
                            fontWeight = FontWeight.Medium,
                        )
                        Surface(
                            shape = CircleShape,
                            color = OpayGreen.copy(alpha = 0.14f),
                        ) {
                            Text(
                                text = "No transaction fees",
                                color = OpayGreen,
                                fontSize = 11.5.sp,
                                fontWeight = FontWeight.SemiBold,
                                modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
                            )
                        }
                    }

                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(6.dp),
                    ) {
                        Text(
                            text = "₦",
                            color = ComposeTokens.secondaryText(isDark),
                            fontSize = 32.sp,
                            fontWeight = FontWeight.Bold,
                        )
                        BasicTextField(
                            value = localAmount,
                            onValueChange = { raw ->
                                val filtered = raw.filter { it.isDigit() }
                                localAmount = filtered
                                onAction("amountChanged", mapOf("amount" to filtered))
                            },
                            singleLine = true,
                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                            textStyle = TextStyle(
                                color = ComposeTokens.primaryText(isDark),
                                fontSize = 34.sp,
                                fontWeight = FontWeight.ExtraBold,
                            ),
                            cursorBrush = SolidColor(accent),
                            decorationBox = { inner ->
                                if (localAmount.isEmpty()) {
                                    Text(
                                        text = "0",
                                        color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.4f),
                                        fontSize = 34.sp,
                                        fontWeight = FontWeight.ExtraBold,
                                    )
                                }
                                inner()
                            },
                            modifier = Modifier.fillMaxWidth(),
                        )
                    }
                }
            }

            // Quick amount 3x2 grid
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                quickAmounts.chunked(3).forEach { rowAmounts ->
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(10.dp),
                    ) {
                        rowAmounts.forEach { amt ->
                            val selected = localAmount == amt
                            val formatted = NumberFormat.getNumberInstance(Locale.US).format(amt.toInt())
                            SpringPressable(
                                onClick = {
                                    localAmount = amt
                                    onAction("amountChanged", mapOf("amount" to amt))
                                },
                                modifier = Modifier.weight(1f),
                            ) {
                                Surface(
                                    shape = RoundedCornerShape(14.dp),
                                    color = if (selected) accent.copy(alpha = 0.12f) else ComposeTokens.card(isDark),
                                    border = BorderStroke(
                                        width = if (selected) 1.6.dp else 1.dp,
                                        color = if (selected) accent else ComposeTokens.stroke(isDark),
                                    ),
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .height(46.dp),
                                ) {
                                    Box(contentAlignment = Alignment.Center) {
                                        Text(
                                            text = "₦$formatted",
                                            color = if (selected) accent else ComposeTokens.primaryText(isDark),
                                            fontSize = 14.sp,
                                            fontWeight = FontWeight.Bold,
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Powered by OPay card
            CalmCard(isDark = isDark, modifier = Modifier.fillMaxWidth()) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    Surface(
                        shape = RoundedCornerShape(12.dp),
                        color = if (isDark) Color(0xFF0F172A) else Color(0xFFF1F5F9),
                        modifier = Modifier.size(44.dp),
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            OpayLogoMark(size = 22.dp)
                        }
                    }
                    Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Text(
                            text = "Powered by OPay",
                            color = ComposeTokens.primaryText(isDark),
                            fontSize = 14.5.sp,
                            fontWeight = FontWeight.Bold,
                        )
                        Text(
                            text = "Instant funding · No transaction fees",
                            color = ComposeTokens.secondaryText(isDark),
                            fontSize = 12.sp,
                        )
                    }
                }
            }

            if (errorMessage.isNotEmpty()) {
                Text(
                    text = errorMessage,
                    color = ComposeTokens.danger,
                    fontSize = 12.5.sp,
                    fontWeight = FontWeight.Medium,
                    modifier = Modifier.padding(horizontal = 4.dp),
                )
            }

            Spacer(Modifier.height(4.dp))

            val canSubmit = numericAmount >= 100
            val formattedCta = if (canSubmit) {
                "Pay ₦${NumberFormat.getNumberInstance(Locale.US).format(numericAmount.toLong())} with OPay"
            } else {
                "Enter an amount"
            }
            SpringPressable(
                onClick = {
                    if (canSubmit) onAction("submit", mapOf("amount" to localAmount))
                },
                modifier = Modifier
                    .fillMaxWidth()
                    .height(52.dp)
                    .clip(CircleShape)
                    .background(if (canSubmit) accent else accent.copy(alpha = 0.45f)),
            ) {
                Box(contentAlignment = Alignment.Center, modifier = Modifier.fillMaxSize()) {
                    Text(
                        text = formattedCta,
                        color = Color.White,
                        fontSize = 15.5.sp,
                        fontWeight = FontWeight.Bold,
                    )
                }
            }
        }
    }
}
