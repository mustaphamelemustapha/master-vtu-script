package com.mmtech.kullomadata.compose

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Backspace
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.launch

@Composable
fun ComposeOnboardingScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val appName = (payload["appName"] as? String) ?: "MELE DATA"
    val logoAsset = (payload["logoAsset"] as? String) ?: ""
    val logoBmp = remember(logoAsset) { ComposeTokens.loadFlutterAsset(context, logoAsset) }
    val pagerState = rememberPagerState(pageCount = { 3 })

    val slides = listOf(
        Triple("TELECOMMUNICATIONS", "Direct Network Infrastructure", "Sub-second airtime and data fulfillment across MTN, Airtel, Glo, and 9mobile."),
        Triple("UTILITIES & BILLS", "Instant Power & Cable TV", "Pay electricity meters, renew DStv/GOtv/Startimes, and generate Exam PINs in seconds."),
        Triple("AUTOMATED WALLET", "Bank-Grade Virtual Accounts", "Fund your wallet anytime via dedicated bank accounts with instant balance updates."),
    )

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark))
            .statusBarsPadding()
            .navigationBarsPadding()
            .padding(horizontal = 20.dp, vertical = 14.dp),
    ) {
        Row(modifier = Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            if (logoBmp != null) {
                Image(logoBmp, contentDescription = appName, contentScale = ContentScale.Fit, modifier = Modifier.size(34.dp).clip(RoundedCornerShape(10.dp)))
                Spacer(Modifier.width(10.dp))
            }
            Text(appName, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.ExtraBold, fontSize = 16.sp, modifier = Modifier.weight(1f))
            Surface(
                shape = CircleShape,
                color = ComposeTokens.card(isDark),
                shadowElevation = if (isDark) 0.dp else 1.5.dp,
                modifier = Modifier.clip(CircleShape).clickable { onAction("skip", emptyMap()) },
            ) {
                Text("Skip ›", color = ComposeTokens.secondaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 13.sp, modifier = Modifier.padding(horizontal = 14.dp, vertical = 7.dp))
            }
        }

        HorizontalPager(state = pagerState, modifier = Modifier.weight(1f)) { page ->
            val (badge, title, desc) = slides[page]
            Column(
                modifier = Modifier.fillMaxSize(),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
            ) {
                Surface(
                    shape = RoundedCornerShape(24.dp),
                    color = ComposeTokens.card(isDark),
                    shadowElevation = if (isDark) 0.dp else 4.dp,
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 8.dp),
                ) {
                    Column(modifier = Modifier.padding(24.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(14.dp)) {
                        Box(
                            modifier = Modifier.size(60.dp).clip(RoundedCornerShape(18.dp)).background(accent.copy(alpha = 0.12f)),
                            contentAlignment = Alignment.Center,
                        ) {
                            Icon(
                                imageVector = when (page) {
                                    0 -> Icons.Rounded.Bolt
                                    1 -> Icons.Rounded.ReceiptLong
                                    else -> Icons.Rounded.AccountBalanceWallet
                                },
                                contentDescription = null,
                                tint = accent,
                                modifier = Modifier.size(30.dp),
                            )
                        }
                        Surface(shape = CircleShape, color = accent.copy(alpha = 0.12f)) {
                            Text(badge, color = accent, fontSize = 10.5.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp, modifier = Modifier.padding(horizontal = 12.dp, vertical = 5.dp))
                        }
                        Text(title, color = ComposeTokens.primaryText(isDark), fontSize = 23.sp, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center)
                        Text(desc, color = ComposeTokens.secondaryText(isDark), fontSize = 14.sp, textAlign = TextAlign.Center, lineHeight = 20.sp)
                    }
                }
            }
        }

        Row(
            modifier = Modifier.fillMaxWidth().padding(bottom = 16.dp),
            horizontalArrangement = Arrangement.Center,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            repeat(3) { idx ->
                val active = pagerState.currentPage == idx
                Box(
                    modifier = Modifier
                        .padding(horizontal = 4.dp)
                        .height(7.dp)
                        .width(if (active) 22.dp else 7.dp)
                        .clip(CircleShape)
                        .background(if (active) accent else ComposeTokens.secondaryText(isDark).copy(alpha = 0.25f)),
                )
            }
        }

        PrimaryCapsuleButton(
            label = if (pagerState.currentPage < 2) "Continue →" else "Get Started",
            accent = accent,
            onClick = {
                if (pagerState.currentPage < 2) {
                    scope.launch { pagerState.animateScrollToPage(pagerState.currentPage + 1) }
                } else {
                    onAction("getStarted", emptyMap())
                }
            },
        )
        Spacer(Modifier.height(12.dp))
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.Center) {
            Text("Already have an account? ", color = ComposeTokens.secondaryText(isDark), fontSize = 13.5.sp)
            Text("Sign In", color = accent, fontWeight = FontWeight.Bold, fontSize = 13.5.sp, modifier = Modifier.clickable { onAction("signin", emptyMap()) })
        }
    }
}

