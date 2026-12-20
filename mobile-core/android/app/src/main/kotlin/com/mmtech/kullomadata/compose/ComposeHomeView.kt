package com.mmtech.kullomadata.compose

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Send
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.util.Calendar

private data class HomeQuickService(
    val id: String,
    val label: String,
    val icon: ImageVector,
    val color: Color,
    val action: String,
)

@Composable
fun ComposeHomeScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
    onRefresh: () -> Unit,
) {
    val context = LocalContext.current
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val firstName = (payload["firstName"] as? String)?.ifBlank { "User" } ?: "User"
    val initials = (payload["initials"] as? String)?.ifBlank { "U" } ?: "U"
    val roleBadge = (payload["roleBadge"] as? String) ?: ""
    val balanceFormatted = (payload["balanceFormatted"] as? String) ?: "₦0.00"
    val hideBalance = payload["hideBalance"] as? Boolean ?: false
    val balanceDiffText = (payload["balanceDiffText"] as? String) ?: ""
    val balanceDiffPositive = payload["balanceDiffPositive"] as? Boolean ?: true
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
    val enableExamPins = payload["enableExamPins"] as? Boolean ?: true
    val enableReferrals = payload["enableReferrals"] as? Boolean ?: true

    val greeting = remember {
        when (Calendar.getInstance().get(Calendar.HOUR_OF_DAY)) {
            in 0..11 -> "Good morning"
            in 12..16 -> "Good afternoon"
            else -> "Good evening"
        }
    }

    val services = remember(enableData, enableAirtime, enableElectricity, enableCableTv, enableExamPins, enableReferrals) {
        buildList {
            if (enableData) add(HomeQuickService("data", "Data", Icons.Rounded.Wifi, Color(0xFF2563EB), "openData"))
            if (enableAirtime) add(HomeQuickService("airtime", "Airtime", Icons.Rounded.PhoneAndroid, Color(0xFF10B981), "openAirtime"))
            if (enableElectricity) add(HomeQuickService("electricity", "Electricity", Icons.Rounded.Bolt, Color(0xFFF59E0B), "openElectricity"))
            if (enableCableTv) add(HomeQuickService("cable", "Cable TV", Icons.Rounded.Tv, Color(0xFF8B5CF6), "openCable"))
            if (enableExamPins) add(HomeQuickService("exam", "Exam PINs", Icons.Rounded.School, Color(0xFFEC4899), "openExam"))
            add(HomeQuickService("transfer", "Transfer", Icons.AutoMirrored.Rounded.Send, Color(0xFF0EA5E9), "openTransfer"))
            if (enableReferrals) add(HomeQuickService("refer", "Referrals", Icons.Rounded.CardGiftcard, Color(0xFF14B8A6), "openReferrals"))
            add(HomeQuickService("more", "More", Icons.Rounded.GridView, Color(0xFF64748B), "openServices"))
        }
    }

    var copiedAcc by remember { mutableStateOf<String?>(null) }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 12.dp, bottom = 96.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            // Top Greeting Header
            item {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    SpringPressable(onClick = { onAction("openProfile", emptyMap()) }) {
                        Box(
                            modifier = Modifier
                                .size(44.dp)
                                .clip(CircleShape)
                                .background(accent.copy(alpha = 0.14f)),
                            contentAlignment = Alignment.Center,
                        ) {
                            Text(
                                text = initials,
                                color = accent,
                                fontSize = 15.sp,
                                fontWeight = FontWeight.Bold,
                            )
                        }
                    }
                    Spacer(Modifier.width(12.dp))
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = greeting,
                            color = ComposeTokens.secondaryText(isDark),
                            fontSize = 12.5.sp,
                            fontWeight = FontWeight.Medium,
                        )
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                        ) {
                            Text(
                                text = firstName,
                                color = ComposeTokens.primaryText(isDark),
                                fontSize = 19.sp,
                                fontWeight = FontWeight.Bold,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                            )
                            if (roleBadge.isNotEmpty()) {
                                Surface(
                                    shape = CircleShape,
                                    color = accent.copy(alpha = 0.14f),
                                ) {
                                    Text(
                                        text = roleBadge,
                                        color = accent,
                                        fontSize = 10.sp,
                                        fontWeight = FontWeight.ExtraBold,
                                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp),
                                    )
                                }
                            }
                        }
                    }

                    // Refresh + Notifications
                    IconButton(onClick = onRefresh) {
                        Icon(
                            imageVector = Icons.Rounded.Refresh,
                            contentDescription = "Refresh",
                            tint = ComposeTokens.secondaryText(isDark),
                        )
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
                                imageVector = Icons.Rounded.NotificationsNone,
                                contentDescription = "Notifications",
                                tint = ComposeTokens.primaryText(isDark),
                                modifier = Modifier.size(21.dp),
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

            // Calm Apple-Grade Wallet Card
            item {
                Surface(
                    shape = RoundedCornerShape(24.dp),
                    color = ComposeTokens.card(isDark),
                    border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Box(
                        modifier = Modifier
                            .background(
                                Brush.radialGradient(
                                    colors = listOf(accent.copy(alpha = if (isDark) 0.22f else 0.10f), Color.Transparent),
                                    radius = 520f,
                                ),
                            )
                            .padding(20.dp),
                    ) {
                        Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                verticalAlignment = Alignment.CenterVertically,
                            ) {
                                Text(
                                    text = "WALLET BALANCE",
                                    color = ComposeTokens.secondaryText(isDark),
                                    fontSize = 11.sp,
                                    fontWeight = FontWeight.Bold,
                                    letterSpacing = 0.8.sp,
                                )
                                Spacer(Modifier.weight(1f))
                                if (balanceDiffText.isNotEmpty()) {
                                    Surface(
                                        shape = CircleShape,
                                        color = (if (balanceDiffPositive) ComposeTokens.emerald else ComposeTokens.danger).copy(alpha = 0.14f),
                                    ) {
                                        Text(
                                            text = balanceDiffText,
                                            color = if (balanceDiffPositive) ComposeTokens.emerald else ComposeTokens.danger,
                                            fontSize = 11.sp,
                                            fontWeight = FontWeight.Bold,
                                            modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp),
                                        )
                                    }
                                }
                            }

                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(
                                    text = if (hideBalance) "₦ ••••••" else balanceFormatted,
                                    color = ComposeTokens.primaryText(isDark),
                                    fontSize = 31.sp,
                                    fontWeight = FontWeight.ExtraBold,
                                    letterSpacing = (-0.5).sp,
                                )
                                Spacer(Modifier.width(10.dp))
                                IconButton(
                                    onClick = { onAction("toggleHideBalance", emptyMap()) },
                                    modifier = Modifier.size(30.dp),
                                ) {
                                    Icon(
                                        imageVector = if (hideBalance) Icons.Rounded.VisibilityOff else Icons.Rounded.Visibility,
                                        contentDescription = "Toggle balance",
                                        tint = ComposeTokens.secondaryText(isDark),
                                        modifier = Modifier.size(19.dp),
                                    )
                                }
                            }

                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.spacedBy(10.dp),
                            ) {
                                SpringPressable(
                                    onClick = { onAction("openFundWallet", emptyMap()) },
                                    modifier = Modifier
                                        .weight(1f)
                                        .height(44.dp)
                                        .clip(CircleShape)
                                        .background(accent),
                                ) {
                                    Row(
                                        modifier = Modifier.fillMaxSize(),
                                        horizontalArrangement = Arrangement.Center,
                                        verticalAlignment = Alignment.CenterVertically,
                                    ) {
                                        Icon(Icons.Rounded.Add, contentDescription = null, tint = Color.White, modifier = Modifier.size(18.dp))
                                        Spacer(Modifier.width(6.dp))
                                        Text("Add Money", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                                    }
                                }

                                SpringPressable(
                                    onClick = { onAction("openTransfer", emptyMap()) },
                                    modifier = Modifier
                                        .weight(1f)
                                        .height(44.dp)
                                        .clip(CircleShape)
                                        .background(accent.copy(alpha = 0.11f)),
                                ) {
                                    Row(
                                        modifier = Modifier.fillMaxSize(),
                                        horizontalArrangement = Arrangement.Center,
                                        verticalAlignment = Alignment.CenterVertically,
                                    ) {
                                        Icon(Icons.AutoMirrored.Rounded.Send, contentDescription = null, tint = accent, modifier = Modifier.size(16.dp))
                                        Spacer(Modifier.width(6.dp))
                                        Text("Transfer", color = accent, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                                    }
                                }
                            }

                            if (accounts.isNotEmpty()) {
                                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                    items(accounts) { acc ->
                                        val bank = (acc["bank_name"] as? String)
                                            ?: (acc["bankName"] as? String)
                                            ?: "Bank"
                                        val number = (acc["account_number"] as? String)
                                            ?: (acc["accountNumber"] as? String)
                                            ?: ""
                                        Surface(
                                            shape = RoundedCornerShape(12.dp),
                                            color = if (isDark) Color.White.opacityCompat(0.06f) else Color(0xFFF1F5F9),
                                            modifier = Modifier.clickable {
                                                val cm = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                                                cm.setPrimaryClip(ClipData.newPlainText("Account", number))
                                                copiedAcc = number
                                            },
                                        ) {
                                            Row(
                                                modifier = Modifier.padding(horizontal = 10.dp, vertical = 7.dp),
                                                verticalAlignment = Alignment.CenterVertically,
                                                horizontalArrangement = Arrangement.spacedBy(6.dp),
                                            ) {
                                                Text(bank, color = ComposeTokens.secondaryText(isDark), fontSize = 11.5.sp, fontWeight = FontWeight.SemiBold)
                                                Text(number, color = ComposeTokens.primaryText(isDark), fontSize = 12.sp, fontWeight = FontWeight.Bold)
                                                Icon(
                                                    imageVector = if (copiedAcc == number) Icons.Rounded.Check else Icons.Rounded.ContentCopy,
                                                    contentDescription = "Copy",
                                                    tint = if (copiedAcc == number) ComposeTokens.emerald else ComposeTokens.secondaryText(isDark),
                                                    modifier = Modifier.size(13.dp),
                                                )
                                            }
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
                                        modifier = Modifier.padding(horizontal = 12.dp, vertical = 9.dp),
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
                        }
                    }
                }
            }

            // Quick Services Grid (4 columns)
            item {
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(
                        text = "SERVICES",
                        color = ComposeTokens.secondaryText(isDark),
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 0.8.sp,
                        modifier = Modifier.padding(horizontal = 4.dp),
                    )
                    CalmCard(isDark = isDark, modifier = Modifier.fillMaxWidth()) {
                        Column(
                            modifier = Modifier.padding(14.dp),
                            verticalArrangement = Arrangement.spacedBy(14.dp),
                        ) {
                            services.chunked(4).forEach { rowItems ->
                                Row(
                                    modifier = Modifier.fillMaxWidth(),
                                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                                ) {
                                    rowItems.forEach { svc ->
                                        SpringPressable(
                                            onClick = { onAction(svc.action, emptyMap()) },
                                            modifier = Modifier.weight(1f),
                                        ) {
                                            Column(
                                                horizontalAlignment = Alignment.CenterHorizontally,
                                                verticalArrangement = Arrangement.spacedBy(6.dp),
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
                                                    fontSize = 11.5.sp,
                                                    fontWeight = FontWeight.SemiBold,
                                                    maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                )
                                            }
                                        }
                                    }
                                    repeat(4 - rowItems.size) {
                                        Spacer(modifier = Modifier.weight(1f))
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Recent Transactions
            item {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 4.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = "RECENT ACTIVITY",
                        color = ComposeTokens.secondaryText(isDark),
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 0.8.sp,
                    )
                    Spacer(Modifier.weight(1f))
                    Text(
                        text = "See all",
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
                item {
                    CalmCard(isDark = isDark, modifier = Modifier.fillMaxWidth()) {
                        transactions.take(6).forEachIndexed { idx, tx ->
                            val id = (tx["id"] as? String) ?: ""
                            val title = (tx["title"] as? String) ?: "Transaction"
                            val subtitle = (tx["subtitle"] as? String) ?: ""
                            val amount = (tx["amount"] as? String) ?: ""
                            val date = (tx["date"] as? String) ?: ""
                            val isCredit = tx["isCredit"] as? Boolean ?: false
                            val category = (tx["category"] as? String) ?: "general"

                            val (icon, iconColor) = when (category) {
                                "data" -> Icons.Rounded.Wifi to Color(0xFF2563EB)
                                "airtime" -> Icons.Rounded.PhoneAndroid to Color(0xFF10B981)
                                "electricity" -> Icons.Rounded.Bolt to Color(0xFFF59E0B)
                                "cable" -> Icons.Rounded.Tv to Color(0xFF8B5CF6)
                                "exam" -> Icons.Rounded.School to Color(0xFFEC4899)
                                else -> Icons.Rounded.SwapHoriz to accent
                            }

                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clickable { onAction("openTransaction", mapOf("id" to id)) }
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
                                        text = listOf(subtitle, date).filter { it.isNotBlank() }.joinToString(" • "),
                                        color = ComposeTokens.secondaryText(isDark),
                                        fontSize = 12.sp,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                    )
                                }
                                Spacer(Modifier.width(8.dp))
                                Text(
                                    text = amount,
                                    color = if (isCredit) ComposeTokens.emerald else ComposeTokens.primaryText(isDark),
                                    fontWeight = FontWeight.Bold,
                                    fontSize = 14.sp,
                                )
                            }
                            if (idx < transactions.take(6).lastIndex) {
                                HorizontalDivider(
                                    modifier = Modifier.padding(start = 64.dp),
                                    color = ComposeTokens.stroke(isDark),
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

private fun Color.opacityCompat(alpha: Float): Color = this.copy(alpha = alpha)
