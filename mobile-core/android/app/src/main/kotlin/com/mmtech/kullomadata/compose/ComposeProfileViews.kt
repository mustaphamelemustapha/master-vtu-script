package com.mmtech.kullomadata.compose

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.KeyboardArrowRight
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun ComposeProfileScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val fullName = (payload["fullName"] as? String)?.ifBlank { "User" } ?: "User"
    val email = (payload["email"] as? String) ?: ""
    val avatarUrl = (payload["avatarUrl"] as? String) ?: ""
    val avatarBmp = rememberRemoteImageBitmap(avatarUrl)
    val initials = (payload["initials"] as? String)?.ifBlank { "U" } ?: "U"
    val roleBadge = (payload["roleBadge"] as? String) ?: ""
    val themeModeTitle = (payload["themeModeTitle"] as? String) ?: "System"
    val pushNotifications = payload["pushNotifications"] as? Boolean ?: true
    val isAdmin = payload["isAdmin"] as? Boolean ?: false
    val isAgent = payload["isAgent"] as? Boolean ?: false
    val enableAgentDashboard = payload["enableAgentDashboard"] as? Boolean ?: true
    val enableLeaderboard = payload["enableLeaderboard"] as? Boolean ?: true
    val enableAppLock = payload["enableAppLock"] as? Boolean ?: true

    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
        contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 16.dp, bottom = 104.dp),
        verticalArrangement = Arrangement.spacedBy(18.dp),
    ) {
        item {
            Text("Profile", color = ComposeTokens.primaryText(isDark), fontSize = 28.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(horizontal = 4.dp))
        }

        // Hero Card
        item {
            Surface(
                shape = RoundedCornerShape(22.dp),
                color = ComposeTokens.card(isDark),
                shadowElevation = if (isDark) 0.dp else 3.dp,
                modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(22.dp)).clickable { onAction("personalInfo", emptyMap()) },
            ) {
                Row(modifier = Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier.size(56.dp).clip(CircleShape).background(accent.copy(alpha = 0.14f)),
                        contentAlignment = Alignment.Center,
                    ) {
                        if (avatarBmp != null) {
                            Image(avatarBmp, contentDescription = fullName, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
                        } else {
                            Text(initials, color = accent, fontWeight = FontWeight.ExtraBold, fontSize = 20.sp)
                        }
                    }
                    Spacer(Modifier.width(14.dp))
                    Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            Text(fullName, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 17.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                            if (roleBadge.isNotEmpty()) {
                                Surface(shape = CircleShape, color = accent.copy(alpha = 0.13f)) {
                                    Text(roleBadge, color = accent, fontSize = 10.sp, fontWeight = FontWeight.ExtraBold, modifier = Modifier.padding(horizontal = 7.dp, vertical = 2.dp))
                                }
                            }
                        }
                        if (email.isNotEmpty()) Text(email, color = ComposeTokens.secondaryText(isDark), fontSize = 13.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                    }
                    Icon(Icons.AutoMirrored.Rounded.KeyboardArrowRight, contentDescription = null, tint = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f))
                }
            }
        }

        if (isAdmin) {
            item {
                ProfileSection("ADMIN TOOLS", isDark) {
                    ProfileNavRow("Manage Announcements", Icons.Rounded.Campaign, accent, isDark) { onAction("adminAnnouncements", emptyMap()) }
                    ProfileDivider(isDark)
                    ProfileNavRow("Manage Agents", Icons.Rounded.Groups, Color(0xFF8B5CF6), isDark) { onAction("adminAgents", emptyMap()) }
                    ProfileDivider(isDark)
                    ProfileNavRow("Create Promo Code", Icons.Rounded.LocalOffer, Color(0xFF10B981), isDark) { onAction("adminPromos", emptyMap()) }
                }
            }
        }

        item {
            ProfileSection("ACCOUNT", isDark) {
                ProfileNavRow("Personal Information", Icons.Rounded.PersonOutline, accent, isDark) { onAction("personalInfo", emptyMap()) }
                if (isAgent && enableAgentDashboard) {
                    ProfileDivider(isDark)
                    ProfileNavRow("Agent Dashboard", Icons.Rounded.WorkspacePremium, Color(0xFFF59E0B), isDark) { onAction("agentDashboard", emptyMap()) }
                }
                if (enableLeaderboard) {
                    ProfileDivider(isDark)
                    ProfileNavRow("Senior Men Board", Icons.Rounded.EmojiEvents, Color(0xFFF59E0B), isDark) { onAction("leaderboard", emptyMap()) }
                }
            }
        }

        item {
            ProfileSection("SECURITY & PREFERENCES", isDark) {
                ProfileNavRow("Security Center", Icons.Rounded.Shield, Color(0xFF10B981), isDark) { onAction("security", emptyMap()) }
                if (enableAppLock) {
                    ProfileDivider(isDark)
                    ProfileNavRow("Lockscreen & Biometrics", Icons.Rounded.Fingerprint, Color(0xFF6366F1), isDark) { onAction("lockscreen", emptyMap()) }
                }
                ProfileDivider(isDark)
                ProfileNavRow("Appearance", Icons.Rounded.Palette, Color(0xFFEC4899), isDark, trailingText = themeModeTitle) { onAction("appearance", emptyMap()) }
                ProfileDivider(isDark)
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 14.dp, vertical = 10.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    ProfileIconBox(Icons.Rounded.NotificationsActive, Color(0xFF0EA5E9), isDark)
                    Spacer(Modifier.width(12.dp))
                    Text("Push Notifications", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Medium, fontSize = 15.sp, modifier = Modifier.weight(1f))
                    Switch(checked = pushNotifications, onCheckedChange = { onAction("togglePush", mapOf("enabled" to it)) })
                }
            }
        }

        item {
            ProfileSection("COMMUNITY & SUPPORT", isDark) {
                ProfileNavRow("Help & Support", Icons.Rounded.SupportAgent, Color(0xFF10B981), isDark) { onAction("help", emptyMap()) }
                ProfileDivider(isDark)
                ProfileNavRow("WhatsApp Channel", Icons.Rounded.Forum, Color(0xFF22C55E), isDark) { onAction("whatsappChannel", emptyMap()) }
                ProfileDivider(isDark)
                ProfileNavRow("Instagram", Icons.Rounded.PhotoCamera, Color(0xFFE1306C), isDark) { onAction("instagram", emptyMap()) }
                ProfileDivider(isDark)
                ProfileNavRow("TikTok", Icons.Rounded.MusicNote, ComposeTokens.primaryText(isDark), isDark) { onAction("tiktok", emptyMap()) }
                ProfileDivider(isDark)
                ProfileNavRow("About", Icons.Rounded.Info, accent, isDark) { onAction("about", emptyMap()) }
            }
        }

        item {
            ProfileSection("SESSION", isDark) {
                ProfileNavRow("Delete Account", Icons.Rounded.DeleteOutline, ComposeTokens.danger, isDark, labelColor = ComposeTokens.danger) { onAction("deleteAccount", emptyMap()) }
                ProfileDivider(isDark)
                ProfileNavRow("Sign Out", Icons.Rounded.Logout, ComposeTokens.danger, isDark, labelColor = ComposeTokens.danger) { onAction("signOut", emptyMap()) }
            }
        }
    }
}