@Composable
fun ComposeWelcomePhoneScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val context = LocalContext.current
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val appName = (payload["appName"] as? String) ?: "MELE DATA"
    val tagline = (payload["tagline"] as? String) ?: "Seamless utilities at your fingertips"
    val logoAsset = (payload["logoAsset"] as? String) ?: ""
    val logoBmp = remember(logoAsset) { ComposeTokens.loadFlutterAsset(context, logoAsset) }
    val initialPhone = (payload["initialPhone"] as? String) ?: ""
    val loading = payload["loading"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    var phone by remember(initialPhone) { mutableStateOf(initialPhone) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark))
            .statusBarsPadding()
            .navigationBarsPadding()
            .padding(horizontal = 22.dp, vertical = 24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Spacer(Modifier.weight(0.5f))
        Surface(shape = RoundedCornerShape(22.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 4.dp) {
            Box(modifier = Modifier.size(72.dp).padding(12.dp), contentAlignment = Alignment.Center) {
                if (logoBmp != null) Image(logoBmp, contentDescription = appName, contentScale = ContentScale.Fit, modifier = Modifier.fillMaxSize())
            }
        }
        Spacer(Modifier.height(18.dp))
        Text(appName, color = ComposeTokens.primaryText(isDark), fontSize = 26.sp, fontWeight = FontWeight.ExtraBold)
        Spacer(Modifier.height(4.dp))
        Text(tagline, color = ComposeTokens.secondaryText(isDark), fontSize = 14.sp, textAlign = TextAlign.Center)
        Spacer(Modifier.height(28.dp))

        Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 3.dp, modifier = Modifier.fillMaxWidth()) {
            Row(modifier = Modifier.padding(horizontal = 16.dp, vertical = 16.dp), verticalAlignment = Alignment.CenterVertically) {
                Text("+234", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 17.sp)
                Spacer(Modifier.width(12.dp))
                Box(modifier = Modifier.width(1.dp).height(22.dp).background(ComposeTokens.stroke(isDark)))
                Spacer(Modifier.width(12.dp))
                BasicTextField(
                    value = phone,
                    onValueChange = { raw ->
                        phone = raw.filter { it.isDigit() }.take(11)
                    },
                    singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                    textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 18.sp, fontWeight = FontWeight.Bold),
                    cursorBrush = SolidColor(accent),
                    decorationBox = { inner ->
                        if (phone.isEmpty()) Text("803 000 0000", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.45f), fontSize = 18.sp)
                        inner()
                    },
                    modifier = Modifier.weight(1f),
                )
            }
        }

        if (errorMessage.isNotEmpty()) {
            Spacer(Modifier.height(10.dp))
            Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp, textAlign = TextAlign.Center)
        }

        Spacer(Modifier.height(18.dp))
        PrimaryCapsuleButton(
            label = if (loading) "Checking..." else "Continue →",
            accent = accent,
            loading = loading,
            enabled = phone.length >= 10 && !loading,
            onClick = { onAction("continue", mapOf("phone" to phone)) },
        )

        Spacer(Modifier.height(22.dp))
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(6.dp),
            modifier = Modifier.clickable { onAction("support", emptyMap()) },
        ) {
            Icon(Icons.Rounded.SupportAgent, contentDescription = null, tint = accent, modifier = Modifier.size(18.dp))
            Text("Need help? Chat with Support", color = accent, fontWeight = FontWeight.SemiBold, fontSize = 14.sp)
        }
        Spacer(Modifier.weight(1f))
    }
}

