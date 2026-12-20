package com.mmtech.kullomadata.compose

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.KeyboardArrowRight
import androidx.compose.material.icons.automirrored.rounded.Send
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private data class ServiceRowItem(
    val title: String,
    val subtitle: String,
    val icon: ImageVector,
    val color: Color,
    val action: String,
)

@Composable
fun ComposeServicesScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)

    val enableData = payload["enableData"] as? Boolean ?: true
    val enableAirtime = payload["enableAirtime"] as? Boolean ?: true
    val enableElectricity = payload["enableElectricity"] as? Boolean ?: true
    val enableCableTv = payload["enableCableTv"] as? Boolean ?: true
    val enableExamPins = payload["enableExamPins"] as? Boolean ?: true
    val enableLeaderboard = payload["enableLeaderboard"] as? Boolean ?: true
    val enableReferrals = payload["enableReferrals"] as? Boolean ?: true

    val utilities = buildList {
        if (enableData) add(ServiceRowItem("Buy Data", "Instant MTN, Airtel, Glo & 9mobile", Icons.Rounded.Wifi, Color(0xFF2563EB), "openData"))
        if (enableAirtime) add(ServiceRowItem("Buy Airtime", "Quick VTU recharge with discounts", Icons.Rounded.PhoneAndroid, Color(0xFF10B981), "openAirtime"))
        if (enableElectricity) add(ServiceRowItem("Electricity Bills", "Prepaid tokens & postpaid meters", Icons.Rounded.Bolt, Color(0xFFF59E0B), "openElectricity"))
        if (enableCableTv) add(ServiceRowItem("Cable TV", "DStv, GOtv, Startimes & Showmax", Icons.Rounded.Tv, Color(0xFF8B5CF6), "openCable"))
        if (enableExamPins) add(ServiceRowItem("Exam PINs", "WAEC, NECO & NABTEB result checkers", Icons.Rounded.School, Color(0xFFEC4899), "openExam"))
        add(ServiceRowItem("Wallet Transfer", "Send funds to any user instantly", Icons.AutoMirrored.Rounded.Send, Color(0xFF0EA5E9), "openTransfer"))
    }

    val community = buildList {
        if (enableLeaderboard) add(ServiceRowItem("Senior Men Board", "Top spenders & monthly rankings", Icons.Rounded.EmojiEvents, Color(0xFFF59E0B), "openLeaderboard"))
        if (enableReferrals) add(ServiceRowItem("Refer & Earn", "Invite friends and earn bonuses", Icons.Rounded.CardGiftcard, Color(0xFF14B8A6), "openReferrals"))
        add(ServiceRowItem("Promo Codes", "Redeem vouchers & cashback", Icons.Rounded.LocalOffer, accent, "openPromos"))
    }

    val support = listOf(
        ServiceRowItem("Help & Support", "Chat with us on WhatsApp or email", Icons.Rounded.SupportAgent, Color(0xFF10B981), "openSupport"),
    )

    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
        contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 16.dp, bottom = 96.dp),
        verticalArrangement = Arrangement.spacedBy(18.dp),
    ) {
        item {
            Column(modifier = Modifier.padding(horizontal = 4.dp)) {
                Text(
                    text = "Services",
                    color = ComposeTokens.primaryText(isDark),
                    fontSize = 28.sp,
                    fontWeight = FontWeight.Bold,
                )
                Text(
                    text = "Everything you need in one place",
                    color = ComposeTokens.secondaryText(isDark),
                    fontSize = 13.5.sp,
                )
            }
        }

        if (utilities.isNotEmpty()) {
            item { ServicesSection("UTILITIES & TOP-UP", utilities, isDark, onAction) }
        }
        if (community.isNotEmpty()) {
            item { ServicesSection("REWARDS & COMMUNITY", community, isDark, onAction) }
        }
        item { ServicesSection("SUPPORT", support, isDark, onAction) }
    }
}

@Composable
private fun ServicesSection(
    header: String,
    items: List<ServiceRowItem>,
    isDark: Boolean,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(
            text = header,
            color = ComposeTokens.secondaryText(isDark),
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold,
            letterSpacing = 0.8.sp,
            modifier = Modifier.padding(horizontal = 4.dp),
        )
        CalmCard(isDark = isDark, modifier = Modifier.fillMaxWidth()) {
            items.forEachIndexed { idx, row ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { onAction(row.action, emptyMap()) }
                        .padding(horizontal = 14.dp, vertical = 13.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Box(
                        modifier = Modifier
                            .size(40.dp)
                            .clip(RoundedCornerShape(12.dp))
                            .background(row.color.copy(alpha = if (isDark) 0.18f else 0.12f)),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(row.icon, contentDescription = row.title, tint = row.color, modifier = Modifier.size(20.dp))
                    }
                    Spacer(Modifier.width(12.dp))
                    Column(modifier = Modifier.weight(1f)) {
                        Text(row.title, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                        Text(row.subtitle, color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp)
                    }
                    Icon(
                        imageVector = Icons.AutoMirrored.Rounded.KeyboardArrowRight,
                        contentDescription = null,
                        tint = ComposeTokens.secondaryText(isDark).copy(alpha = 0.55f),
                    )
                }
                if (idx < items.lastIndex) {
                    HorizontalDivider(
                        modifier = Modifier.padding(start = 66.dp),
                        color = ComposeTokens.stroke(isDark),
                    )
                }
            }
        }
    }
}