@Composable
private fun ProfileSection(title: String, isDark: Boolean, content: @Composable ColumnScope.() -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(title, color = ComposeTokens.secondaryText(isDark), fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp, modifier = Modifier.padding(horizontal = 4.dp))
        Surface(
            shape = RoundedCornerShape(20.dp),
            color = ComposeTokens.card(isDark),
            shadowElevation = if (isDark) 0.dp else 2.dp,
            modifier = Modifier.fillMaxWidth(),
        ) {
            Column(content = content)
        }
    }
}

@Composable
private fun ProfileIconBox(icon: ImageVector, color: Color, isDark: Boolean) {
    Box(
        modifier = Modifier.size(34.dp).clip(RoundedCornerShape(10.dp)).background(color.copy(alpha = if (isDark) 0.2f else 0.12f)),
        contentAlignment = Alignment.Center,
    ) {
        Icon(icon, contentDescription = null, tint = color, modifier = Modifier.size(18.dp))
    }
}

@Composable
private fun ProfileNavRow(
    label: String,
    icon: ImageVector,
    color: Color,
    isDark: Boolean,
    trailingText: String = "",
    labelColor: Color? = null,
    onClick: () -> Unit,
) {
    Row(
        modifier = Modifier.fillMaxWidth().clickable { onClick() }.padding(horizontal = 14.dp, vertical = 13.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        ProfileIconBox(icon, color, isDark)
        Spacer(Modifier.width(12.dp))
        Text(label, color = labelColor ?: ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Medium, fontSize = 15.sp, modifier = Modifier.weight(1f))
        if (trailingText.isNotEmpty()) {
            Text(trailingText, color = ComposeTokens.secondaryText(isDark), fontSize = 13.5.sp)
            Spacer(Modifier.width(4.dp))
        }
        Icon(Icons.AutoMirrored.Rounded.KeyboardArrowRight, contentDescription = null, tint = ComposeTokens.secondaryText(isDark).copy(alpha = 0.45f))
    }
}

@Composable
private fun ProfileDivider(isDark: Boolean) {
    HorizontalDivider(modifier = Modifier.padding(start = 60.dp), color = ComposeTokens.stroke(isDark))
}

@Composable
fun ComposeAgentDashboardScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val monthData = (payload["monthDataLabel"] as? String) ?: "0 GB"
    val monthAirtime = (payload["monthAirtimeLabel"] as? String) ?: "₦0"
    val status = (payload["agentStatus"] as? String) ?: "Active"

    @Suppress("UNCHECKED_CAST")
    val campaigns = (payload["campaigns"] as? List<Map<String, Any?>>) ?: emptyList()

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = "Agent Dashboard", subtitle = status, isDark = isDark, onBack = { onAction("back", emptyMap()) })
        LazyColumn(
            modifier = Modifier.weight(1f),
            contentPadding = PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp),
        ) {
            item {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    Surface(shape = RoundedCornerShape(18.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 2.dp, modifier = Modifier.weight(1f)) {
                        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text("MONTH DATA", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                            Text(monthData, color = accent, fontSize = 20.sp, fontWeight = FontWeight.ExtraBold)
                        }
                    }
                    Surface(shape = RoundedCornerShape(18.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 2.dp, modifier = Modifier.weight(1f)) {
                        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text("MONTH AIRTIME", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                            Text(monthAirtime, color = ComposeTokens.emerald, fontSize = 20.sp, fontWeight = FontWeight.ExtraBold)
                        }
                    }
                }
            }

            items(campaigns) { c ->
                val id = (c["id"] as? Number)?.toInt() ?: 0
                val title = (c["title"] as? String) ?: "Campaign"
                val reward = (c["rewardFormatted"] as? String) ?: ""
                val progress = ((c["progress"] as? Number)?.toFloat() ?: 0f).coerceIn(0f, 1f)
                val progressLabel = (c["progressLabel"] as? String) ?: ""
                val isQualified = c["isQualified"] as? Boolean ?: false
                val isClaimed = c["isClaimed"] as? Boolean ?: false

                Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 2.dp, modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text(title, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 15.5.sp, modifier = Modifier.weight(1f))
                            Text(reward, color = accent, fontWeight = FontWeight.ExtraBold, fontSize = 14.5.sp)
                        }
                        LinearProgressIndicator(progress = { progress }, color = accent, trackColor = accent.copy(alpha = 0.14f), modifier = Modifier.fillMaxWidth().height(7.dp).clip(CircleShape))
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text(progressLabel, color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp, modifier = Modifier.weight(1f))
                            if (isQualified && !isClaimed) {
                                SpringPressable(
                                    onClick = { onAction("claimReward", mapOf("campaignId" to id)) },
                                    modifier = Modifier.clip(CircleShape).background(ComposeTokens.emerald).padding(horizontal = 14.dp, vertical = 6.dp),
                                ) {
                                    Text("Claim", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                                }
                            } else if (isClaimed) {
                                Text("Claimed", color = ComposeTokens.emerald, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun ComposePersonalInfoScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val fullName = (payload["fullName"] as? String) ?: ""
    val email = (payload["email"] as? String) ?: ""
    val phone = (payload["phone"] as? String) ?: ""
    val stateName = (payload["stateName"] as? String) ?: ""
    val avatarUrl = (payload["avatarUrl"] as? String) ?: ""
    val avatarBmp = rememberRemoteImageBitmap(avatarUrl)
    val saving = payload["saving"] as? Boolean ?: false
    val uploadingImage = payload["uploadingImage"] as? Boolean ?: false

    var localName by remember(fullName) { mutableStateOf(fullName) }

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = "Personal Information", isDark = isDark, onBack = { onAction("back", emptyMap()) })
        LazyColumn(modifier = Modifier.weight(1f), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
            item {
                Column(
                    modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    Box(
                        modifier = Modifier.size(92.dp).clickable(enabled = !uploadingImage) { onAction("pickImage", emptyMap()) },
                        contentAlignment = Alignment.Center,
                    ) {
                        Box(
                            modifier = Modifier.size(88.dp).clip(CircleShape).background(accent.copy(alpha = 0.14f)),
                            contentAlignment = Alignment.Center,
                        ) {
                            if (uploadingImage) {
                                CircularProgressIndicator(color = accent, modifier = Modifier.size(28.dp), strokeWidth = 2.5.dp)
                            } else if (avatarBmp != null) {
                                Image(avatarBmp, contentDescription = fullName, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
                            } else {
                                Text(
                                    text = fullName.trim().split(" ").filter { it.isNotEmpty() }.take(2).joinToString("") { it.take(1).uppercase() }.ifEmpty { "U" },
                                    color = accent,
                                    fontWeight = FontWeight.ExtraBold,
                                    fontSize = 28.sp,
                                )
                            }
                        }
                        Surface(
                            shape = CircleShape,
                            color = accent,
                            border = BorderStroke(2.dp, ComposeTokens.bg(isDark)),
                            modifier = Modifier.align(Alignment.BottomEnd).size(28.dp),
                        ) {
                            Box(contentAlignment = Alignment.Center) {
                                Icon(Icons.Rounded.CameraAlt, contentDescription = "Upload photo", tint = Color.White, modifier = Modifier.size(14.dp))
                            }
                        }
                    }
                    Text(
                        text = if (uploadingImage) "Uploading photo..." else "Tap to change profile photo",
                        color = accent,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.SemiBold,
                        modifier = Modifier.clickable(enabled = !uploadingImage) { onAction("pickImage", emptyMap()) },
                    )
                }
            }

            item {
                Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 2.dp, modifier = Modifier.fillMaxWidth()) {
                    Column {
                        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text("FULL NAME", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                            BasicTextField(
                                value = localName,
                                onValueChange = {
                                    localName = it
                                    onAction("nameChanged", mapOf("fullName" to it))
                                },
                                singleLine = true,
                                textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 16.sp, fontWeight = FontWeight.SemiBold),
                                cursorBrush = SolidColor(accent),
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text("EMAIL", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                            Text(email.ifBlank { "—" }, color = ComposeTokens.secondaryText(isDark), fontSize = 15.5.sp)
                        }
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text("PHONE", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                            Text(phone.ifBlank { "—" }, color = ComposeTokens.secondaryText(isDark), fontSize = 15.5.sp)
                        }
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        Row(
                            modifier = Modifier.fillMaxWidth().clickable { onAction("selectState", emptyMap()) }.padding(16.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                Text("STATE", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                                Text(stateName.ifBlank { "Select state" }, color = ComposeTokens.primaryText(isDark), fontSize = 15.5.sp, fontWeight = FontWeight.SemiBold)
                            }
                            Icon(Icons.AutoMirrored.Rounded.KeyboardArrowRight, contentDescription = null, tint = ComposeTokens.secondaryText(isDark))
                        }
                    }
                }
            }

            item {
                PrimaryCapsuleButton(
                    label = if (saving) "Saving..." else "Save Changes",
                    accent = accent,
                    loading = saving,
                    onClick = { onAction("save", emptyMap()) },
                )
            }
        }
    }
}

@Composable
fun ComposeLockscreenScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val appLockEnabled = payload["appLockEnabled"] as? Boolean ?: false
    val txAuthEnabled = payload["txAuthEnabled"] as? Boolean ?: false
    val bioLabel = (payload["biometricLabel"] as? String) ?: "Biometrics"

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = "Lockscreen & Biometrics", isDark = isDark, onBack = { onAction("back", emptyMap()) })
        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
            ProfileSection("SECURITY", isDark) {
                Row(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text("App Lock ($bioLabel)", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                        Text("Require authentication when opening app", color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp)
                    }
                    Switch(checked = appLockEnabled, onCheckedChange = { onAction("toggleAppLock", mapOf("enabled" to it)) })
                }
                ProfileDivider(isDark)
                Row(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text("Pay with $bioLabel", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                        Text("Confirm purchases using biometrics", color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp)
                    }
                    Switch(checked = txAuthEnabled, onCheckedChange = { onAction("toggleTxAuth", mapOf("enabled" to it)) })
                }
                ProfileDivider(isDark)
                ProfileNavRow("Change Transaction PIN", Icons.Rounded.Pin, accent, isDark) { onAction("managePin", emptyMap()) }
            }
        }
    }
}