@Composable
fun ComposePasswordLoginScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val context = LocalContext.current
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val firstName = (payload["firstName"] as? String) ?: ""
    val phone = (payload["phone"] as? String) ?: ""
    val logoAsset = (payload["logoAsset"] as? String) ?: ""
    val logoBmp = remember(logoAsset) { ComposeTokens.loadFlutterAsset(context, logoAsset) }
    val loading = payload["loading"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    var password by remember { mutableStateOf("") }
    var showPw by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark))
            .statusBarsPadding()
            .navigationBarsPadding()
            .padding(horizontal = 22.dp, vertical = 24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Spacer(Modifier.weight(0.4f))
        Surface(shape = RoundedCornerShape(22.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 4.dp) {
            Box(modifier = Modifier.size(68.dp).padding(12.dp), contentAlignment = Alignment.Center) {
                if (logoBmp != null) Image(logoBmp, contentDescription = null, contentScale = ContentScale.Fit, modifier = Modifier.fillMaxSize())
            }
        }
        Spacer(Modifier.height(16.dp))
        Text(
            text = if (firstName.isNotEmpty()) "Welcome back, $firstName" else "Welcome back",
            color = ComposeTokens.primaryText(isDark),
            fontSize = 24.sp,
            fontWeight = FontWeight.Bold,
        )
        Spacer(Modifier.height(6.dp))
        Surface(shape = CircleShape, color = ComposeTokens.card(isDark)) {
            Text(phone, color = ComposeTokens.secondaryText(isDark), fontSize = 13.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(horizontal = 14.dp, vertical = 5.dp))
        }
        Spacer(Modifier.height(24.dp))

        Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 3.dp, modifier = Modifier.fillMaxWidth()) {
            Row(modifier = Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text("PASSWORD", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
                    BasicTextField(
                        value = password,
                        onValueChange = { password = it },
                        singleLine = true,
                        visualTransformation = if (showPw) VisualTransformation.None else PasswordVisualTransformation(),
                        textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 17.sp, fontWeight = FontWeight.SemiBold),
                        cursorBrush = SolidColor(accent),
                        decorationBox = { inner ->
                            if (password.isEmpty()) Text("Enter your password", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.45f), fontSize = 16.sp)
                            inner()
                        },
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                IconButton(onClick = { showPw = !showPw }) {
                    Icon(if (showPw) Icons.Rounded.VisibilityOff else Icons.Rounded.Visibility, contentDescription = "Toggle", tint = ComposeTokens.secondaryText(isDark))
                }
            }
        }

        Row(modifier = Modifier.fillMaxWidth().padding(top = 10.dp), horizontalArrangement = Arrangement.End) {
            Text("Forgot Password?", color = accent, fontWeight = FontWeight.SemiBold, fontSize = 13.5.sp, modifier = Modifier.clickable { onAction("forgotPassword", emptyMap()) })
        }

        if (errorMessage.isNotEmpty()) {
            Spacer(Modifier.height(10.dp))
            Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp, textAlign = TextAlign.Center)
        }

        Spacer(Modifier.height(18.dp))
        PrimaryCapsuleButton(
            label = if (loading) "Signing in..." else "Sign In",
            accent = accent,
            loading = loading,
            enabled = password.isNotEmpty() && !loading,
            onClick = { onAction("login", mapOf("password" to password)) },
        )

        Spacer(Modifier.height(18.dp))
        Text("Switch Account", color = ComposeTokens.secondaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 14.sp, modifier = Modifier.clickable { onAction("switchAccount", emptyMap()) })
        Spacer(Modifier.weight(1f))
    }
}

