package com.mmtech.kullomadata.compose

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

@Composable
fun ComposeReferralScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val appName = (payload["appName"] as? String) ?: "VTU"
    val code = (payload["code"] as? String) ?: ""
    val bonusPerInvite = (payload["bonusPerInvite"] as? String) ?: ""
    val totalInvited = (payload["totalInvited"] as? Number)?.toInt() ?: 0
    val rewardedCount = (payload["rewardedCount"] as? Number)?.toInt() ?: 0
    val pendingCount = (payload["pendingCount"] as? Number)?.toInt() ?: 0
    val totalEarned = (payload["totalEarned"] as? String) ?: "₦0.00"

    @Suppress("UNCHECKED_CAST")
    val friends = (payload["friends"] as? List<Map<String, Any?>>) ?: emptyList()

    val nextTier = when {
        totalInvited < 5 -> 5
        totalInvited < 10 -> 10
        totalInvited < 25 -> 25
        else -> 50
    }
    val progress = (totalInvited.toFloat() / nextTier.toFloat()).coerceIn(0.05f, 1f)

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = "Invite & Earn", isDark = isDark, onBack = { onAction("back", emptyMap()) })
        LazyColumn(modifier = Modifier.weight(1f), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
            item {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(24.dp))
                        .background(
                            androidx.compose.ui.graphics.Brush.linearGradient(
                                listOf(accent, Color(0xFF7C3AED))
                            )
                        )
                        .padding(22.dp),
                ) {
                    Column(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(10.dp),
                    ) {
                        Text("Invite Friends & Earn", color = Color.White, fontSize = 21.sp, fontWeight = FontWeight.ExtraBold)
                        Text(
                            text = if (bonusPerInvite.isBlank()) "Share your code and earn bonus credit on every active friend." else "Earn $bonusPerInvite when your friends join $appName!",
                            color = Color.White.copy(alpha = 0.9f),
                            fontSize = 13.sp,
                        )
                        if (code.isNotBlank()) {
                            Surface(
                                shape = CircleShape,
                                color = Color.White.copy(alpha = 0.18f),
                                modifier = Modifier.clickable { onAction("copyCode", emptyMap()) },
                            ) {
                                Row(
                                    modifier = Modifier.padding(horizontal = 18.dp, vertical = 9.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                                ) {
                                    Text(code, color = Color.White, fontSize = 17.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 1.sp)
                                    Icon(Icons.Rounded.ContentCopy, contentDescription = "Copy", tint = Color.White, modifier = Modifier.size(16.dp))
                                }
                            }
                        }
                        SpringPressable(
                            onClick = { onAction("shareInvite", emptyMap()) },
                            modifier = Modifier.fillMaxWidth().height(46.dp).clip(CircleShape).background(Color.White),
                        ) {
                            Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                                Text("Share Invite Link", color = accent, fontWeight = FontWeight.Bold, fontSize = 14.5.sp)
                            }
                        }
                    }
                }
            }

            item {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    CalmCard(isDark = isDark, cornerRadius = 18.dp, modifier = Modifier.weight(1f)) {
                        Column(modifier = Modifier.padding(16.dp)) {
                            Text("INVITED", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                            Text("$totalInvited", color = ComposeTokens.primaryText(isDark), fontSize = 22.sp, fontWeight = FontWeight.ExtraBold)
                        }
                    }
                    CalmCard(isDark = isDark, cornerRadius = 18.dp, modifier = Modifier.weight(1f)) {
                        Column(modifier = Modifier.padding(16.dp)) {
                            Text("EARNED", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                            Text(totalEarned, color = ComposeTokens.emerald, fontSize = 22.sp, fontWeight = FontWeight.ExtraBold)
                        }
                    }
                }
            }

            item {
                CalmCard(isDark = isDark, cornerRadius = 18.dp, modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                            Text("Referral Progress", color = ComposeTokens.primaryText(isDark), fontSize = 14.sp, fontWeight = FontWeight.Bold)
                            Text("$totalInvited/$nextTier invites", color = accent, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                        }
                        Box(modifier = Modifier.fillMaxWidth().height(7.dp).clip(CircleShape).background(ComposeTokens.stroke(isDark))) {
                            Box(modifier = Modifier.fillMaxHeight().fillMaxWidth(progress).clip(CircleShape).background(accent))
                        }
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Surface(shape = CircleShape, color = ComposeTokens.emerald.copy(alpha = 0.12f)) {
                                Text("$rewardedCount Rewarded", color = ComposeTokens.emerald, fontSize = 11.5.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp))
                            }
                            Surface(shape = CircleShape, color = Color(0xFFF59E0B).copy(alpha = 0.12f)) {
                                Text("$pendingCount Pending", color = Color(0xFFD97706), fontSize = 11.5.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp))
                            }
                        }
                    }
                }
            }

            items(friends) { f ->
                val name = (f["name"] as? String) ?: "Friend"
                val date = (f["date"] as? String) ?: ""
                val status = (f["status"] as? String) ?: "Pending"
                val isRewarded = (f["isRewarded"] as? Boolean) ?: (status == "Rewarded")
                val reward = (f["reward"] as? String) ?: ""
                CalmCard(isDark = isDark, cornerRadius = 16.dp, modifier = Modifier.fillMaxWidth()) {
                    Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        Box(
                            modifier = Modifier.size(38.dp).clip(CircleShape).background(accent.copy(alpha = 0.12f)),
                            contentAlignment = Alignment.Center,
                        ) {
                            Text(name.take(1).uppercase(), color = accent, fontWeight = FontWeight.Bold, fontSize = 15.sp)
                        }
                        Column(modifier = Modifier.weight(1f)) {
                            Text(name, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 14.5.sp)
                            if (date.isNotEmpty()) Text(date, color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp)
                        }
                        Column(horizontalAlignment = Alignment.End, verticalArrangement = Arrangement.spacedBy(3.dp)) {
                            if (reward.isNotEmpty()) {
                                Text(reward, color = ComposeTokens.emerald, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                            }
                            Surface(
                                shape = CircleShape,
                                color = if (isRewarded) ComposeTokens.emerald.copy(alpha = 0.12f) else Color(0xFFF59E0B).copy(alpha = 0.12f),
                            ) {
                                Text(
                                    text = status,
                                    color = if (isRewarded) ComposeTokens.emerald else Color(0xFFD97706),
                                    fontWeight = FontWeight.Bold,
                                    fontSize = 11.sp,
                                    modifier = Modifier.padding(horizontal = 9.dp, vertical = 3.dp),
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun SecretRow(
    label: String,
    value: String,
    onValueChange: (String) -> Unit,
    isDark: Boolean,
    accent: Color,
    numeric: Boolean = false,
    maxLen: Int = 64,
) {
    var visible by remember { mutableStateOf(false) }
    Row(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
        Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(label, color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
            BasicTextField(
                value = value,
                onValueChange = { raw ->
                    val clean = if (numeric) raw.filter { it.isDigit() }.take(maxLen) else raw.take(maxLen)
                    onValueChange(clean)
                },
                singleLine = true,
                keyboardOptions = KeyboardOptions(keyboardType = if (numeric) KeyboardType.NumberPassword else KeyboardType.Password),
                visualTransformation = if (visible) VisualTransformation.None else PasswordVisualTransformation(),
                textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 17.sp, fontWeight = FontWeight.Bold),
                cursorBrush = SolidColor(accent),
                decorationBox = { inner ->
                    if (value.isEmpty()) Text("••••", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.4f), fontSize = 17.sp)
                    inner()
                },
                modifier = Modifier.fillMaxWidth(),
            )
        }
        IconButton(onClick = { visible = !visible }) {
            Icon(if (visible) Icons.Rounded.VisibilityOff else Icons.Rounded.Visibility, contentDescription = "Toggle", tint = ComposeTokens.secondaryText(isDark))
        }
    }
}

@Composable
fun ComposeChangePinScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val saving = payload["saving"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    var current by remember { mutableStateOf("") }
    var newPin by remember { mutableStateOf("") }
    var confirm by remember { mutableStateOf("") }

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = "Change PIN", isDark = isDark, onBack = { onAction("back", emptyMap()) })
        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
            Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
                Column {
                    SecretRow("CURRENT PIN", current, { current = it }, isDark, accent, numeric = true, maxLen = 4)
                    HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                    SecretRow("NEW 4-DIGIT PIN", newPin, { newPin = it }, isDark, accent, numeric = true, maxLen = 4)
                    HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                    SecretRow("CONFIRM NEW PIN", confirm, { confirm = it }, isDark, accent, numeric = true, maxLen = 4)
                }
            }
            if (errorMessage.isNotEmpty()) Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp)
            PrimaryCapsuleButton(
                label = if (saving) "Updating..." else "Update PIN",
                accent = accent,
                loading = saving,
                onClick = { onAction("submit", mapOf("current" to current, "newPin" to newPin, "confirm" to confirm)) },
            )
            Text(
                text = "Forgot current PIN? Reset via email",
                color = accent,
                fontWeight = FontWeight.SemiBold,
                fontSize = 13.5.sp,
                modifier = Modifier.align(Alignment.CenterHorizontally).clickable { onAction("forgotPin", emptyMap()) },
            )
        }
    }
}

