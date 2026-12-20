package com.mmtech.kullomadata.compose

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
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

private data class NetworkInfo(val id: String, val label: String, val asset: String, val tint: Color)

private val networkChoices = listOf(
    NetworkInfo("mtn", "MTN", "assets/networks/mtn.png", Color(0xFFF59E0B)),
    NetworkInfo("airtel", "Airtel", "assets/networks/airtel.png", Color(0xFFEF4444)),
    NetworkInfo("glo", "Glo", "assets/networks/glo.png", Color(0xFF10B981)),
    NetworkInfo("9mobile", "9mobile", "assets/networks/9mobile.png", Color(0xFF059669)),
)

@Composable
private fun NetworkSelectorRow(
    selected: String,
    isDark: Boolean,
    accent: Color,
    onSelect: (String) -> Unit,
) {
    val context = LocalContext.current
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        networkChoices.forEach { net ->
            val active = selected.equals(net.id, ignoreCase = true)
            val bitmap = remember(net.asset) { ComposeTokens.loadFlutterAsset(context, net.asset) }
            Surface(
                shape = RoundedCornerShape(16.dp),
                color = if (active) accent.copy(alpha = if (isDark) 0.22f else 0.10f) else ComposeTokens.card(isDark),
                border = BorderStroke(
                    width = if (active) 1.5.dp else 1.dp,
                    color = if (active) accent else ComposeTokens.stroke(isDark),
                ),
                shadowElevation = if (!isDark && active) 2.dp else 0.dp,
                modifier = Modifier
                    .weight(1f)
                    .clip(RoundedCornerShape(16.dp))
                    .clickable { onSelect(net.id) },
            ) {
                Column(
                    modifier = Modifier.padding(vertical = 10.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(5.dp),
                ) {
                    if (bitmap != null) {
                        Image(
                            bitmap = bitmap,
                            contentDescription = net.label,
                            contentScale = ContentScale.Crop,
                            modifier = Modifier
                                .size(30.dp)
                                .clip(CircleShape),
                        )
                    } else {
                        Box(
                            modifier = Modifier
                                .size(30.dp)
                                .clip(CircleShape)
                                .background(net.tint.copy(alpha = 0.15f)),
                            contentAlignment = Alignment.Center,
                        ) {
                            Text(net.label.take(1), color = net.tint, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                        }
                    }
                    Text(
                        text = net.label,
                        color = if (active) accent else ComposeTokens.primaryText(isDark),
                        fontSize = 11.5.sp,
                        fontWeight = if (active) FontWeight.Bold else FontWeight.SemiBold,
                    )
                }
            }
        }
    }
}

@Composable
private fun PhoneInputCard(
    phone: String,
    phoneError: String,
    recentNumbers: List<String>,
    isDark: Boolean,
    accent: Color,
    onPhoneChanged: (String) -> Unit,
    onPickContact: () -> Unit,
) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Surface(
            shape = RoundedCornerShape(18.dp),
            color = ComposeTokens.card(isDark),
            border = if (phoneError.isNotEmpty()) BorderStroke(1.dp, ComposeTokens.danger) else if (isDark) BorderStroke(1.dp, ComposeTokens.stroke(isDark)) else null,
            shadowElevation = if (isDark) 0.dp else 2.dp,
            modifier = Modifier.fillMaxWidth(),
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 14.dp, vertical = 12.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Icon(Icons.Rounded.PhoneAndroid, contentDescription = null, tint = accent, modifier = Modifier.size(20.dp))
                Spacer(Modifier.width(10.dp))
                Column(modifier = Modifier.weight(1f)) {
                    Text("PHONE NUMBER", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.7.sp)
                    Spacer(Modifier.height(2.dp))
                    BasicTextField(
                        value = phone,
                        onValueChange = onPhoneChanged,
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                        textStyle = TextStyle(
                            color = ComposeTokens.primaryText(isDark),
                            fontSize = 16.sp,
                            fontWeight = FontWeight.SemiBold,
                        ),
                        cursorBrush = SolidColor(accent),
                        decorationBox = { inner ->
                            if (phone.isEmpty()) {
                                Text("0803 000 0000", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.55f), fontSize = 16.sp)
                            }
                            inner()
                        },
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                IconButton(onClick = onPickContact) {
                    Icon(Icons.Rounded.Contacts, contentDescription = "Pick contact", tint = accent)
                }
            }
        }
        if (phoneError.isNotEmpty()) {
            Text(phoneError, color = ComposeTokens.danger, fontSize = 12.sp, fontWeight = FontWeight.Medium, modifier = Modifier.padding(horizontal = 4.dp))
        }
        if (recentNumbers.isNotEmpty()) {
            LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                items(recentNumbers.take(6)) { num ->
                    Surface(
                        shape = CircleShape,
                        color = ComposeTokens.card(isDark),
                        border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                        modifier = Modifier
                            .clip(CircleShape)
                            .clickable { onPhoneChanged(num) },
                    ) {
                        Text(
                            text = num,
                            color = ComposeTokens.primaryText(isDark),
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Medium,
                            modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),
                        )
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ComposeDataScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
    onRefresh: () -> Unit,
) {
    val scope = rememberCoroutineScope()
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val walletBalance = (payload["walletBalance"] as? String) ?: "₦0.00"
    val phone = (payload["phone"] as? String) ?: ""
    val phoneError = (payload["phoneError"] as? String) ?: ""
    val network = (payload["network"] as? String) ?: "mtn"
    val selectedCategory = (payload["selectedCategory"] as? String) ?: ""
    val selectedPlanCode = (payload["selectedPlanCode"] as? String) ?: ""
    val loadingPlans = payload["loadingPlans"] as? Boolean ?: false
    val submitting = payload["submitting"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    @Suppress("UNCHECKED_CAST")
    val categories = (payload["categories"] as? List<String>) ?: emptyList()

    @Suppress("UNCHECKED_CAST")
    val recentNumbers = (payload["recentNumbers"] as? List<String>) ?: emptyList()

    @Suppress("UNCHECKED_CAST")
    val plans = (payload["plans"] as? List<Map<String, Any?>>) ?: emptyList()

    var localPhone by remember(phone) { mutableStateOf(phone) }
    var refreshing by remember { mutableStateOf(false) }

    val visiblePlans = remember(plans, selectedCategory) {
        if (selectedCategory.isBlank()) plans
        else plans.filter { ((it["category"] as? String) ?: "").equals(selectedCategory, ignoreCase = true) }
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        Column(modifier = Modifier.fillMaxSize()) {
            ComposeSubpageHeader(
                title = "Buy Data",
                subtitle = "Balance: $walletBalance",
                isDark = isDark,
                onBack = { onAction("back", emptyMap()) },
                trailing = {
                    IconButton(onClick = { onAction("openHistory", emptyMap()) }) {
                        Icon(Icons.Rounded.History, contentDescription = "History", tint = ComposeTokens.primaryText(isDark))
                    }
                },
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
                    contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 6.dp, bottom = 104.dp),
                    verticalArrangement = Arrangement.spacedBy(14.dp),
                ) {
                    item {
                        NetworkSelectorRow(
                            selected = network,
                            isDark = isDark,
                            accent = accent,
                            onSelect = { onAction("selectNetwork", mapOf("network" to it)) },
                        )
                    }

                    item {
                        PhoneInputCard(
                            phone = localPhone,
                            phoneError = phoneError,
                            recentNumbers = recentNumbers,
                            isDark = isDark,
                            accent = accent,
                            onPhoneChanged = {
                                localPhone = it
                                onAction("phoneChanged", mapOf("phone" to it))
                            },
                            onPickContact = { onAction("pickContact", emptyMap()) },
                        )
                    }

                    if (categories.isNotEmpty()) {
                        item {
                            LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                items(categories) { cat ->
                                    val active = cat.equals(selectedCategory, ignoreCase = true)
                                    Surface(
                                        shape = CircleShape,
                                        color = if (active) accent else ComposeTokens.card(isDark),
                                        border = if (active) null else BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                                        modifier = Modifier
                                            .clip(CircleShape)
                                            .clickable { onAction("selectCategory", mapOf("category" to cat)) },
                                    ) {
                                        Text(
                                            text = cat,
                                            color = if (active) Color.White else ComposeTokens.primaryText(isDark),
                                            fontSize = 12.5.sp,
                                            fontWeight = FontWeight.SemiBold,
                                            modifier = Modifier.padding(horizontal = 14.dp, vertical = 7.dp),
                                        )
                                    }
                                }
                            }
                        }
                    }

                    if (errorMessage.isNotEmpty()) {
                        item {
                            CalmCard(isDark = isDark, borderColor = ComposeTokens.danger.copy(alpha = 0.35f), modifier = Modifier.fillMaxWidth()) {
                                Row(
                                    modifier = Modifier.padding(14.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                                ) {
                                    Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp, modifier = Modifier.weight(1f))
                                    TextButton(onClick = { onAction("retryPlans", emptyMap()) }) { Text("Retry") }
                                }
                            }
                        }
                    }

                    if (loadingPlans && visiblePlans.isEmpty()) {
                        item {
                            Box(modifier = Modifier.fillMaxWidth().padding(vertical = 48.dp), contentAlignment = Alignment.Center) {
                                CircularProgressIndicator(color = accent)
                            }
                        }
                    } else {
                        val rows = visiblePlans.chunked(2)
                        items(rows) { pair ->
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.spacedBy(10.dp),
                            ) {
                                pair.forEach { plan ->
                                    val code = (plan["code"] as? String) ?: ""
                                    val sizeLabel = (plan["size"] as? String) ?: (plan["name"] as? String) ?: ""
                                    val priceLabel = (plan["price"] as? String) ?: ""
                                    val validity = (plan["validity"] as? String) ?: ""
                                    val active = code == selectedPlanCode && code.isNotEmpty()

                                    Surface(
                                        shape = RoundedCornerShape(18.dp),
                                        color = if (active) accent.copy(alpha = if (isDark) 0.22f else 0.08f) else ComposeTokens.card(isDark),
                                        border = BorderStroke(if (active) 1.6.dp else 0.dp, if (active) accent else Color.Transparent),
                                        shadowElevation = if (isDark) 0.dp else 2.dp,
                                        modifier = Modifier
                                            .weight(1f)
                                            .clip(RoundedCornerShape(18.dp))
                                            .clickable { onAction("selectPlan", mapOf("planCode" to code)) },
                                    ) {
                                        Column(
                                            modifier = Modifier.padding(14.dp),
                                            verticalArrangement = Arrangement.spacedBy(4.dp),
                                        ) {
                                            Text(
                                                text = sizeLabel,
                                                color = ComposeTokens.primaryText(isDark),
                                                fontSize = 16.sp,
                                                fontWeight = FontWeight.ExtraBold,
                                                maxLines = 1,
                                                overflow = TextOverflow.Ellipsis,
                                            )
                                            Text(
                                                text = priceLabel,
                                                color = accent,
                                                fontSize = 15.sp,
                                                fontWeight = FontWeight.Bold,
                                            )
                                            if (validity.isNotEmpty()) {
                                                Text(
                                                    text = validity,
                                                    color = ComposeTokens.secondaryText(isDark),
                                                    fontSize = 11.5.sp,
                                                    maxLines = 1,
                                                )
                                            }
                                        }
                                    }
                                }
                                if (pair.size == 1) Spacer(Modifier.weight(1f))
                            }
                        }
                    }
                }
            }
        }

        // Bottom Sticky Buy Capsule
        Surface(
            color = ComposeTokens.bg(isDark).copy(alpha = 0.96f),
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .fillMaxWidth()
                .navigationBarsPadding(),
        ) {
            Box(modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp)) {
                PrimaryCapsuleButton(
                    label = if (submitting) "Processing..." else "Buy Data",
                    accent = accent,
                    loading = submitting,
                    enabled = selectedPlanCode.isNotEmpty() && !submitting,
                    onClick = { onAction("buy", emptyMap()) },
                )
            }
        }
    }
}