@Composable
fun ComposeSignupWizardScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val phone = (payload["phone"] as? String) ?: ""
    val selectedState = (payload["selectedState"] as? String) ?: ""
    val loading = payload["loading"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    var step by remember { mutableIntStateOf(0) }
    var fullName by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var referralCode by remember { mutableStateOf("") }
    var showReferral by remember { mutableStateOf(false) }
    var password by remember { mutableStateOf("") }
    var pin by remember { mutableStateOf("") }
    var showPw by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark))
            .navigationBarsPadding(),
    ) {
        ComposeSubpageHeader(
            title = "Create Account",
            subtitle = phone,
            isDark = isDark,
            onBack = {
                if (step > 0) step -= 1 else onAction("back", emptyMap())
            },
        )

        LazyColumn(modifier = Modifier.weight(1f), contentPadding = PaddingValues(18.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
            item {
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp), modifier = Modifier.fillMaxWidth()) {
                    repeat(3) { idx ->
                        Box(
                            modifier = Modifier.weight(1f).height(4.dp).clip(CircleShape).background(if (idx <= step) accent else ComposeTokens.secondaryText(isDark).copy(alpha = 0.2f)),
                        )
                    }
                }
            }

            if (step == 0) {
                item { Text("What's your name & email?", color = ComposeTokens.primaryText(isDark), fontSize = 23.sp, fontWeight = FontWeight.Bold) }
                item {
                    Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 2.dp, modifier = Modifier.fillMaxWidth()) {
                        Column {
                            WizardField("FULL NAME", "e.g. Mustapha Mele", fullName, { fullName = it }, isDark, accent)
                            HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                            WizardField("EMAIL ADDRESS", "you@example.com", email, { email = it }, isDark, accent, KeyboardType.Email)
                        }
                    }
                }
                item {
                    PrimaryCapsuleButton(
                        label = "Continue →",
                        accent = accent,
                        enabled = fullName.trim().length >= 2 && email.contains("@"),
                        onClick = { step = 1 },
                    )
                }
            } else if (step == 1) {
                item { Text("Select your state", color = ComposeTokens.primaryText(isDark), fontSize = 23.sp, fontWeight = FontWeight.Bold) }
                item {
                    Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = ComposeTokens.card(isDark),
                        shadowElevation = if (isDark) 0.dp else 2.dp,
                        modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(20.dp)).clickable { onAction("pickState", emptyMap()) },
                    ) {
                        Row(modifier = Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text("STATE OF RESIDENCE", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                                Spacer(Modifier.height(4.dp))
                                Text(selectedState.ifBlank { "Tap to select state" }, color = ComposeTokens.primaryText(isDark), fontSize = 16.sp, fontWeight = FontWeight.SemiBold)
                            }
                            Icon(Icons.Rounded.KeyboardArrowDown, contentDescription = null, tint = ComposeTokens.secondaryText(isDark))
                        }
                    }
                }
                item {
                    if (!showReferral) {
                        Text("Have a referral code? Tap to add", color = accent, fontWeight = FontWeight.SemiBold, fontSize = 13.5.sp, modifier = Modifier.clickable { showReferral = true })
                    } else {
                        Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 2.dp, modifier = Modifier.fillMaxWidth()) {
                            WizardField("REFERRAL CODE (OPTIONAL)", "Enter friend's code", referralCode, { referralCode = it.uppercase() }, isDark, accent)
                        }
                    }
                }
                item {
                    PrimaryCapsuleButton(
                        label = "Continue →",
                        accent = accent,
                        enabled = selectedState.isNotEmpty(),
                        onClick = { step = 2 },
                    )
                }
            } else {
                item { Text("Secure your account", color = ComposeTokens.primaryText(isDark), fontSize = 23.sp, fontWeight = FontWeight.Bold) }
                item {
                    Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 2.dp, modifier = Modifier.fillMaxWidth()) {
                        Column {
                            Row(modifier = Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                                Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                    Text("PASSWORD (MIN 6 CHARS)", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                                    BasicTextField(
                                        value = password,
                                        onValueChange = { password = it },
                                        singleLine = true,
                                        visualTransformation = if (showPw) VisualTransformation.None else PasswordVisualTransformation(),
                                        textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 16.5.sp, fontWeight = FontWeight.SemiBold),
                                        cursorBrush = SolidColor(accent),
                                        modifier = Modifier.fillMaxWidth(),
                                    )
                                }
                                IconButton(onClick = { showPw = !showPw }) {
                                    Icon(if (showPw) Icons.Rounded.VisibilityOff else Icons.Rounded.Visibility, contentDescription = null, tint = ComposeTokens.secondaryText(isDark))
                                }
                            }
                            HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                            WizardField("4-DIGIT TRANSACTION PIN", "••••", pin, { pin = it.filter { c -> c.isDigit() }.take(4) }, isDark, accent, KeyboardType.NumberPassword)
                        }
                    }
                }
                if (errorMessage.isNotEmpty()) {
                    item { Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp) }
                }
                item {
                    PrimaryCapsuleButton(
                        label = if (loading) "Creating Account..." else "Create Account",
                        accent = accent,
                        loading = loading,
                        enabled = password.length >= 6 && pin.length == 4 && !loading,
                        onClick = {
                            onAction("submit", mapOf(
                                "name" to fullName.trim(),
                                "email" to email.trim(),
                                "state" to selectedState,
                                "referralCode" to referralCode.trim(),
                                "password" to password,
                                "pin" to pin,
                            ))
                        },
                    )
                }
            }
        }
    }
}