@Composable
fun ComposeChangePasswordScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val saving = payload["saving"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    var current by remember { mutableStateOf("") }
    var newPw by remember { mutableStateOf("") }
    var confirm by remember { mutableStateOf("") }

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = "Change Password", isDark = isDark, onBack = { onAction("back", emptyMap()) })
        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
            Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
                Column {
                    SecretRow("CURRENT PASSWORD", current, { current = it }, isDark, accent)
                    HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                    SecretRow("NEW PASSWORD", newPw, { newPw = it }, isDark, accent)
                    HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                    SecretRow("CONFIRM NEW PASSWORD", confirm, { confirm = it }, isDark, accent)
                }
            }
            if (errorMessage.isNotEmpty()) Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp)
            PrimaryCapsuleButton(
                label = if (saving) "Updating..." else "Update Password",
                accent = accent,
                loading = saving,
                onClick = { onAction("submit", mapOf("current" to current, "newPassword" to newPw, "confirm" to confirm)) },
            )
        }
    }
}

@Composable
fun ComposeForgotPasswordScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val step = (payload["step"] as? Number)?.toInt() ?: 0
    val loading = payload["loading"] as? Boolean ?: false
    val sendingOtp = payload["sendingOtp"] as? Boolean ?: false
    val maskedEmail = (payload["maskedEmail"] as? String) ?: ""
    val countdown = (payload["countdown"] as? Number)?.toInt() ?: 0
    val errorMessage = (payload["errorMessage"] as? String) ?: ""
    val pastedOtp = (payload["pastedOtp"] as? String) ?: ""

    var otp by remember { mutableStateOf("") }
    var newPw by remember { mutableStateOf("") }
    var confirmPw by remember { mutableStateOf("") }

    LaunchedEffect(pastedOtp) {
        if (pastedOtp.isNotEmpty()) otp = pastedOtp.take(6)
    }

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = if (step == 0) "Verify Code" else "New Password", isDark = isDark, onBack = { onAction("back", emptyMap()) })
        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(18.dp)) {
            if (step == 0) {
                Text("Enter the 6-digit code", color = ComposeTokens.primaryText(isDark), fontSize = 24.sp, fontWeight = FontWeight.Bold)
                Text(
                    text = if (maskedEmail.isEmpty()) "We sent a verification code to your email." else "We sent a verification code to $maskedEmail.",
                    color = ComposeTokens.secondaryText(isDark),
                    fontSize = 14.sp,
                )
                Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        BasicTextField(
                            value = otp,
                            onValueChange = { raw ->
                                val d = raw.filter { it.isDigit() }.take(6)
                                otp = d
                                if (d.length == 6 && !loading) onAction("verifyOtp", mapOf("otp" to d))
                            },
                            singleLine = true,
                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                            textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, textAlign = TextAlign.Center, letterSpacing = 8.sp),
                            cursorBrush = SolidColor(accent),
                            decorationBox = { inner ->
                                if (otp.isEmpty()) Text("••••••", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.35f), fontSize = 28.sp, textAlign = TextAlign.Center, modifier = Modifier.fillMaxWidth())
                                inner()
                            },
                            modifier = Modifier.fillMaxWidth(),
                        )
                        Row(modifier = Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                            Text("Paste code", color = accent, fontWeight = FontWeight.SemiBold, fontSize = 13.sp, modifier = Modifier.clickable { onAction("pasteOtp", emptyMap()) })
                            Spacer(Modifier.weight(1f))
                            if (countdown > 0) {
                                Text("Resend in ${countdown}s", color = ComposeTokens.secondaryText(isDark), fontSize = 13.sp)
                            } else {
                                Text(if (sendingOtp) "Sending..." else "Resend code", color = accent, fontWeight = FontWeight.SemiBold, fontSize = 13.sp, modifier = Modifier.clickable { if (!sendingOtp) onAction("resendOtp", emptyMap()) })
                            }
                        }
                    }
                }
                if (errorMessage.isNotEmpty()) Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp)
                PrimaryCapsuleButton(
                    label = if (loading) "Verifying..." else "Verify Code",
                    accent = accent,
                    loading = loading,
                    enabled = otp.length == 6 && !loading,
                    onClick = { onAction("verifyOtp", mapOf("otp" to otp)) },
                )
            } else {
                Text("Create a new password", color = ComposeTokens.primaryText(isDark), fontSize = 24.sp, fontWeight = FontWeight.Bold)
                Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
                    Column {
                        SecretRow("NEW PASSWORD", newPw, { newPw = it }, isDark, accent)
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        SecretRow("CONFIRM PASSWORD", confirmPw, { confirmPw = it }, isDark, accent)
                    }
                }
                if (errorMessage.isNotEmpty()) Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp)
                PrimaryCapsuleButton(
                    label = if (loading) "Updating..." else "Update Password",
                    accent = accent,
                    loading = loading,
                    onClick = { onAction("resetPassword", mapOf("newPassword" to newPw, "confirm" to confirmPw)) },
                )
            }
        }
    }
}