@Composable
fun ComposeAirtimeScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val walletBalance = (payload["walletBalance"] as? String) ?: "₦0.00"
    val phone = (payload["phone"] as? String) ?: ""
    val amount = (payload["amount"] as? String) ?: ""
    val network = (payload["network"] as? String) ?: "mtn"
    val loading = payload["loading"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    @Suppress("UNCHECKED_CAST")
    val recentNumbers = (payload["recentNumbers"] as? List<String>) ?: emptyList()

    var localPhone by remember(phone) { mutableStateOf(phone) }
    var localAmount by remember(amount) { mutableStateOf(amount) }
    val quickAmounts = listOf("100", "200", "500", "1000", "2000", "5000")

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        Column(modifier = Modifier.fillMaxSize()) {
            ComposeSubpageHeader(
                title = "Buy Airtime",
                subtitle = "Balance: $walletBalance",
                isDark = isDark,
                onBack = { onAction("back", emptyMap()) },
                trailing = {
                    IconButton(onClick = { onAction("openHistory", emptyMap()) }) {
                        Icon(Icons.Rounded.History, contentDescription = "History", tint = ComposeTokens.primaryText(isDark))
                    }
                },
            )

            LazyColumn(
                modifier = Modifier.weight(1f),
                contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 6.dp, bottom = 104.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp),
            ) {
                item {
                    NetworkSelectorRow(
                        selected = network,
                        isDark = isDark,
                        accent = accent,
                        onSelect = { onAction("selectNetwork", mapOf("network" to it)) },
                    )
                }

                item {
                    PhoneInputCard(
                        phone = localPhone,
                        phoneError = "",
                        recentNumbers = recentNumbers,
                        isDark = isDark,
                        accent = accent,
                        onPhoneChanged = {
                            localPhone = it
                            onAction("phoneChanged", mapOf("phone" to it))
                        },
                        onPickContact = { onAction("pickContact", emptyMap()) },
                    )
                }

                item {
                    Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = ComposeTokens.card(isDark),
                        shadowElevation = if (isDark) 0.dp else 2.dp,
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Column(
                            modifier = Modifier.padding(16.dp),
                            verticalArrangement = Arrangement.spacedBy(14.dp),
                        ) {
                            Text("AMOUNT", color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text("₦", color = ComposeTokens.primaryText(isDark), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold)
                                Spacer(Modifier.width(6.dp))
                                BasicTextField(
                                    value = localAmount,
                                    onValueChange = { next ->
                                        val digits = next.filter { it.isDigit() }
                                        localAmount = digits
                                        onAction("amountChanged", mapOf("amount" to digits))
                                    },
                                    singleLine = true,
                                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                    textStyle = TextStyle(
                                        color = ComposeTokens.primaryText(isDark),
                                        fontSize = 30.sp,
                                        fontWeight = FontWeight.ExtraBold,
                                    ),
                                    cursorBrush = SolidColor(accent),
                                    decorationBox = { inner ->
                                        if (localAmount.isEmpty()) {
                                            Text("0", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.4f), fontSize = 30.sp, fontWeight = FontWeight.ExtraBold)
                                        }
                                        inner()
                                    },
                                    modifier = Modifier.fillMaxWidth(),
                                )
                            }

                            quickAmounts.chunked(3).forEach { row ->
                                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                    row.forEach { amt ->
                                        val active = localAmount == amt
                                        Surface(
                                            shape = RoundedCornerShape(12.dp),
                                            color = if (active) accent else if (isDark) Color.White.copy(alpha = 0.06f) else Color(0xFFF1F5F9),
                                            modifier = Modifier
                                                .weight(1f)
                                                .clip(RoundedCornerShape(12.dp))
                                                .clickable {
                                                    localAmount = amt
                                                    onAction("amountChanged", mapOf("amount" to amt))
                                                },
                                        ) {
                                            Box(modifier = Modifier.padding(vertical = 10.dp), contentAlignment = Alignment.Center) {
                                                Text(
                                                    text = "₦$amt",
                                                    color = if (active) Color.White else ComposeTokens.primaryText(isDark),
                                                    fontSize = 13.5.sp,
                                                    fontWeight = FontWeight.Bold,
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                if (errorMessage.isNotEmpty()) {
                    item {
                        Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp, fontWeight = FontWeight.Medium, modifier = Modifier.padding(horizontal = 4.dp))
                    }
                }
            }
        }

        Surface(
            color = ComposeTokens.bg(isDark).copy(alpha = 0.96f),
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .fillMaxWidth()
                .navigationBarsPadding(),
        ) {
            Box(modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp)) {
                PrimaryCapsuleButton(
                    label = if (loading) "Processing..." else "Buy Airtime",
                    accent = accent,
                    loading = loading,
                    enabled = localPhone.isNotBlank() && localAmount.isNotBlank() && !loading,
                    onClick = { onAction("buy", emptyMap()) },
                )
            }
        }
    }
}