@Composable
private fun WizardField(
    label: String,
    placeholder: String,
    value: String,
    onValueChange: (String) -> Unit,
    isDark: Boolean,
    accent: Color,
    keyboardType: KeyboardType = KeyboardType.Text,
) {
    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(label, color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
        BasicTextField(
            value = value,
            onValueChange = onValueChange,
            singleLine = true,
            keyboardOptions = KeyboardOptions(keyboardType = keyboardType),
            textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 16.sp, fontWeight = FontWeight.SemiBold),
            cursorBrush = SolidColor(accent),
            decorationBox = { inner ->
                if (value.isEmpty()) Text(placeholder, color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.45f))
                inner()
            },
            modifier = Modifier.fillMaxWidth(),
        )
    }
}

@Composable
fun ComposeAppLockScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val context = LocalContext.current
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val appName = (payload["appName"] as? String) ?: "MELE DATA"
    val logoAsset = (payload["logoAsset"] as? String) ?: ""
    val logoBmp = remember(logoAsset) { ComposeTokens.loadFlutterAsset(context, logoAsset) }
    val hasBiometrics = payload["hasBiometrics"] as? Boolean ?: false
    val verifying = payload["verifying"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    var pin by remember { mutableStateOf("") }

    LaunchedEffect(errorMessage) {
        if (errorMessage.isNotEmpty()) pin = ""
    }

    fun appendDigit(d: String) {
        if (verifying || pin.length >= 4) return
        val next = pin + d
        pin = next
        if (next.length == 4) {
            onAction("verifyPin", mapOf("pin" to next))
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark))
            .statusBarsPadding()
            .navigationBarsPadding()
            .padding(horizontal = 24.dp, vertical = 20.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Spacer(Modifier.weight(0.5f))
        Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 4.dp) {
            Box(modifier = Modifier.size(64.dp).padding(10.dp), contentAlignment = Alignment.Center) {
                if (logoBmp != null) Image(logoBmp, contentDescription = appName, contentScale = ContentScale.Fit, modifier = Modifier.fillMaxSize())
            }
        }
        Spacer(Modifier.height(16.dp))
        Text("$appName is locked", color = ComposeTokens.primaryText(isDark), fontSize = 22.sp, fontWeight = FontWeight.Bold)
        Spacer(Modifier.height(4.dp))
        Text("Enter your 4-digit PIN to unlock.", color = ComposeTokens.secondaryText(isDark), fontSize = 13.5.sp)
        Spacer(Modifier.height(22.dp))

        // 4-dot PIN indicator
        Row(horizontalArrangement = Arrangement.spacedBy(14.dp)) {
            repeat(4) { idx ->
                val filled = idx < pin.length
                Box(
                    modifier = Modifier
                        .size(13.dp)
                        .clip(CircleShape)
                        .background(if (filled) accent else ComposeTokens.secondaryText(isDark).copy(alpha = 0.25f)),
                )
            }
        }

        if (errorMessage.isNotEmpty()) {
            Spacer(Modifier.height(12.dp))
            Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp, textAlign = TextAlign.Center)
        } else if (verifying) {
            Spacer(Modifier.height(12.dp))
            CircularProgressIndicator(modifier = Modifier.size(18.dp), strokeWidth = 2.dp, color = accent)
        }

        Spacer(Modifier.weight(0.6f))

        // Apple-calm circular keypad
        val rows = listOf(listOf("1", "2", "3"), listOf("4", "5", "6"), listOf("7", "8", "9"))
        Column(verticalArrangement = Arrangement.spacedBy(16.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            rows.forEach { row ->
                Row(horizontalArrangement = Arrangement.spacedBy(26.dp)) {
                    row.forEach { digit ->
                        KeypadCircle(digit, isDark) { appendDigit(digit) }
                    }
                }
            }
            Row(horizontalArrangement = Arrangement.spacedBy(26.dp), verticalAlignment = Alignment.CenterVertically) {
                Box(modifier = Modifier.size(72.dp), contentAlignment = Alignment.Center) {
                    if (hasBiometrics) {
                        IconButton(onClick = { onAction("biometric", emptyMap()) }, modifier = Modifier.size(56.dp)) {
                            Icon(Icons.Rounded.Fingerprint, contentDescription = "Biometrics", tint = accent, modifier = Modifier.size(30.dp))
                        }
                    }
                }
                KeypadCircle("0", isDark) { appendDigit("0") }
                Box(modifier = Modifier.size(72.dp), contentAlignment = Alignment.Center) {
                    IconButton(onClick = { if (pin.isNotEmpty() && !verifying) pin = pin.dropLast(1) }, modifier = Modifier.size(56.dp)) {
                        Icon(Icons.AutoMirrored.Rounded.Backspace, contentDescription = "Delete", tint = ComposeTokens.secondaryText(isDark), modifier = Modifier.size(22.dp))
                    }
                }
            }
        }

        Spacer(Modifier.weight(0.5f))
        Text("Sign out instead", color = ComposeTokens.secondaryText(isDark), fontSize = 13.5.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.clickable { onAction("signOut", emptyMap()) })
    }
}

@Composable
private fun KeypadCircle(digit: String, isDark: Boolean, onClick: () -> Unit) {
    SpringPressable(onClick = onClick) {
        Surface(
            shape = CircleShape,
            color = ComposeTokens.card(isDark),
            shadowElevation = if (isDark) 0.dp else 2.dp,
            modifier = Modifier.size(72.dp),
        ) {
            Box(contentAlignment = Alignment.Center) {
                Text(digit, color = ComposeTokens.primaryText(isDark), fontSize = 26.sp, fontWeight = FontWeight.Medium)
            }
        }
    }
}