@Composable
fun ComposeSetPinScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val saving = payload["saving"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    var pin by remember { mutableStateOf("") }
    var confirmPin by remember { mutableStateOf("") }

    Column(
        modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark)).statusBarsPadding().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(18.dp),
    ) {
        Box(
            modifier = Modifier.size(54.dp).clip(RoundedCornerShape(16.dp)).background(accent.copy(alpha = 0.14f)),
            contentAlignment = Alignment.Center,
        ) {
            Icon(Icons.Rounded.Lock, contentDescription = null, tint = accent, modifier = Modifier.size(26.dp))
        }
        Text("Set Your\nTransaction PIN", color = ComposeTokens.primaryText(isDark), fontSize = 30.sp, fontWeight = FontWeight.Bold, lineHeight = 35.sp)
        Text("A 4-digit PIN is required to authorize data purchases and wallet transfers.", color = ComposeTokens.secondaryText(isDark), fontSize = 14.5.sp)
        Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
            Column {
                SecretRow("ENTER 4-DIGIT PIN", pin, { pin = it }, isDark, accent, numeric = true, maxLen = 4)
                HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                SecretRow("CONFIRM 4-DIGIT PIN", confirmPin, { confirmPin = it }, isDark, accent, numeric = true, maxLen = 4)
            }
        }
        if (errorMessage.isNotEmpty()) Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp)
        PrimaryCapsuleButton(
            label = if (saving) "Saving..." else "Save PIN",
            accent = accent,
            loading = saving,
            onClick = { onAction("submit", mapOf("pin" to pin, "confirm" to confirmPin)) },
        )
    }
}

