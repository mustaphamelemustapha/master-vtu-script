package com.mmtech.kullomadata.compose

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.graphics.BitmapFactory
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
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Send
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.net.URL

private data class HomeQuickService(
    val label: String,
    val icon: ImageVector,
    val color: Color,
    val action: String,
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ComposeHomeScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
    onRefresh: () -> Unit,
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val appName = (payload["appName"] as? String)?.ifBlank { "MELE DATA" } ?: "MELE DATA"
    val firstName = (payload["firstName"] as? String)?.ifBlank { "User" } ?: "User"
    val initials = (payload["initials"] as? String)?.ifBlank { "U" } ?: "U"
    val profileImageUrl = (payload["profileImageUrl"] as? String) ?: ""
    val avatarBmp = rememberRemoteImageBitmap(profileImageUrl)
    val roleBadge = (payload["roleBadge"] as? String) ?: ""
    val balanceFormatted = (payload["balanceFormatted"] as? String) ?: "₦0.00"
    val hideBalance = payload["hideBalance"] as? Boolean ?: false
    val updateBannerTitle = (payload["updateBannerTitle"] as? String) ?: ""
    val updateBannerMessage = (payload["updateBannerMessage"] as? String) ?: ""
    val unreadCount = (payload["unreadCount"] as? Number)?.toInt() ?: 0

    @Suppress("UNCHECKED_CAST")
    val accounts = (payload["accounts"] as? List<Map<String, Any?>>) ?: emptyList()

    @Suppress("UNCHECKED_CAST")
    val transactions = (payload["transactions"] as? List<Map<String, Any?>>) ?: emptyList()

    val enableData = payload["enableData"] as? Boolean ?: true
    val enableAirtime = payload["enableAirtime"] as? Boolean ?: true
    val enableElectricity = payload["enableElectricity"] as? Boolean ?: true
    val enableCableTv = payload["enableCableTv"] as? Boolean ?: true
    val enableReferrals = payload["enableReferrals"] as? Boolean ?: true
    val enableOpayFund = payload["enableOpayFund"] as? Boolean ?: true
    val headerNoticeId = (payload["headerNoticeId"] as? String) ?: ""
    val headerNoticeTitle = (payload["headerNoticeTitle"] as? String) ?: ""
    val headerNoticeMessage = (payload["headerNoticeMessage"] as? String) ?: ""
    val headerNoticeLevel = (payload["headerNoticeLevel"] as? String) ?: "info"

    @Suppress("UNCHECKED_CAST")
    val banners = (payload["banners"] as? List<Map<String, Any?>>) ?: emptyList()

    val roleSubtitle = when (roleBadge.uppercase()) {
        "DEV" -> "$appName Developer"
        "AGENT" -> "$appName Agent"
        "ADMIN" -> "$appName Admin"
        else -> "$appName Member"
    }

    val services = remember(enableData, enableAirtime, enableElectricity, enableCableTv) {
        buildList {
            if (enableData) add(HomeQuickService("Data", Icons.Rounded.Wifi, Color(0xFF0B63F6), "openData"))
            if (enableAirtime) add(HomeQuickService("Airtime", Icons.Rounded.PhoneAndroid, Color(0xFF10B981), "openAirtime"))
            if (enableElectricity) add(HomeQuickService("Electricity", Icons.Rounded.Bolt, Color(0xFFF59E0B), "openElectricity"))
            if (enableCableTv) add(HomeQuickService("Cable TV", Icons.Rounded.Tv, Color(0xFF8B5CF6), "openCable"))
        }
    }

    var accountIndex by remember { mutableIntStateOf(0) }
    var copiedAcc by remember { mutableStateOf(false) }
    var refreshing by remember { mutableStateOf(false) }

    val safeAccIdx = if (accounts.isEmpty()) 0 else accountIndex % accounts.size
    val activeAcc = accounts.getOrNull(safeAccIdx)
    val activeBank = (activeAcc?.get("bank_name") as? String)
        ?: (activeAcc?.get("bankName") as? String)
        ?: "Bank"
    val activeAccNum = (activeAcc?.get("account_number") as? String)
        ?: (activeAcc?.get("accountNumber") as? String)
        ?: ""

    fun formatSpacedAccount(raw: String): String {
        val clean = raw.filter { it.isDigit() }
        return if (clean.length == 10) {
            "${clean.substring(0, 3)}  ${clean.substring(3, 6)}  ${clean.substring(6, 10)}"
        } else {
            raw
        }
    }

    PullToRefreshBox(
        isRefreshing = refreshing,
        onRefresh = {
            refreshing = true
            onRefresh()
            scope.launch {
                delay(700)
                refreshing = false
            }
        },
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 10.dp, bottom = 100.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp),
        ) {
            // 1. Calm Profile Greeting Header (1:1 with iPhone)
            item {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    SpringPressable(onClick = { onAction("openProfile", emptyMap()) }) {
                        Surface(
                            modifier = Modifier.size(44.dp),
                            shape = CircleShape,
                            color = accent.copy(alpha = 0.14f),
                            border = BorderStroke(1.5.dp, ComposeTokens.card(isDark)),
                        ) {
                            Box(contentAlignment = Alignment.Center) {
                                if (avatarBmp != null) {
                                    Image(
                                        bitmap = avatarBmp,
                                        contentDescription = firstName,
                                        contentScale = ContentScale.Crop,
                                        modifier = Modifier.fillMaxSize(),
                                    )
                                } else {
                                    Text(
                                        text = initials,
                                        color = accent,
                                        fontSize = 15.sp,
                                        fontWeight = FontWeight.Bold,
                                    )
                                }
                            }
                        }
                    }
                    Spacer(Modifier.width(12.dp))
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "Hi, $firstName",
                            color = ComposeTokens.primaryText(isDark),
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Bold,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(5.dp),
                        ) {
                            Text(
                                text = roleSubtitle,
                                color = ComposeTokens.secondaryText(isDark),
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Medium,
                            )
                            Icon(
                                imageVector = Icons.Rounded.Verified,
                                contentDescription = null,
                                tint = accent,
                                modifier = Modifier.size(13.dp),
                            )
                            if (roleBadge.isNotEmpty()) {
                                Surface(
                                    shape = RoundedCornerShape(6.dp),
                                    color = if (isDark) Color.White.copy(alpha = 0.10f) else Color(0xFFE2E8F0).copy(alpha = 0.7f),
                                ) {
                                    Text(
                                        text = roleBadge,
                                        color = ComposeTokens.secondaryText(isDark),
                                        fontSize = 9.5.sp,
                                        fontWeight = FontWeight.ExtraBold,
                                        modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp),
                                    )
                                }
                            }
                        }
                    }

                    Surface(
                        modifier = Modifier
                            .size(40.dp)
                            .clip(CircleShape)
                            .clickable { onAction("openNotifications", emptyMap()) },
                        shape = CircleShape,
                        color = ComposeTokens.card(isDark),
                        border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            Icon(
                                imageVector = Icons.Rounded.Notifications,
                                contentDescription = "Notifications",
                                tint = ComposeTokens.primaryText(isDark),
                                modifier = Modifier.size(19.dp),
                            )
                            if (unreadCount > 0) {
                                Box(
                                    modifier = Modifier
                                        .align(Alignment.TopEnd)
                                        .padding(8.dp)
                                        .size(8.dp)
                                        .clip(CircleShape)
                                        .background(ComposeTokens.danger),
                                )
                            }
                        }
                    }
                }
            }

            // Optional Update Banner
            if (updateBannerTitle.isNotEmpty()) {
                item {
                    CalmCard(
                        isDark = isDark,
                        borderColor = accent.copy(alpha = 0.25f),
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { onAction("openUpdate", emptyMap()) },
                    ) {
                        Row(
                            modifier = Modifier.padding(14.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Icon(Icons.Rounded.SystemUpdate, contentDescription = null, tint = accent)
                            Spacer(Modifier.width(10.dp))
                            Column(modifier = Modifier.weight(1f)) {
                                Text(updateBannerTitle, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 14.sp)
                                Text(updateBannerMessage, color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp)
                            }
                            IconButton(onClick = { onAction("dismissUpdateBanner", emptyMap()) }) {
                                Icon(Icons.Rounded.Close, contentDescription = "Dismiss", tint = ComposeTokens.secondaryText(isDark), modifier = Modifier.size(18.dp))
                            }
                        }
                    }
                }
            }

            // Header Announcement Bar (for normal text announcements without banner image)
            if (headerNoticeTitle.isNotEmpty() || headerNoticeMessage.isNotEmpty()) {
                item {
                    val noticeColor = when (headerNoticeLevel.lowercase()) {
                        "success" -> ComposeTokens.emerald
                        "warning" -> Color(0xFFD97706)
                        "critical" -> ComposeTokens.danger
                        else -> accent
                    }
                    Surface(
                        shape = RoundedCornerShape(16.dp),
                        color = noticeColor.copy(alpha = if (isDark) 0.16f else 0.08f),
                        border = BorderStroke(1.dp, noticeColor.copy(alpha = 0.28f)),
                        shadowElevation = 0.dp,
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Row(
                            modifier = Modifier.padding(start = 12.dp, end = 4.dp, top = 10.dp, bottom = 10.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(32.dp)
                                    .clip(RoundedCornerShape(10.dp))
                                    .background(noticeColor.copy(alpha = 0.14f)),
                                contentAlignment = Alignment.Center,
                            ) {
                                Icon(Icons.Rounded.Campaign, contentDescription = null, tint = noticeColor, modifier = Modifier.size(18.dp))
                            }
                            Spacer(Modifier.width(10.dp))
                            Column(modifier = Modifier.weight(1f)) {
                                if (headerNoticeTitle.isNotEmpty()) {
                                    Text(
                                        text = headerNoticeTitle,
                                        color = ComposeTokens.primaryText(isDark),
                                        fontWeight = FontWeight.Bold,
                                        fontSize = 13.sp,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                    )
                                }
                                if (headerNoticeMessage.isNotEmpty()) {
                                    Text(
                                        text = headerNoticeMessage,
                                        color = ComposeTokens.secondaryText(isDark),
                                        fontSize = 12.sp,
                                        maxLines = 2,
                                        overflow = TextOverflow.Ellipsis,
                                    )
                                }
                            }
                            if (headerNoticeId.isNotEmpty()) {
                                IconButton(
                                    onClick = { onAction("dismissHeaderNotice", mapOf("id" to headerNoticeId)) },
                                    modifier = Modifier.size(30.dp),
                                ) {
                                    Icon(Icons.Rounded.Close, contentDescription = "Dismiss", tint = ComposeTokens.secondaryText(isDark), modifier = Modifier.size(15.dp))
                                }
                            }
                        }
                    }
                }
            }

            // 2. Apple-Grade Balance + Virtual Account Card (1:1 with iPhone)
            item {
                Surface(
                    shape = RoundedCornerShape(24.dp),
                    color = ComposeTokens.card(isDark),
                    border = if (isDark) BorderStroke(1.dp, ComposeTokens.stroke(isDark)) else null,
                    shadowElevation = 0.dp,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Box(
                        modifier = Modifier
                            .background(
                                Brush.verticalGradient(
                                    colors = if (isDark) {
                                        listOf(accent.copy(alpha = 0.16f), Color.Transparent)
                                    } else {
                                        listOf(Color(0xFFF6F9FF), Color.White)
                                    },
                                ),
                            )
                            .padding(18.dp),
                    ) {
                        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(6.dp),
                            ) {
                                Text(
                                    text = "AVAILABLE BALANCE",
                                    color = ComposeTokens.secondaryText(isDark),
                                    fontSize = 10.5.sp,
                                    fontWeight = FontWeight.Bold,
                                    letterSpacing = 0.8.sp,
                                )
                                Icon(
                                    imageVector = if (hideBalance) Icons.Rounded.VisibilityOff else Icons.Rounded.Visibility,
                                    contentDescription = "Toggle balance",
                                    tint = ComposeTokens.secondaryText(isDark),
                                    modifier = Modifier
                                        .size(16.dp)
                                        .clickable { onAction("toggleHideBalance", emptyMap()) },
                                )
                            }

                            Text(
                                text = if (hideBalance) "₦ ••••••" else balanceFormatted,
                                color = ComposeTokens.primaryText(isDark),
                                fontSize = 32.sp,
                                fontWeight = FontWeight.ExtraBold,
                                letterSpacing = (-0.6).sp,
                            )

                            // Embedded Virtual Account Sub-Card
                            if (accounts.isNotEmpty() && activeAccNum.isNotEmpty()) {
                                Surface(
                                    shape = RoundedCornerShape(16.dp),
                                    color = if (isDark) Color(0xFF1E293B) else Color(0xFFF3F6FB),
                                    modifier = Modifier.fillMaxWidth(),
                                ) {
                                    Column(
                                        modifier = Modifier.padding(14.dp),
                                        verticalArrangement = Arrangement.spacedBy(8.dp),
                                    ) {
                                        Row(
                                            modifier = Modifier.fillMaxWidth(),
                                            verticalAlignment = Alignment.CenterVertically,
                                        ) {
                                            Column(modifier = Modifier.weight(1f)) {
                                                Text(
                                                    text = "VIRTUAL ACCOUNT NUMBER",
                                                    color = ComposeTokens.secondaryText(isDark),
                                                    fontSize = 9.5.sp,
                                                    fontWeight = FontWeight.Bold,
                                                    letterSpacing = 0.6.sp,
                                                )
                                                Spacer(Modifier.height(3.dp))
                                                Row(
                                                    verticalAlignment = Alignment.CenterVertically,
                                                    horizontalArrangement = Arrangement.spacedBy(6.dp),
                                                    modifier = Modifier.clickable {
                                                        val cm = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                                                        cm.setPrimaryClip(ClipData.newPlainText("Account", activeAccNum))
                                                        copiedAcc = true
                                                    },
                                                ) {
                                                    Text(
                                                        text = formatSpacedAccount(activeAccNum),
                                                        color = ComposeTokens.primaryText(isDark),
                                                        fontSize = 18.sp,
                                                        fontWeight = FontWeight.ExtraBold,
                                                    )
                                                    Icon(
                                                        imageVector = if (copiedAcc) Icons.Rounded.Check else Icons.Rounded.ContentCopy,
                                                        contentDescription = "Copy",
                                                        tint = if (copiedAcc) ComposeTokens.emerald else accent,
                                                        modifier = Modifier.size(15.dp),
                                                    )
                                                }
                                            }

                                            Surface(
                                                shape = CircleShape,
                                                color = Color(0xFF8B5CF6).copy(alpha = 0.12f),
                                                modifier = Modifier.clickable {
                                                    if (accounts.size > 1) {
                                                        accountIndex = (accountIndex + 1) % accounts.size
                                                        copiedAcc = false
                                                    } else {
                                                        onAction("openFundWallet", emptyMap())
                                                    }
                                                },
                                            ) {
                                                Row(
                                                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 5.dp),
                                                    verticalAlignment = Alignment.CenterVertically,
                                                    horizontalArrangement = Arrangement.spacedBy(4.dp),
                                                ) {
                                                    Text(
                                                        text = activeBank,
                                                        color = Color(0xFF7C3AED),
                                                        fontSize = 11.5.sp,
                                                        fontWeight = FontWeight.Bold,
                                                    )
                                                    if (accounts.size > 1) {
                                                        Icon(
                                                            imageVector = Icons.Rounded.SwapHoriz,
                                                            contentDescription = "Switch bank",
                                                            tint = Color(0xFF7C3AED),
                                                            modifier = Modifier.size(13.dp),
                                                        )
                                                    }
                                                }
                                            }
                                        }

                                        HorizontalDivider(color = ComposeTokens.stroke(isDark))

                                        Row(
                                            modifier = Modifier
                                                .fillMaxWidth()
                                                .clickable { onAction("openFundWallet", emptyMap()) },
                                            verticalAlignment = Alignment.CenterVertically,
                                        ) {
                                            Text(
                                                text = "BANK: $activeBank",
                                                color = ComposeTokens.secondaryText(isDark),
                                                fontSize = 11.sp,
                                                fontWeight = FontWeight.Bold,
                                            )
                                            Spacer(Modifier.weight(1f))
                                            Text(
                                                text = "All banks (${accounts.size}) →",
                                                color = accent,
                                                fontSize = 11.5.sp,
                                                fontWeight = FontWeight.Bold,
                                            )
                                        }
                                    }
                                }
                            } else {
                                Surface(
                                    shape = RoundedCornerShape(12.dp),
                                    color = accent.copy(alpha = 0.08f),
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .clickable { onAction("activateAccount", emptyMap()) },
                                ) {
                                    Row(
                                        modifier = Modifier.padding(horizontal = 12.dp, vertical = 10.dp),
                                        verticalAlignment = Alignment.CenterVertically,
                                    ) {
                                        Icon(Icons.Rounded.AccountBalance, contentDescription = null, tint = accent, modifier = Modifier.size(16.dp))
                                        Spacer(Modifier.width(8.dp))
                                        Text(
                                            "Generate dedicated bank account",
                                            color = accent,
                                            fontSize = 12.5.sp,
                                            fontWeight = FontWeight.SemiBold,
                                        )
                                    }
                                }
                            }

                            // Action Buttons (+ Add Money / Transfer / OPay)
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.spacedBy(8.dp),
                            ) {
                                SpringPressable(
                                    onClick = { onAction("openFundWallet", emptyMap()) },
                                    modifier = Modifier
                                        .weight(1.1f)
                                        .height(46.dp)
                                        .clip(CircleShape)
                                        .background(accent),
                                ) {
                                    Row(
                                        modifier = Modifier.fillMaxSize(),
                                        horizontalArrangement = Arrangement.Center,
                                        verticalAlignment = Alignment.CenterVertically,
                                    ) {
                                        Icon(Icons.Rounded.Add, contentDescription = null, tint = Color.White, modifier = Modifier.size(16.dp))
                                        Spacer(Modifier.width(4.dp))
                                        Text("Add Money", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 13.sp, maxLines = 1)
                                    }
                                }

                                SpringPressable(
                                    onClick = { onAction("openTransfer", emptyMap()) },
                                    modifier = Modifier
                                        .weight(1f)
                                        .height(46.dp)
                                        .clip(CircleShape)
                                        .background(if (isDark) Color.White.copy(alpha = 0.08f) else accent.copy(alpha = 0.10f)),
                                ) {
                                    Row(
                                        modifier = Modifier.fillMaxSize(),
                                        horizontalArrangement = Arrangement.Center,
                                        verticalAlignment = Alignment.CenterVertically,
                                    ) {
                                        Icon(Icons.AutoMirrored.Rounded.Send, contentDescription = null, tint = accent, modifier = Modifier.size(14.dp))
                                        Spacer(Modifier.width(4.dp))
                                        Text("Transfer", color = accent, fontWeight = FontWeight.Bold, fontSize = 13.sp, maxLines = 1)
                                    }
                                }

                                if (enableOpayFund) {
                                    SpringPressable(
                                        onClick = { onAction("openOpayFund", emptyMap()) },
                                        modifier = Modifier
                                            .weight(0.95f)
                                            .height(46.dp)
                                            .clip(CircleShape)
                                            .background(if (isDark) Color.White.copy(alpha = 0.08f) else Color(0xFF00C48C).copy(alpha = 0.10f)),
                                    ) {
                                        Box(modifier = Modifier.fillMaxSize()) {
                                            Row(
                                                modifier = Modifier.fillMaxSize(),
                                                horizontalArrangement = Arrangement.Center,
                                                verticalAlignment = Alignment.CenterVertically,
                                            ) {
                                                OpayLogoMark(
                                                    size = 16.dp,
                                                    textColor = if (isDark) Color.White else Color(0xFF0E1B3A),
                                                )
                                            }
                                            Box(
                                                modifier = Modifier
                                                    .align(Alignment.TopEnd)
                                                    .padding(top = 6.dp, end = 8.dp)
                                                    .size(6.dp)
                                                    .clip(CircleShape)
                                                    .background(accent),
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 3. Single Clean 4-Item Quick Services Row (1:1 with iPhone)
            if (services.isNotEmpty()) {
                item {
                    Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = ComposeTokens.card(isDark),
                        border = if (isDark) BorderStroke(1.dp, ComposeTokens.stroke(isDark)) else null,
                        shadowElevation = 0.dp,
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(horizontal = 12.dp, vertical = 14.dp),
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                        ) {
                            services.forEach { svc ->
                                SpringPressable(
                                    onClick = { onAction(svc.action, emptyMap()) },
                                    modifier = Modifier.weight(1f),
                                ) {
                                    Column(
                                        horizontalAlignment = Alignment.CenterHorizontally,
                                        verticalArrangement = Arrangement.spacedBy(7.dp),
                                        modifier = Modifier.fillMaxWidth(),
                                    ) {
                                        Box(
                                            modifier = Modifier
                                                .size(46.dp)
                                                .clip(RoundedCornerShape(14.dp))
                                                .background(svc.color.copy(alpha = if (isDark) 0.18f else 0.11f)),
                                            contentAlignment = Alignment.Center,
                                        ) {
                                            Icon(svc.icon, contentDescription = svc.label, tint = svc.color, modifier = Modifier.size(22.dp))
                                        }
                                        Text(
                                            text = svc.label,
                                            color = ComposeTokens.primaryText(isDark),
                                            fontSize = 12.sp,
                                            fontWeight = FontWeight.SemiBold,
                                            maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 4. Invite Friends Banner (1:1 with iPhone)
            if (enableReferrals) {
                item {
                    Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = ComposeTokens.card(isDark),
                        border = if (isDark) BorderStroke(1.dp, ComposeTokens.stroke(isDark)) else null,
                        shadowElevation = 0.dp,
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(horizontal = 14.dp, vertical = 12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(38.dp)
                                    .clip(RoundedCornerShape(11.dp))
                                    .background(accent.copy(alpha = 0.12f)),
                                contentAlignment = Alignment.Center,
                            ) {
                                Icon(Icons.Rounded.GroupAdd, contentDescription = null, tint = accent, modifier = Modifier.size(19.dp))
                            }
                            Spacer(Modifier.width(12.dp))
                            Column(modifier = Modifier.weight(1f)) {
                                Text("Invite friends &", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 13.5.sp)
                                Text("earn bonus", color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp)
                            }
                            SpringPressable(
                                onClick = { onAction("shareReferral", emptyMap()) },
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(accent)
                                    .padding(horizontal = 14.dp, vertical = 8.dp),
                            ) {
                                Text("Share Link", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 12.5.sp)
                            }
                        }
                    }
                }
            }

            // 4b. Admin-Managed Animated Promo Banner Carousel
            if (banners.isNotEmpty()) {
                item {
                    HomeBannerCarousel(
                        banners = banners,
                        accent = accent,
                        isDark = isDark,
                        onTapBanner = { banner ->
                            onAction("openBanner", banner)
                        },
                    )
                }
            }

            // 5. Purchase History Header
            item {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 4.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = "Purchase History",
                        color = ComposeTokens.primaryText(isDark),
                        fontSize = 16.5.sp,
                        fontWeight = FontWeight.Bold,
                    )
                    Spacer(Modifier.weight(1f))
                    Text(
                        text = "View All",
                        color = accent,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.SemiBold,
                        modifier = Modifier.clickable { onAction("openHistory", emptyMap()) },
                    )
                }
            }

            if (transactions.isEmpty()) {
                item {
                    CalmCard(isDark = isDark, modifier = Modifier.fillMaxWidth()) {
                        Column(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(vertical = 28.dp, horizontal = 16.dp),
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.spacedBy(6.dp),
                        ) {
                            Icon(Icons.Rounded.ReceiptLong, contentDescription = null, tint = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f), modifier = Modifier.size(30.dp))
                            Text("No recent activity yet", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 14.5.sp)
                            Text("Your data, airtime, and bill payments will show here.", color = ComposeTokens.secondaryText(isDark), fontSize = 12.5.sp)
                        }
                    }
                }
            } else {
                items(transactions.take(6).size) { idx ->
                    val tx = transactions[idx]
                    val id = (tx["id"] as? String) ?: ""
                    val title = (tx["title"] as? String) ?: "Transaction"
                    val subtitle = (tx["subtitle"] as? String) ?: ""
                    val amount = (tx["amount"] as? String) ?: ""
                    val date = (tx["date"] as? String) ?: ""
                    val isCredit = tx["isCredit"] as? Boolean ?: false
                    val category = (tx["category"] as? String) ?: "general"

                    val (icon, iconColor) = when (category) {
                        "failed" -> Icons.Rounded.Cancel to ComposeTokens.danger
                        "pending" -> Icons.Rounded.Schedule to Color(0xFFD97706)
                        "data" -> Icons.Rounded.Wifi to Color(0xFF0B63F6)
                        "airtime" -> Icons.Rounded.PhoneAndroid to Color(0xFF10B981)
                        "electricity" -> Icons.Rounded.Bolt to Color(0xFFF59E0B)
                        "cable" -> Icons.Rounded.Tv to Color(0xFF8B5CF6)
                        "exam" -> Icons.Rounded.School to Color(0xFFEC4899)
                        else -> Icons.Rounded.SwapHoriz to accent
                    }

                    Surface(
                        shape = RoundedCornerShape(18.dp),
                        color = ComposeTokens.card(isDark),
                        border = if (isDark) BorderStroke(1.dp, ComposeTokens.stroke(isDark)) else null,
                        shadowElevation = 0.dp,
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(18.dp))
                            .clickable {
                                onAction(
                                    "openReceipt",
                                    mapOf("index" to idx, "id" to id),
                                )
                            },
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(horizontal = 14.dp, vertical = 12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(38.dp)
                                    .clip(CircleShape)
                                    .background(iconColor.copy(alpha = 0.12f)),
                                contentAlignment = Alignment.Center,
                            ) {
                                Icon(icon, contentDescription = null, tint = iconColor, modifier = Modifier.size(19.dp))
                            }
                            Spacer(Modifier.width(12.dp))
                            Column(modifier = Modifier.weight(1f)) {
                                Text(title, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 14.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                                Text(
                                    text = subtitle,
                                    color = ComposeTokens.secondaryText(isDark),
                                    fontSize = 12.sp,
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
                                )
                            }
                            Spacer(Modifier.width(8.dp))
                            Column(horizontalAlignment = Alignment.End) {
                                Text(
                                    text = amount,
                                    color = when {
                                        category == "failed" -> ComposeTokens.danger
                                        category == "pending" -> Color(0xFFD97706)
                                        isCredit -> ComposeTokens.emerald
                                        else -> ComposeTokens.primaryText(isDark)
                                    },
                                    fontWeight = FontWeight.Bold,
                                    fontSize = 14.sp,
                                )
                                if (date.isNotBlank()) {
                                    Text(
                                        text = date,
                                        color = ComposeTokens.secondaryText(isDark),
                                        fontSize = 11.sp,
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun HomeBannerCarousel(
    banners: List<Map<String, Any?>>,
    accent: Color,
    isDark: Boolean,
    onTapBanner: (Map<String, Any?>) -> Unit,
) {
    val pagerState = rememberPagerState(pageCount = { banners.size })

    LaunchedEffect(banners.size) {
        if (banners.size <= 1) return@LaunchedEffect
        while (true) {
            delay(4000)
            val next = (pagerState.currentPage + 1) % banners.size
            pagerState.animateScrollToPage(next)
        }
    }

    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        HorizontalPager(
            state = pagerState,
            pageSpacing = 10.dp,
            modifier = Modifier
                .fillMaxWidth()
                .height(142.dp),
        ) { page ->
            val banner = banners[page]
            val imgUrl = (banner["imageUrl"] as? String) ?: ""
            val title = (banner["title"] as? String) ?: ""
            val bmp by produceState<ImageBitmap?>(initialValue = null, key1 = imgUrl) {
                if (imgUrl.isNotBlank()) {
                    value = withContext(Dispatchers.IO) {
                        try {
                            URL(imgUrl).openStream().use { stream ->
                                BitmapFactory.decodeStream(stream)?.asImageBitmap()
                            }
                        } catch (_: Throwable) {
                            null
                        }
                    }
                }
            }

            Surface(
                shape = RoundedCornerShape(20.dp),
                color = ComposeTokens.card(isDark),
                border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                shadowElevation = 0.dp,
                modifier = Modifier
                    .fillMaxSize()
                    .clip(RoundedCornerShape(20.dp))
                    .clickable { onTapBanner(banner) },
            ) {
                Box(modifier = Modifier.fillMaxSize()) {
                    if (bmp != null) {
                        Image(
                            bitmap = bmp!!,
                            contentDescription = title,
                            contentScale = ContentScale.Crop,
                            modifier = Modifier.fillMaxSize(),
                        )
                    } else {
                        Box(
                            modifier = Modifier
                                .fillMaxSize()
                                .background(
                                    Brush.linearGradient(
                                        listOf(accent.copy(alpha = 0.16f), accent.copy(alpha = 0.05f)),
                                    ),
                                ),
                            contentAlignment = Alignment.Center,
                        ) {
                            CircularProgressIndicator(
                                color = accent,
                                strokeWidth = 2.dp,
                                modifier = Modifier.size(22.dp),
                            )
                        }
                    }
                    if (title.isNotBlank()) {
                        Box(
                            modifier = Modifier
                                .align(Alignment.BottomStart)
                                .fillMaxWidth()
                                .background(
                                    Brush.verticalGradient(
                                        listOf(Color.Transparent, Color.Black.copy(alpha = 0.62f)),
                                    ),
                                )
                                .padding(horizontal = 14.dp, vertical = 10.dp),
                        ) {
                            Text(
                                text = title,
                                color = Color.White,
                                fontWeight = FontWeight.Bold,
                                fontSize = 13.sp,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                            )
                        }
                    }
                }
            }
        }

        if (banners.size > 1) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.Center,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                repeat(banners.size) { index ->
                    val selected = pagerState.currentPage == index
                    Box(
                        modifier = Modifier
                            .padding(horizontal = 3.dp)
                            .height(6.dp)
                            .width(if (selected) 18.dp else 6.dp)
                            .clip(CircleShape)
                            .background(if (selected) accent else ComposeTokens.secondaryText(isDark).copy(alpha = 0.28f)),
                    )
                }
            }
        }
    }
}