@Composable
fun ComposeSecurityScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val isPinSet = payload["isPinSet"] as? Boolean ?: true

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = "Security Center", isDark = isDark, onBack = { onAction("back", emptyMap()) })
        Column(modifier = Modifier.padding(16.dp)) {
            ProfileSection("CREDENTIALS", isDark) {
                ProfileNavRow("Change Password", Icons.Rounded.Lock, accent, isDark) { onAction("changePassword", emptyMap()) }
                ProfileDivider(isDark)
                ProfileNavRow(if (isPinSet) "Change Transaction PIN" else "Set Transaction PIN", Icons.Rounded.Pin, Color(0xFF10B981), isDark) { onAction("managePin", emptyMap()) }
            }
        }
    }
}

@Composable
fun ComposeAboutScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val context = LocalContext.current
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val appName = (payload["appName"] as? String) ?: "MELE DATA"
    val version = (payload["version"] as? String) ?: "1.0.0"
    val buildNumber = (payload["buildNumber"] as? String) ?: "1"
    val logoAsset = (payload["logoAsset"] as? String) ?: ""
    val logoBmp = remember(logoAsset) { ComposeTokens.loadFlutterAsset(context, logoAsset) }
    val cacBmp = remember { ComposeTokens.loadFlutterAsset(context, "assets/brand/cac_logo.jpg") }

    Column(modifier = Modifier.fillMaxSize().background(ComposeTokens.bg(isDark))) {
        ComposeSubpageHeader(title = "About", isDark = isDark, onBack = { onAction("back", emptyMap()) })
        LazyColumn(
            modifier = Modifier.weight(1f),
            contentPadding = PaddingValues(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(18.dp),
        ) {
            item {
                Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.padding(vertical = 12.dp)) {
                    if (logoBmp != null) {
                        Image(logoBmp, contentDescription = appName, contentScale = ContentScale.Fit, modifier = Modifier.size(72.dp).clip(RoundedCornerShape(18.dp)))
                    }
                    Text(appName, color = ComposeTokens.primaryText(isDark), fontSize = 22.sp, fontWeight = FontWeight.Bold)
                    Surface(shape = CircleShape, color = accent.copy(alpha = 0.12f)) {
                        Text("v$version (Build $buildNumber)", color = accent, fontSize = 13.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(horizontal = 12.dp, vertical = 5.dp))
                    }
                }
            }

            item {
                Surface(shape = RoundedCornerShape(20.dp), color = ComposeTokens.card(isDark), shadowElevation = if (isDark) 0.dp else 2.dp, modifier = Modifier.fillMaxWidth()) {
                    Column {
                        Row(modifier = Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text("Status", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Medium, fontSize = 15.sp, modifier = Modifier.weight(1f))
                            Text("Up to date", color = ComposeTokens.emerald, fontWeight = FontWeight.SemiBold, fontSize = 14.sp)
                        }
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        AboutLinkRow("Privacy Policy", isDark) { onAction("privacy", emptyMap()) }
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        AboutLinkRow("Terms of Service", isDark) { onAction("terms", emptyMap()) }
                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = ComposeTokens.stroke(isDark))
                        AboutLinkRow("Contact Support", isDark) { onAction("support", emptyMap()) }
                    }
                }
            }

            if (cacBmp != null) {
                item {
                    Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("Certified by", color = ComposeTokens.secondaryText(isDark), fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                        Surface(shape = RoundedCornerShape(16.dp), color = Color.White, shadowElevation = 2.dp) {
                            Image(cacBmp, contentDescription = "CAC", contentScale = ContentScale.Fit, modifier = Modifier.height(58.dp).padding(horizontal = 18.dp, vertical = 10.dp))
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun AboutLinkRow(label: String, isDark: Boolean, onClick: () -> Unit) {
    Row(modifier = Modifier.fillMaxWidth().clickable { onClick() }.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
        Text(label, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Medium, fontSize = 15.sp, modifier = Modifier.weight(1f))
        Icon(Icons.AutoMirrored.Rounded.KeyboardArrowRight, contentDescription = null, tint = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f))
    }
}