@Composable
fun ComposeAdminPromoScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val saving = payload["saving"] as? Boolean ?: false

    var code by remember { mutableStateOf("") }
    var desc by remember { mutableStateOf("") }
    var discount by remember { mutableStateOf("") }
    var isPercentage by remember { mutableStateOf(false) }
    var isFixedPrice by remember { mutableStateOf(false) }
    var isActive by remember { mutableStateOf(true) }

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = "Create Promo Code", isDark = isDark, onBack = { onAction("back", emptyMap()) })
        LazyColumn(modifier = Modifier.weight(1f), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
            item {
                Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
                    Column {
                        AdminInputRow("PROMO CODE", "LAUNCH20", code, { code = it.uppercase() }, isDark, accent)
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        AdminInputRow("DESCRIPTION", "Optional note", desc, { desc = it }, isDark, accent)
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        AdminInputRow("DISCOUNT AMOUNT", "e.g. 50", discount, { discount = it }, isDark, accent)
                    }
                }
            }
            item {
                Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
                    Column {
                        Row(modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text("Percentage discount", color = ComposeTokens.primaryText(isDark), modifier = Modifier.weight(1f))
                            Switch(checked = isPercentage, onCheckedChange = { isPercentage = it })
                        }
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        Row(modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text("Fixed price override", color = ComposeTokens.primaryText(isDark), modifier = Modifier.weight(1f))
                            Switch(checked = isFixedPrice, onCheckedChange = { isFixedPrice = it })
                        }
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        Row(modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text("Active immediately", color = ComposeTokens.primaryText(isDark), modifier = Modifier.weight(1f))
                            Switch(checked = isActive, onCheckedChange = { isActive = it })
                        }
                    }
                }
            }
            item {
                PrimaryCapsuleButton(
                    label = if (saving) "Creating..." else "Create Promo",
                    accent = accent,
                    loading = saving,
                    onClick = {
                        onAction("submit", mapOf(
                            "code" to code.trim(),
                            "description" to desc.trim(),
                            "discount" to discount.trim(),
                            "isPercentage" to isPercentage,
                            "isFixedPrice" to isFixedPrice,
                            "maxUsesUser" to "1",
                            "maxUsesTotal" to "100",
                            "network" to "ALL",
                            "planSize" to "ALL",
                            "audience" to "ALL",
                            "isActive" to isActive,
                        ))
                    },
                )
            }
        }
    }
}

