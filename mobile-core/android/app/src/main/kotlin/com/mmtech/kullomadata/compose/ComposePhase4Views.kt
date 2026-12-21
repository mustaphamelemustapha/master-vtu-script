package com.mmtech.kullomadata.compose

import android.graphics.BitmapFactory
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.net.URL

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ComposeHistoryScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
    onRefresh: () -> Unit,
) {
    val scope = rememberCoroutineScope()
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val isTab = payload["isTab"] as? Boolean ?: true
    val isLoading = payload["isLoading"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    @Suppress("UNCHECKED_CAST")
    val items = (payload["items"] as? List<Map<String, Any?>>) ?: emptyList()

    var query by remember { mutableStateOf("") }
    var selectedCat by remember { mutableStateOf("all") }
    var refreshing by remember { mutableStateOf(false) }

    val categories = listOf(
        "all" to "All",
        "data" to "Data",
        "airtime" to "Airtime",
        "electricity" to "Electricity",
        "cable" to "Cable",
        "exam" to "Exam",
    )

    val indexedFiltered = remember(items, query, selectedCat) {
        items.mapIndexed { idx, item -> idx to item }.filter { (_, item) ->
            val cat = ((item["category"] as? String) ?: "general").lowercase()
            val catOk = selectedCat == "all" || cat == selectedCat
            if (!catOk) return@filter false
            if (query.isBlank()) return@filter true
            val hay = "${item["title"] ?: ""} ${item["subtitle"] ?: ""} ${item["reference"] ?: ""}".lowercase()
            hay.contains(query.trim().lowercase())
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        if (isTab) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp, vertical = 14.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    text = "History",
                    color = ComposeTokens.primaryText(isDark),
                    fontSize = 28.sp,
                    fontWeight = FontWeight.Bold,
                )
            }
        } else {
            ComposeSubpageHeader(
                title = "History",
                isDark = isDark,
                onBack = { onAction("back", emptyMap()) },
            )
        }

        // Search + Filters
        Surface(
            shape = RoundedCornerShape(16.dp),
            color = ComposeTokens.card(isDark),
            shadowElevation = 0.dp,
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp),
        ) {
            Row(
                modifier = Modifier.padding(horizontal = 14.dp, vertical = 11.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Icon(Icons.Rounded.Search, contentDescription = null, tint = ComposeTokens.secondaryText(isDark), modifier = Modifier.size(18.dp))
                Spacer(Modifier.width(8.dp))
                BasicTextField(
                    value = query,
                    onValueChange = { query = it },
                    singleLine = true,
                    textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 14.5.sp),
                    cursorBrush = SolidColor(accent),
                    decorationBox = { inner ->
                        if (query.isEmpty()) Text("Search by number, plan, or ref...", color = ComposeTokens.secondaryText(isDark), fontSize = 14.5.sp)
                        inner()
                    },
                    modifier = Modifier.weight(1f),
                )
                if (query.isNotEmpty()) {
                    Icon(
                        Icons.Rounded.Close,
                        contentDescription = "Clear",
                        tint = ComposeTokens.secondaryText(isDark),
                        modifier = Modifier.size(17.dp).clickable { query = "" },
                    )
                }
            }
        }

        Spacer(Modifier.height(10.dp))

        LazyRow(
            contentPadding = PaddingValues(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            items(categories) { (id, label) ->
                val active = selectedCat == id
                Surface(
                    shape = CircleShape,
                    color = if (active) accent else ComposeTokens.card(isDark),
                    shadowElevation = 0.dp,
                    modifier = Modifier.clip(CircleShape).clickable { selectedCat = id },
                ) {
                    Text(
                        text = label,
                        color = if (active) Color.White else ComposeTokens.primaryText(isDark),
                        fontSize = 12.5.sp,
                        fontWeight = FontWeight.Bold,
                        modifier = Modifier.padding(horizontal = 14.dp, vertical = 7.dp),
                    )
                }
            }
        }

        Spacer(Modifier.height(10.dp))

        PullToRefreshBox(
            isRefreshing = refreshing,
            onRefresh = {
                refreshing = true
                onRefresh()
                scope.launch { delay(650); refreshing = false }
            },
            modifier = Modifier.weight(1f),
        ) {
            if (isLoading && items.isEmpty()) {
                Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                    CircularProgressIndicator(color = accent)
                }
            } else if (errorMessage.isNotEmpty() && items.isEmpty()) {
                Box(Modifier.fillMaxSize().padding(24.dp), contentAlignment = Alignment.Center) {
                    Text(errorMessage, color = ComposeTokens.danger, fontSize = 14.sp)
                }
            } else if (indexedFiltered.isEmpty()) {
                Box(Modifier.fillMaxSize().padding(32.dp), contentAlignment = Alignment.Center) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Icon(Icons.Rounded.ReceiptLong, contentDescription = null, tint = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f), modifier = Modifier.size(36.dp))
                        Text("No transactions found", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 16.sp)
                    }
                }
            } else {
                LazyColumn(
                    modifier = Modifier.fillMaxSize(),
                    contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 4.dp, bottom = if (isTab) 96.dp else 28.dp),
                    verticalArrangement = Arrangement.spacedBy(9.dp),
                ) {
                    items(indexedFiltered) { (origIdx, tx) ->
                        val title = (tx["title"] as? String) ?: "Transaction"
                        val subtitle = (tx["subtitle"] as? String) ?: ""
                        val amount = (tx["amount"] as? String) ?: ""
                        val date = (tx["date"] as? String) ?: ""
                        val status = ((tx["status"] as? String) ?: "success").lowercase()
                        val isCredit = tx["isCredit"] as? Boolean ?: false
                        val category = (tx["category"] as? String) ?: "general"

                        val (icon, iconColor) = when (category) {
                            "data" -> Icons.Rounded.Wifi to Color(0xFF0B63F6)
                            "airtime" -> Icons.Rounded.PhoneAndroid to Color(0xFF10B981)
                            "electricity" -> Icons.Rounded.Bolt to Color(0xFFF59E0B)
                            "cable" -> Icons.Rounded.Tv to Color(0xFF8B5CF6)
                            "exam" -> Icons.Rounded.School to Color(0xFFEC4899)
                            else -> Icons.Rounded.SwapHoriz to accent
                        }
                        val statusDot = when {
                            status.contains("fail") || status.contains("error") -> ComposeTokens.danger
                            status.contains("pend") -> Color(0xFFF59E0B)
                            else -> ComposeTokens.emerald
                        }

                        Surface(
                            shape = RoundedCornerShape(18.dp),
                            color = ComposeTokens.card(isDark),
                            shadowElevation = 0.dp,
                            modifier = Modifier
                                .fillMaxWidth()
                                .clip(RoundedCornerShape(18.dp))
                                .clickable { onAction("openReceipt", mapOf("index" to origIdx)) },
                        ) {
                            Row(
                                modifier = Modifier.padding(horizontal = 14.dp, vertical = 12.dp),
                                verticalAlignment = Alignment.CenterVertically,
                            ) {
                                Box(
                                    modifier = Modifier.size(40.dp).clip(CircleShape).background(iconColor.copy(alpha = 0.12f)),
                                    contentAlignment = Alignment.Center,
                                ) {
                                    Icon(icon, contentDescription = null, tint = iconColor, modifier = Modifier.size(20.dp))
                                }
                                Spacer(Modifier.width(12.dp))
                                Column(modifier = Modifier.weight(1f)) {
                                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                        Text(title, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 14.5.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                                        Box(Modifier.size(6.dp).clip(CircleShape).background(statusDot))
                                    }
                                    Text(subtitle, color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                                }
                                Spacer(Modifier.width(8.dp))
                                Column(horizontalAlignment = Alignment.End) {
                                    Text(
                                        text = amount,
                                        color = if (isCredit) ComposeTokens.emerald else ComposeTokens.primaryText(isDark),
                                        fontWeight = FontWeight.Bold,
                                        fontSize = 14.sp,
                                    )
                                    if (date.isNotBlank()) {
                                        Text(date, color = ComposeTokens.secondaryText(isDark), fontSize = 11.sp)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ComposeLeaderboardScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
    onRefresh: () -> Unit,
) {
    val scope = rememberCoroutineScope()
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val monthLabel = (payload["monthLabel"] as? String) ?: ""
    val isLoading = payload["isLoading"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""
    val currentUserId = (payload["currentUserId"] as? Number)?.toInt() ?: 0

    @Suppress("UNCHECKED_CAST")
    val topUsers = (payload["topUsers"] as? List<Map<String, Any?>>) ?: emptyList()

    @Suppress("UNCHECKED_CAST")
    val currentUser = payload["currentUser"] as? Map<String, Any?>

    var refreshing by remember { mutableStateOf(false) }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        Column(modifier = Modifier.fillMaxSize()) {
            ComposeSubpageHeader(
                title = "Senior Men Board",
                subtitle = monthLabel,
                isDark = isDark,
                onBack = { onAction("back", emptyMap()) },
            )

            PullToRefreshBox(
                isRefreshing = refreshing,
                onRefresh = {
                    refreshing = true
                    onRefresh()
                    scope.launch { delay(650); refreshing = false }
                },
                modifier = Modifier.weight(1f),
            ) {
                if (isLoading && topUsers.isEmpty()) {
                    Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                        CircularProgressIndicator(color = accent)
                    }
                } else if (errorMessage.isNotEmpty() && topUsers.isEmpty()) {
                    Box(Modifier.fillMaxSize().padding(24.dp), contentAlignment = Alignment.Center) {
                        Text(errorMessage, color = ComposeTokens.danger, fontSize = 14.sp)
                    }
                } else {
                    LazyColumn(
                        modifier = Modifier.fillMaxSize(),
                        contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 8.dp, bottom = 96.dp),
                        verticalArrangement = Arrangement.spacedBy(10.dp),
                    ) {
                        val top3 = topUsers.take(3)
                        if (top3.isNotEmpty()) {
                            item {
                                Row(
                                    modifier = Modifier.fillMaxWidth(),
                                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                                ) {
                                    top3.forEachIndexed { i, u ->
                                        val medal = when (i) {
                                            0 -> Color(0xFFF59E0B)
                                            1 -> Color(0xFF94A3B8)
                                            else -> Color(0xFFD97706)
                                        }
                                        val name = (u["username"] as? String) ?: "User"
                                        val score = (u["scoreFormatted"] as? String) ?: ""
                                        Surface(
                                            shape = RoundedCornerShape(20.dp),
                                            color = ComposeTokens.card(isDark),
                                            border = BorderStroke(1.5.dp, medal.copy(alpha = 0.5f)),
                                            shadowElevation = 0.dp,
                                            modifier = Modifier.weight(1f),
                                        ) {
                                            Column(
                                                modifier = Modifier.padding(12.dp),
                                                horizontalAlignment = Alignment.CenterHorizontally,
                                                verticalArrangement = Arrangement.spacedBy(6.dp),
                                            ) {
                                                Box(
                                                    modifier = Modifier.size(34.dp).clip(CircleShape).background(medal.copy(alpha = 0.16f)),
                                                    contentAlignment = Alignment.Center,
                                                ) {
                                                    Text("#${i + 1}", color = medal, fontWeight = FontWeight.ExtraBold, fontSize = 13.sp)
                                                }
                                                Text(name, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 13.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                                                Text(score, color = accent, fontWeight = FontWeight.ExtraBold, fontSize = 12.5.sp, maxLines = 1)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        items(topUsers.drop(3)) { u ->
                            val id = (u["id"] as? Number)?.toInt() ?: 0
                            val rank = (u["rank"] as? Number)?.toInt() ?: 0
                            val name = (u["username"] as? String) ?: "User"
                            val score = (u["scoreFormatted"] as? String) ?: ""
                            val isMe = id != 0 && id == currentUserId

                            Surface(
                                shape = RoundedCornerShape(18.dp),
                                color = if (isMe) accent.copy(alpha = 0.10f) else ComposeTokens.card(isDark),
                                border = if (isMe) BorderStroke(1.2.dp, accent) else null,
                                shadowElevation = 0.dp,
                                modifier = Modifier.fillMaxWidth(),
                            ) {
                                Row(
                                    modifier = Modifier.padding(horizontal = 14.dp, vertical = 13.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                ) {
                                    Text("#$rank", color = ComposeTokens.secondaryText(isDark), fontWeight = FontWeight.ExtraBold, fontSize = 14.sp, modifier = Modifier.width(36.dp))
                                    Text(name, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 14.5.sp, modifier = Modifier.weight(1f), maxLines = 1, overflow = TextOverflow.Ellipsis)
                                    Text(score, color = accent, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                                }
                            }
                        }
                    }
                }
            }
        }

        if (currentUser != null) {
            val myRank = (currentUser["rank"] as? Number)?.toInt() ?: 0
            val myScore = (currentUser["scoreFormatted"] as? String) ?: ""
            Surface(
                color = ComposeTokens.card(isDark),
                shadowElevation = 10.dp,
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .fillMaxWidth()
                    .navigationBarsPadding(),
            ) {
                Row(
                    modifier = Modifier.padding(horizontal = 20.dp, vertical = 14.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text("Your Standing", color = ComposeTokens.secondaryText(isDark), fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                    Spacer(Modifier.weight(1f))
                    Text("#$myRank • $myScore", color = accent, fontSize = 15.sp, fontWeight = FontWeight.ExtraBold)
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ComposeNotificationsScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
    onRefresh: () -> Unit,
) {
    val scope = rememberCoroutineScope()
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val loading = payload["loading"] as? Boolean ?: false
    val filter = (payload["filter"] as? String) ?: "all"
    val unreadCount = (payload["unreadCount"] as? Number)?.toInt() ?: 0

    @Suppress("UNCHECKED_CAST")
    val items = (payload["items"] as? List<Map<String, Any?>>) ?: emptyList()

    var refreshing by remember { mutableStateOf(false) }

    val tabs = listOf("all" to "All", "unread" to "Unread", "broadcast" to "Broadcasts", "transaction" to "Transactions")

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        ComposeSubpageHeader(
            title = "Notifications",
            isDark = isDark,
            onBack = { onAction("back", emptyMap()) },
        )

        LazyRow(
            contentPadding = PaddingValues(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            items(tabs) { (id, label) ->
                val active = filter == id
                Surface(
                    shape = CircleShape,
                    color = if (active) accent else ComposeTokens.card(isDark),
                    shadowElevation = 0.dp,
                    modifier = Modifier.clip(CircleShape).clickable { onAction("filter", mapOf("filter" to id)) },
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 14.dp, vertical = 8.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(5.dp),
                    ) {
                        Text(label, color = if (active) Color.White else ComposeTokens.primaryText(isDark), fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                        if (id == "unread" && unreadCount > 0) {
                            Text("$unreadCount", color = if (active) Color.White else accent, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
        }

        if (unreadCount > 0) {
            Row(
                modifier = Modifier.fillMaxWidth().padding(horizontal = 20.dp, vertical = 8.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text("$unreadCount unread", color = ComposeTokens.secondaryText(isDark), fontSize = 12.5.sp)
                Spacer(Modifier.weight(1f))
                Text(
                    text = "Mark all read",
                    color = accent,
                    fontSize = 12.5.sp,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.clickable { onAction("markAllRead", emptyMap()) },
                )
            }
        } else {
            Spacer(Modifier.height(10.dp))
        }

        PullToRefreshBox(
            isRefreshing = refreshing,
            onRefresh = {
                refreshing = true
                onRefresh()
                scope.launch { delay(650); refreshing = false }
            },
            modifier = Modifier.weight(1f),
        ) {
            if (loading && items.isEmpty()) {
                Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { CircularProgressIndicator(color = accent) }
            } else if (items.isEmpty()) {
                Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Icon(Icons.Rounded.NotificationsOff, contentDescription = null, tint = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f), modifier = Modifier.size(36.dp))
                        Text("All caught up", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 17.sp)
                    }
                }
            } else {
                LazyColumn(
                    modifier = Modifier.fillMaxSize(),
                    contentPadding = PaddingValues(start = 16.dp, end = 16.dp, bottom = 28.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    items(items) { item ->
                        val id = (item["id"] as? String) ?: ""
                        val title = (item["title"] as? String) ?: "Notification"
                        val desc = (item["description"] as? String) ?: ""
                        val date = (item["date"] as? String) ?: ""
                        val kind = (item["kind"] as? String) ?: "info"
                        val unread = item["unread"] as? Boolean ?: false
                        val imageUrl = (item["imageUrl"] as? String) ?: ""
                        val itemColor = ComposeTokens.parseHex(item["accentHex"] as? String, accent)

                        val icon = when (kind) {
                            "transaction" -> Icons.Rounded.Bolt
                            "wallet" -> Icons.Rounded.AccountBalanceWallet
                            "security" -> Icons.Rounded.Security
                            "broadcast" -> Icons.Rounded.Campaign
                            else -> Icons.Rounded.Notifications
                        }

                        Surface(
                            shape = RoundedCornerShape(18.dp),
                            color = ComposeTokens.card(isDark),
                            border = if (unread) BorderStroke(1.dp, accent.copy(alpha = 0.35f)) else null,
                            shadowElevation = 0.dp,
                            modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp)).clickable { onAction("openItem", mapOf("id" to id)) },
                        ) {
                            Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.Top) {
                                Box(
                                    modifier = Modifier.size(40.dp).clip(CircleShape).background(itemColor.copy(alpha = 0.13f)),
                                    contentAlignment = Alignment.Center,
                                ) {
                                    Icon(icon, contentDescription = null, tint = itemColor, modifier = Modifier.size(19.dp))
                                }
                                Spacer(Modifier.width(12.dp))
                                Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                        Text(title, color = ComposeTokens.primaryText(isDark), fontWeight = if (unread) FontWeight.Bold else FontWeight.SemiBold, fontSize = 14.5.sp, maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f, fill = false))
                                        if (unread) Box(Modifier.size(7.dp).clip(CircleShape).background(accent))
                                    }
                                    Text(desc, color = ComposeTokens.secondaryText(isDark), fontSize = 13.sp, maxLines = 2, overflow = TextOverflow.Ellipsis)
                                    if (imageUrl.isNotBlank()) {
                                        val bmp by produceState<ImageBitmap?>(initialValue = null, key1 = imageUrl) {
                                            value = withContext(Dispatchers.IO) {
                                                try {
                                                    URL(imageUrl).openStream().use { stream ->
                                                        BitmapFactory.decodeStream(stream)?.asImageBitmap()
                                                    }
                                                } catch (_: Throwable) {
                                                    null
                                                }
                                            }
                                        }
                                        if (bmp != null) {
                                            Image(
                                                bitmap = bmp!!,
                                                contentDescription = title,
                                                contentScale = ContentScale.Crop,
                                                modifier = Modifier
                                                    .fillMaxWidth()
                                                    .height(130.dp)
                                                    .padding(top = 4.dp)
                                                    .clip(RoundedCornerShape(12.dp)),
                                            )
                                        }
                                    }
                                    Text(date, color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.75f), fontSize = 11.5.sp)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ComposePromosScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
    onRefresh: () -> Unit,
) {
    val scope = rememberCoroutineScope()
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val loading = payload["loading"] as? Boolean ?: false
    val claiming = payload["claiming"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""
    val successMessage = (payload["successMessage"] as? String) ?: ""

    @Suppress("UNCHECKED_CAST")
    val promos = (payload["promos"] as? List<Map<String, Any?>>) ?: emptyList()

    var codeInput by remember { mutableStateOf("") }
    var refreshing by remember { mutableStateOf(false) }

    LaunchedEffect(successMessage) {
        if (successMessage.isNotEmpty()) codeInput = ""
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        ComposeSubpageHeader(
            title = "Promo Codes",
            isDark = isDark,
            onBack = { onAction("back", emptyMap()) },
        )

        PullToRefreshBox(
            isRefreshing = refreshing,
            onRefresh = {
                refreshing = true
                onRefresh()
                scope.launch { delay(650); refreshing = false }
            },
            modifier = Modifier.weight(1f),
        ) {
            LazyColumn(
                modifier = Modifier.fillMaxSize(),
                contentPadding = PaddingValues(16.dp),
                verticalArrangement = Arrangement.spacedBy(14.dp),
            ) {
                item {
                    Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = ComposeTokens.card(isDark),
                        shadowElevation = 0.dp,
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            Text("REDEEM VOUCHER", color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                                Box(
                                    modifier = Modifier
                                        .weight(1f)
                                        .height(46.dp)
                                        .clip(RoundedCornerShape(14.dp))
                                        .background(if (isDark) Color.White.copy(alpha = 0.06f) else Color(0xFFF1F5F9))
                                        .padding(horizontal = 14.dp),
                                    contentAlignment = Alignment.CenterStart,
                                ) {
                                    BasicTextField(
                                        value = codeInput,
                                        onValueChange = { codeInput = it.uppercase() },
                                        singleLine = true,
                                        textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 15.sp, fontWeight = FontWeight.Bold),
                                        cursorBrush = SolidColor(accent),
                                        decorationBox = { inner ->
                                            if (codeInput.isEmpty()) Text("Enter promo code", color = ComposeTokens.secondaryText(isDark), fontSize = 14.5.sp)
                                            inner()
                                        },
                                        modifier = Modifier.fillMaxWidth(),
                                    )
                                }
                                SpringPressable(
                                    onClick = { onAction("claim", mapOf("code" to codeInput.trim())) },
                                    enabled = !claiming && codeInput.trim().isNotEmpty(),
                                    modifier = Modifier
                                        .height(46.dp)
                                        .clip(CircleShape)
                                        .background(accent)
                                        .padding(horizontal = 20.dp),
                                ) {
                                    Box(contentAlignment = Alignment.Center) {
                                        Text(if (claiming) "..." else "Claim", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                                    }
                                }
                            }
                            if (errorMessage.isNotEmpty()) Text(errorMessage, color = ComposeTokens.danger, fontSize = 12.5.sp)
                            if (successMessage.isNotEmpty()) Text(successMessage, color = ComposeTokens.emerald, fontSize = 12.5.sp, fontWeight = FontWeight.SemiBold)
                        }
                    }
                }

                if (loading && promos.isEmpty()) {
                    item { Box(Modifier.fillMaxWidth().padding(36.dp), contentAlignment = Alignment.Center) { CircularProgressIndicator(color = accent) } }
                } else if (promos.isEmpty()) {
                    item {
                        Column(
                            modifier = Modifier.fillMaxWidth().padding(vertical = 44.dp),
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.spacedBy(8.dp),
                        ) {
                            Icon(Icons.Rounded.LocalOffer, contentDescription = null, tint = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f), modifier = Modifier.size(34.dp))
                            Text("No active promos yet", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 16.sp)
                        }
                    }
                } else {
                    items(promos) { p ->
                        val code = (p["code"] as? String) ?: ""
                        val desc = (p["description"] as? String) ?: ""
                        val discountLabel = (p["discountLabel"] as? String) ?: ""
                        val network = (p["network"] as? String) ?: "ALL"
                        val status = (p["status"] as? String) ?: "active"
                        val expires = (p["expiresLabel"] as? String) ?: ""
                        val isUsed = status.equals("used", ignoreCase = true) || status.equals("expired", ignoreCase = true)

                        Surface(
                            shape = RoundedCornerShape(20.dp),
                            color = ComposeTokens.card(isDark),
                            shadowElevation = 0.dp,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                                Row(verticalAlignment = Alignment.Top) {
                                    Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                            Text(code, color = ComposeTokens.primaryText(isDark), fontSize = 17.sp, fontWeight = FontWeight.ExtraBold)
                                            Icon(
                                                Icons.Rounded.ContentCopy,
                                                contentDescription = "Copy",
                                                tint = ComposeTokens.secondaryText(isDark),
                                                modifier = Modifier.size(15.dp).clickable { onAction("copy", mapOf("code" to code)) },
                                            )
                                        }
                                        if (desc.isNotEmpty()) Text(desc, color = ComposeTokens.secondaryText(isDark), fontSize = 13.sp)
                                    }
                                    Surface(shape = CircleShape, color = (if (isUsed) ComposeTokens.secondaryText(isDark) else accent).copy(alpha = 0.12f)) {
                                        Text(discountLabel, color = if (isUsed) ComposeTokens.secondaryText(isDark) else accent, fontSize = 12.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(horizontal = 10.dp, vertical = 5.dp))
                                    }
                                }

                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text(
                                        text = listOf(if (network == "ALL") "All networks" else network, expires).filter { it.isNotEmpty() }.joinToString(" • "),
                                        color = ComposeTokens.secondaryText(isDark),
                                        fontSize = 12.sp,
                                    )
                                    Spacer(Modifier.weight(1f))
                                    if (!isUsed) {
                                        SpringPressable(
                                            onClick = { onAction("use", mapOf("code" to code, "network" to network)) },
                                            modifier = Modifier.clip(CircleShape).background(accent).padding(horizontal = 14.dp, vertical = 7.dp),
                                        ) {
                                            Text("Use Promo", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 12.5.sp)
                                        }
                                    } else {
                                        Text(status.replaceFirstChar { it.uppercase() }, color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