@Composable
private fun AdminInputRow(label: String, placeholder: String, value: String, onValueChange: (String) -> Unit, isDark: Boolean, accent: Color) {
    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(label, color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
        BasicTextField(
            value = value,
            onValueChange = onValueChange,
            singleLine = true,
            textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 15.5.sp, fontWeight = FontWeight.SemiBold),
            cursorBrush = SolidColor(accent),
            decorationBox = { inner ->
                if (value.isEmpty()) Text(placeholder, color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f))
                inner()
            },
            modifier = Modifier.fillMaxWidth(),
        )
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ComposeAdminAnnouncementsScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
    onRefresh: () -> Unit,
) {
    val scope = rememberCoroutineScope()
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val loading = payload["loading"] as? Boolean ?: false

    @Suppress("UNCHECKED_CAST")
    val items = (payload["items"] as? List<Map<String, Any?>>) ?: emptyList()

    var refreshing by remember { mutableStateOf(false) }

    Box(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        Column(modifier = Modifier.fillMaxSize()) {
            ComposeSubpageHeader(title = "Announcements", isDark = isDark, onBack = { onAction("back", emptyMap()) })
            PullToRefreshBox(
                isRefreshing = refreshing,
                onRefresh = { refreshing = true; onRefresh(); scope.launch { delay(650); refreshing = false } },
                modifier = Modifier.weight(1f),
            ) {
                if (loading && items.isEmpty()) {
                    Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { CircularProgressIndicator(color = accent) }
                } else {
                    LazyColumn(modifier = Modifier.fillMaxSize(), contentPadding = PaddingValues(start = 16.dp, end = 16.dp, bottom = 96.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        items(items) { a ->
                            val id = (a["id"] as? Number)?.toInt() ?: 0
                            val title = (a["title"] as? String) ?: "Untitled"
                            val message = (a["message"] as? String) ?: ""
                            val isActive = a["isActive"] as? Boolean ?: false
                            Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
                                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                    Row(verticalAlignment = Alignment.CenterVertically) {
                                        Text(title, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 15.5.sp, modifier = Modifier.weight(1f))
                                        Surface(
                                            shape = CircleShape,
                                            color = (if (isActive) ComposeTokens.emerald else ComposeTokens.secondaryText(isDark)).copy(alpha = 0.13f),
                                            modifier = Modifier.clip(CircleShape).clickable { onAction("toggle", mapOf("id" to id, "current" to isActive)) },
                                        ) {
                                            Text(if (isActive) "Active" else "Paused", color = if (isActive) ComposeTokens.emerald else ComposeTokens.secondaryText(isDark), fontSize = 11.5.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp))
                                        }
                                    }
                                    if (message.isNotEmpty()) Text(message, color = ComposeTokens.secondaryText(isDark), fontSize = 13.sp, maxLines = 2)
                                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                                        Text("Edit", color = accent, fontWeight = FontWeight.Bold, fontSize = 13.sp, modifier = Modifier.clickable { onAction("edit", mapOf("id" to id)) })
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        SpringPressable(
            onClick = { onAction("create", emptyMap()) },
            modifier = Modifier.align(Alignment.BottomEnd).navigationBarsPadding().padding(20.dp).clip(CircleShape).background(accent).padding(horizontal = 20.dp, vertical = 13.dp),
        ) {
            Text("+ New", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 15.sp)
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ComposeAdminAgentsScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
    onRefresh: () -> Unit,
) {
    val scope = rememberCoroutineScope()
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val tab = (payload["tab"] as? Number)?.toInt() ?: 0

    @Suppress("UNCHECKED_CAST")
    val campaigns = (payload["campaigns"] as? List<Map<String, Any?>>) ?: emptyList()

    @Suppress("UNCHECKED_CAST")
    val agents = (payload["agents"] as? List<Map<String, Any?>>) ?: emptyList()

    var refreshing by remember { mutableStateOf(false) }

    Box(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        Column(modifier = Modifier.fillMaxSize()) {
            ComposeSubpageHeader(title = "Manage Agents", isDark = isDark, onBack = { onAction("back", emptyMap()) })
            Row(modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp).clip(RoundedCornerShape(14.dp)).background(ComposeTokens.card(isDark)).padding(4.dp)) {
                listOf(0 to "Campaigns", 1 to "Agents").forEach { (idx, label) ->
                    val active = tab == idx
                    Surface(
                        shape = RoundedCornerShape(10.dp),
                        color = if (active) accent else Color.Transparent,
                        modifier = Modifier.weight(1f).clip(RoundedCornerShape(10.dp)).clickable { onAction("tab", mapOf("tab" to idx)) },
                    ) {
                        Box(Modifier.padding(vertical = 9.dp), contentAlignment = Alignment.Center) {
                            Text(label, color = if (active) Color.White else ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 14.sp)
                        }
                    }
                }
            }
            Spacer(Modifier.height(10.dp))
            PullToRefreshBox(
                isRefreshing = refreshing,
                onRefresh = { refreshing = true; onRefresh(); scope.launch { delay(650); refreshing = false } },
                modifier = Modifier.weight(1f),
            ) {
                LazyColumn(modifier = Modifier.fillMaxSize(), contentPadding = PaddingValues(start = 16.dp, end = 16.dp, bottom = 96.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    if (tab == 0) {
                        items(campaigns) { c ->
                            val id = (c["id"] as? Number)?.toInt() ?: 0
                            val title = (c["title"] as? String) ?: "Campaign"
                            val reward = (c["rewardLabel"] as? String) ?: ""
                            val isActive = c["isActive"] as? Boolean ?: false
                            Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
                                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                    Row(verticalAlignment = Alignment.CenterVertically) {
                                        Text(title, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 15.5.sp, modifier = Modifier.weight(1f))
                                        Text(if (isActive) "Active" else "Paused", color = if (isActive) ComposeTokens.emerald else ComposeTokens.secondaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 12.sp, modifier = Modifier.clickable { onAction("toggleCampaign", mapOf("id" to id)) })
                                    }
                                    Text("Reward: $reward", color = accent, fontWeight = FontWeight.SemiBold, fontSize = 13.sp)
                                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp, Alignment.End)) {
                                        Text("Edit", color = accent, fontWeight = FontWeight.Bold, fontSize = 13.sp, modifier = Modifier.clickable { onAction("editCampaign", mapOf("id" to id)) })
                                        Text("Delete", color = ComposeTokens.danger, fontWeight = FontWeight.Bold, fontSize = 13.sp, modifier = Modifier.clickable { onAction("deleteCampaign", mapOf("id" to id)) })
                                    }
                                }
                            }
                        }
                    } else {
                        items(agents) { a ->
                            val id = (a["id"] as? Number)?.toInt() ?: 0
                            val name = (a["name"] as? String) ?: "Agent"
                            val email = (a["email"] as? String) ?: ""
                            val stats = (a["statsLabel"] as? String) ?: ""
                            Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = 0.dp, modifier = Modifier.fillMaxWidth()) {
                                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                                    Text(name, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 15.5.sp)
                                    Text(email, color = ComposeTokens.secondaryText(isDark), fontSize = 12.5.sp)
                                    Text(stats, color = accent, fontSize = 12.5.sp, fontWeight = FontWeight.SemiBold)
                                    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                                        Text("Override", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 12.5.sp, modifier = Modifier.clickable { onAction("overrideAgent", mapOf("id" to id)) })
                                        Text("Reward", color = accent, fontWeight = FontWeight.Bold, fontSize = 12.5.sp, modifier = Modifier.clickable { onAction("rewardAgent", mapOf("id" to id)) })
                                        Text("History", color = ComposeTokens.secondaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 12.5.sp, modifier = Modifier.clickable { onAction("historyAgent", mapOf("id" to id)) })
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        if (tab == 0) {
            SpringPressable(
                onClick = { onAction("createCampaign", emptyMap()) },
                modifier = Modifier.align(Alignment.BottomEnd).navigationBarsPadding().padding(20.dp).clip(CircleShape).background(accent).padding(horizontal = 20.dp, vertical = 13.dp),
            ) {
                Text("+ Campaign", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 15.sp)
            }
        }
    }
}
