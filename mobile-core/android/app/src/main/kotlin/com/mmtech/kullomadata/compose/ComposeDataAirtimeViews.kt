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
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextDecoration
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
        horizontalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        networkChoices.forEach { net ->
            val active = selected.equals(net.id, ignoreCase = true)
            val bitmap = remember(net.asset) { ComposeTokens.loadFlutterAsset(context, net.asset) }
            SpringPressable(
                onClick = { onSelect(net.id) },
                modifier = Modifier.weight(1f),
            ) {
                Surface(
                    shape = RoundedCornerShape(17.dp),
                    color = ComposeTokens.card(isDark),
                    border = BorderStroke(
                        width = if (active) 1.8.dp else 1.dp,
                        color = if (active) net.tint else ComposeTokens.stroke(isDark),
                    ),
                    shadowElevation = 0.dp,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(vertical = 11.dp, horizontal = 4.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(6.dp),
                    ) {
                        if (bitmap != null) {
                            Image(
                                bitmap = bitmap,
                                contentDescription = net.label,
                                contentScale = ContentScale.Fit,
                                modifier = Modifier
                                    .size(38.dp)
                                    .clip(RoundedCornerShape(11.dp)),
                            )
                        } else {
                            Box(
                                modifier = Modifier
                                    .size(38.dp)
                                    .clip(RoundedCornerShape(11.dp))
                                    .background(net.tint.copy(alpha = 0.15f)),
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(net.label.take(1), color = net.tint, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                            }
                        }
                        Text(
                            text = net.label,
                            color = if (active) ComposeTokens.primaryText(isDark) else ComposeTokens.secondaryText(isDark),
                            fontSize = 11.5.sp,
                            fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                        )
                    }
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
    beneficiaries: List<Map<String, Any?>> = emptyList(),
    clipboardPhone: String = "",
    isDark: Boolean,
    accent: Color,
    onPhoneChanged: (String) -> Unit,
    onPickContact: () -> Unit,
    onPasteClipboard: (() -> Unit)? = null,
    onSaveBeneficiary: (() -> Unit)? = null,
    onSelectBeneficiary: ((Map<String, Any?>) -> Unit)? = null,
    onDeleteBeneficiary: ((String) -> Unit)? = null,
) {
    val canSave = phone.filter { it.isDigit() }.length >= 10 && onSaveBeneficiary != null
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Surface(
            shape = RoundedCornerShape(20.dp),
            color = ComposeTokens.card(isDark),
            border = if (phoneError.isNotEmpty()) BorderStroke(1.2.dp, ComposeTokens.danger) else BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
            shadowElevation = 0.dp,
            modifier = Modifier.fillMaxWidth(),
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp, vertical = 13.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Box(
                    modifier = Modifier
                        .size(36.dp)
                        .clip(RoundedCornerShape(10.dp))
                        .background(accent.copy(alpha = 0.10f)),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(Icons.Rounded.PhoneAndroid, contentDescription = null, tint = accent, modifier = Modifier.size(18.dp))
                }
                Spacer(Modifier.width(12.dp))
                Column(modifier = Modifier.weight(1f)) {
                    Text("RECIPIENT NUMBER", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
                    Spacer(Modifier.height(2.dp))
                    BasicTextField(
                        value = phone,
                        onValueChange = onPhoneChanged,
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                        textStyle = TextStyle(
                            color = ComposeTokens.primaryText(isDark),
                            fontSize = 17.sp,
                            fontWeight = FontWeight.Bold,
                            letterSpacing = 0.4.sp,
                        ),
                        cursorBrush = SolidColor(accent),
                        decorationBox = { inner ->
                            if (phone.isEmpty()) {
                                Text("0803 000 0000", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.45f), fontSize = 17.sp, fontWeight = FontWeight.Medium)
                            }
                            inner()
                        },
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                if (canSave) {
                    Surface(
                        shape = CircleShape,
                        color = Color(0xFFF59E0B).copy(alpha = 0.12f),
                        modifier = Modifier
                            .size(34.dp)
                            .clip(CircleShape)
                            .clickable { onSaveBeneficiary?.invoke() },
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            Icon(Icons.Rounded.BookmarkAdd, contentDescription = "Save beneficiary", tint = Color(0xFFD97706), modifier = Modifier.size(17.dp))
                        }
                    }
                    Spacer(Modifier.width(6.dp))
                }
                Surface(
                    shape = CircleShape,
                    color = accent.copy(alpha = 0.10f),
                    modifier = Modifier
                        .size(36.dp)
                        .clip(CircleShape)
                        .clickable { onPickContact() },
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Icon(Icons.Rounded.Contacts, contentDescription = "Pick contact", tint = accent, modifier = Modifier.size(17.dp))
                    }
                }
            }
        }
        if (phoneError.isNotEmpty()) {
            Text(phoneError, color = ComposeTokens.danger, fontSize = 12.sp, fontWeight = FontWeight.Medium, modifier = Modifier.padding(horizontal = 4.dp))
        }
        if (clipboardPhone.isNotEmpty() && clipboardPhone != phone.filter { it.isDigit() } && onPasteClipboard != null) {
            Surface(
                shape = CircleShape,
                color = accent.copy(alpha = 0.10f),
                border = BorderStroke(1.dp, accent.copy(alpha = 0.35f)),
                modifier = Modifier
                    .clip(CircleShape)
                    .clickable { onPasteClipboard() },
            ) {
                Row(
                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 7.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp),
                ) {
                    Icon(Icons.Rounded.ContentPaste, contentDescription = null, tint = accent, modifier = Modifier.size(14.dp))
                    Text(
                        text = "Paste $clipboardPhone",
                        color = accent,
                        fontSize = 12.sp,
                        fontWeight = FontWeight.Bold,
                    )
                }
            }
        }
        if (beneficiaries.isNotEmpty() && onSelectBeneficiary != null) {
            LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                items(beneficiaries) { ben ->
                    val bid = (ben["id"] as? String) ?: ""
                    val label = (ben["label"] as? String) ?: ""
                    val identifier = (ben["identifier"] as? String) ?: ""
                    val isMatch = phone.filter { it.isDigit() } == identifier.filter { it.isDigit() } && identifier.isNotEmpty()
                    Surface(
                        shape = CircleShape,
                        color = if (isMatch) accent.copy(alpha = 0.12f) else ComposeTokens.card(isDark),
                        border = BorderStroke(1.dp, if (isMatch) accent else ComposeTokens.stroke(isDark)),
                        shadowElevation = 0.dp,
                        modifier = Modifier
                            .clip(CircleShape)
                            .clickable { onSelectBeneficiary(ben) },
                    ) {
                        Row(
                            modifier = Modifier.padding(start = 10.dp, end = 8.dp, top = 6.dp, bottom = 6.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(5.dp),
                        ) {
                            Icon(Icons.Rounded.Star, contentDescription = null, tint = Color(0xFFF59E0B), modifier = Modifier.size(13.dp))
                            Text(
                                text = "$label • $identifier",
                                color = if (isMatch) accent else ComposeTokens.primaryText(isDark),
                                fontSize = 12.sp,
                                fontWeight = FontWeight.SemiBold,
                            )
                            if (onDeleteBeneficiary != null && bid.isNotEmpty()) {
                                Icon(
                                    imageVector = Icons.Rounded.Close,
                                    contentDescription = "Remove",
                                    tint = ComposeTokens.secondaryText(isDark),
                                    modifier = Modifier
                                        .size(14.dp)
                                        .clickable { onDeleteBeneficiary(bid) },
                                )
                            }
                        }
                    }
                }
            }
        }
        if (recentNumbers.isNotEmpty()) {
            LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                items(recentNumbers.take(6)) { num ->
                    Surface(
                        shape = CircleShape,
                        color = ComposeTokens.card(isDark),
                        border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                        shadowElevation = 0.dp,
                        modifier = Modifier
                            .clip(CircleShape)
                            .clickable { onPhoneChanged(num) },
                    ) {
                        Row(
                            modifier = Modifier.padding(horizontal = 12.dp, vertical = 7.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(5.dp),
                        ) {
                            Icon(Icons.Rounded.History, contentDescription = null, tint = accent, modifier = Modifier.size(13.dp))
                            Text(
                                text = num,
                                color = ComposeTokens.primaryText(isDark),
                                fontSize = 12.sp,
                                fontWeight = FontWeight.SemiBold,
                            )
                        }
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
    val beneficiaries = (payload["beneficiaries"] as? List<Map<String, Any?>>) ?: emptyList()
    val clipboardPhone = (payload["clipboardPhone"] as? String) ?: ""
    val promoBanner = (payload["promoBanner"] as? String) ?: ""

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
                subtitle = "Wallet: $walletBalance",
                isDark = isDark,
                onBack = { onAction("back", emptyMap()) },
                trailing = {
                    Surface(
                        shape = CircleShape,
                        color = ComposeTokens.card(isDark),
                        shadowElevation = 0.dp,
                        border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                        modifier = Modifier
                            .size(38.dp)
                            .clip(CircleShape)
                            .clickable { onAction("openHistory", emptyMap()) },
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            Icon(Icons.Rounded.History, contentDescription = "History", tint = ComposeTokens.primaryText(isDark), modifier = Modifier.size(19.dp))
                        }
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
                    contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 6.dp, bottom = 108.dp),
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
                            beneficiaries = beneficiaries,
                            clipboardPhone = clipboardPhone,
                            isDark = isDark,
                            accent = accent,
                            onPhoneChanged = {
                                localPhone = it
                                onAction("phoneChanged", mapOf("phone" to it))
                            },
                            onPickContact = { onAction("pickContact", emptyMap()) },
                            onPasteClipboard = {
                                localPhone = clipboardPhone
                                onAction("pasteClipboardPhone", mapOf("phone" to clipboardPhone))
                            },
                            onSaveBeneficiary = { onAction("saveBeneficiary", emptyMap()) },
                            onSelectBeneficiary = { ben ->
                                val idVal = (ben["identifier"] as? String) ?: ""
                                val prov = (ben["provider"] as? String) ?: ""
                                if (idVal.isNotEmpty()) localPhone = idVal
                                onAction("selectBeneficiary", mapOf("identifier" to idVal, "provider" to prov))
                            },
                            onDeleteBeneficiary = { id ->
                                onAction("deleteBeneficiary", mapOf("id" to id))
                            },
                        )
                    }

                    item {
                        PromoBannerPill(
                            promoBanner = promoBanner,
                            isDark = isDark,
                            accent = accent,
                            onTap = { onAction("enterPromoCode", emptyMap()) },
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
                                        shadowElevation = 0.dp,
                                        modifier = Modifier
                                            .clip(CircleShape)
                                            .clickable { onAction("selectCategory", mapOf("category" to cat)) },
                                    ) {
                                        Text(
                                            text = cat,
                                            color = if (active) Color.White else ComposeTokens.primaryText(isDark),
                                            fontSize = 12.5.sp,
                                            fontWeight = FontWeight.Bold,
                                            modifier = Modifier.padding(horizontal = 15.dp, vertical = 8.dp),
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
                        // 1:1 with iPhone NativeDataView 2-column fintech grid
                        items(visiblePlans.chunked(2)) { pair ->
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.spacedBy(11.dp),
                            ) {
                                pair.forEach { plan ->
                                    val code = (plan["planCode"] as? String) ?: (plan["code"] as? String) ?: ""
                                    val capacity = (plan["capacity"] as? String)
                                        ?: (plan["title"] as? String)
                                        ?: (plan["size"] as? String)
                                        ?: ""
                                    val rawPrice = (plan["price"] as? String) ?: ""
                                    val priceLabel = if (rawPrice.startsWith("₦")) rawPrice else "₦$rawPrice"
                                    val rawOldPrice = (plan["oldPrice"] as? String) ?: ""
                                    val oldPriceLabel = if (rawOldPrice.isNotEmpty()) {
                                        if (rawOldPrice.startsWith("₦")) rawOldPrice else "₦$rawOldPrice"
                                    } else ""
                                    val promoActive = (plan["promoActive"] as? Boolean) ?: oldPriceLabel.isNotEmpty()
                                    val promoLabel = ((plan["promoLabel"] as? String) ?: "").trim()
                                    val cashbackLabel = ((plan["cashbackLabel"] as? String) ?: "").trim()
                                    val badgeText = when {
                                        promoLabel.isNotEmpty() -> promoLabel
                                        promoActive && oldPriceLabel.isNotEmpty() -> "PROMO"
                                        else -> ""
                                    }
                                    val validity = (plan["validity"] as? String) ?: ""
                                    val active = code == selectedPlanCode && code.isNotEmpty()

                                    SpringPressable(
                                        onClick = { onAction("selectPlan", mapOf("planCode" to code)) },
                                        modifier = Modifier.weight(1f),
                                    ) {
                                        Surface(
                                            shape = RoundedCornerShape(18.dp),
                                            color = if (active) accent.copy(alpha = if (isDark) 0.14f else 0.05f) else ComposeTokens.card(isDark),
                                            border = BorderStroke(
                                                width = if (active) 1.8.dp else 1.dp,
                                                color = if (active) accent else ComposeTokens.stroke(isDark),
                                            ),
                                            shadowElevation = 0.dp,
                                            modifier = Modifier
                                                .fillMaxWidth()
                                                .heightIn(min = 108.dp),
                                        ) {
                                            Column(
                                                modifier = Modifier
                                                    .fillMaxWidth()
                                                    .padding(14.dp),
                                                verticalArrangement = Arrangement.SpaceBetween,
                                            ) {
                                                Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                                    Row(
                                                        modifier = Modifier.fillMaxWidth(),
                                                        verticalAlignment = Alignment.CenterVertically,
                                                    ) {
                                                        Text(
                                                            text = capacity,
                                                            color = ComposeTokens.primaryText(isDark),
                                                            fontSize = 20.sp,
                                                            fontWeight = FontWeight.Bold,
                                                            maxLines = 1,
                                                            overflow = TextOverflow.Ellipsis,
                                                            modifier = Modifier.weight(1f),
                                                        )
                                                        if (active) {
                                                            Icon(
                                                                imageVector = Icons.Rounded.CheckCircle,
                                                                contentDescription = null,
                                                                tint = accent,
                                                                modifier = Modifier.size(18.dp),
                                                            )
                                                        } else if (badgeText.isNotEmpty()) {
                                                            Surface(
                                                                shape = CircleShape,
                                                                color = Color(0xFFF59E0B).copy(alpha = 0.14f),
                                                            ) {
                                                                Text(
                                                                    text = badgeText.uppercase(),
                                                                    color = Color(0xFFD97706),
                                                                    fontSize = 9.sp,
                                                                    fontWeight = FontWeight.ExtraBold,
                                                                    letterSpacing = 0.3.sp,
                                                                    maxLines = 1,
                                                                    modifier = Modifier.padding(horizontal = 7.dp, vertical = 2.dp),
                                                                )
                                                            }
                                                        }
                                                    }
                                                    if (validity.isNotEmpty()) {
                                                        Text(
                                                            text = validity,
                                                            color = ComposeTokens.secondaryText(isDark),
                                                            fontSize = 11.5.sp,
                                                            maxLines = 1,
                                                            overflow = TextOverflow.Ellipsis,
                                                        )
                                                    }
                                                }
                                                Spacer(Modifier.height(10.dp))
                                                Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                                    Row(
                                                        verticalAlignment = Alignment.CenterVertically,
                                                        horizontalArrangement = Arrangement.spacedBy(6.dp),
                                                    ) {
                                                        Text(
                                                            text = priceLabel,
                                                            color = if (active) accent else ComposeTokens.primaryText(isDark),
                                                            fontSize = 16.5.sp,
                                                            fontWeight = FontWeight.Bold,
                                                            maxLines = 1,
                                                        )
                                                        if (oldPriceLabel.isNotEmpty()) {
                                                            Text(
                                                                text = oldPriceLabel,
                                                                color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.72f),
                                                                fontSize = 11.5.sp,
                                                                fontWeight = FontWeight.Medium,
                                                                textDecoration = TextDecoration.LineThrough,
                                                                maxLines = 1,
                                                                overflow = TextOverflow.Ellipsis,
                                                            )
                                                        }
                                                    }
                                                    if (cashbackLabel.isNotEmpty()) {
                                                        Surface(
                                                            shape = RoundedCornerShape(6.dp),
                                                            color = Color(0xFF00BFA5).copy(alpha = 0.12f),
                                                        ) {
                                                            Text(
                                                                text = cashbackLabel,
                                                                color = Color(0xFF00897B),
                                                                fontSize = 9.5.sp,
                                                                fontWeight = FontWeight.Bold,
                                                                maxLines = 1,
                                                                overflow = TextOverflow.Ellipsis,
                                                                modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp),
                                                            )
                                                        }
                                                    }
                                                }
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

        val selectedPlan = remember(visiblePlans, plans, selectedPlanCode) {
            (visiblePlans + plans).firstOrNull {
                ((it["planCode"] as? String) ?: (it["code"] as? String) ?: "") == selectedPlanCode && selectedPlanCode.isNotEmpty()
            }
        }
        val context = LocalContext.current
        val selectedNetAsset = remember(network) {
            networkChoices.firstOrNull { it.id.equals(network, ignoreCase = true) }?.asset ?: "assets/networks/mtn.png"
        }
        val netBmp = remember(selectedNetAsset) { ComposeTokens.loadFlutterAsset(context, selectedNetAsset) }

        if (selectedPlan != null) {
            val cap = (selectedPlan["capacity"] as? String) ?: (selectedPlan["title"] as? String) ?: ""
            val rawPrice = (selectedPlan["price"] as? String) ?: ""
            val priceLabel = if (rawPrice.startsWith("₦")) rawPrice else "₦$rawPrice"

            Surface(
                color = ComposeTokens.card(isDark),
                shadowElevation = 10.dp,
                border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .fillMaxWidth()
                    .navigationBarsPadding(),
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    if (netBmp != null) {
                        Image(
                            bitmap = netBmp,
                            contentDescription = network,
                            contentScale = ContentScale.Crop,
                            modifier = Modifier
                                .size(36.dp)
                                .clip(RoundedCornerShape(10.dp)),
                        )
                    }
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "${network.uppercase()} • $cap",
                            color = ComposeTokens.secondaryText(isDark),
                            fontSize = 11.5.sp,
                            fontWeight = FontWeight.Medium,
                            maxLines = 1,
                        )
                        Text(
                            text = priceLabel,
                            color = ComposeTokens.primaryText(isDark),
                            fontSize = 18.sp,
                            fontWeight = FontWeight.ExtraBold,
                        )
                    }
                    SpringPressable(
                        onClick = { onAction("buy", emptyMap()) },
                        enabled = !submitting,
                        modifier = Modifier
                            .height(46.dp)
                            .clip(CircleShape)
                            .background(accent)
                            .padding(horizontal = 24.dp),
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            Text(
                                text = if (submitting) "..." else "Continue",
                                color = Color.White,
                                fontSize = 15.sp,
                                fontWeight = FontWeight.Bold,
                            )
                        }
                    }
                }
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

    @Suppress("UNCHECKED_CAST")
    val beneficiaries = (payload["beneficiaries"] as? List<Map<String, Any?>>) ?: emptyList()
    val clipboardPhone = (payload["clipboardPhone"] as? String) ?: ""
    val promoBanner = (payload["promoBanner"] as? String) ?: ""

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
                subtitle = "Wallet: $walletBalance",
                isDark = isDark,
                onBack = { onAction("back", emptyMap()) },
                trailing = {
                    Surface(
                        shape = CircleShape,
                        color = ComposeTokens.card(isDark),
                        shadowElevation = 0.dp,
                        border = BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                        modifier = Modifier
                            .size(38.dp)
                            .clip(CircleShape)
                            .clickable { onAction("openHistory", emptyMap()) },
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            Icon(Icons.Rounded.History, contentDescription = "History", tint = ComposeTokens.primaryText(isDark), modifier = Modifier.size(19.dp))
                        }
                    }
                },
            )

            LazyColumn(
                modifier = Modifier.weight(1f),
                contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 6.dp, bottom = 108.dp),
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
                        beneficiaries = beneficiaries,
                        clipboardPhone = clipboardPhone,
                        isDark = isDark,
                        accent = accent,
                        onPhoneChanged = {
                            localPhone = it
                            onAction("phoneChanged", mapOf("phone" to it))
                        },
                        onPickContact = { onAction("pickContact", emptyMap()) },
                        onPasteClipboard = {
                            localPhone = clipboardPhone
                            onAction("pasteClipboardPhone", mapOf("phone" to clipboardPhone))
                        },
                        onSaveBeneficiary = { onAction("saveBeneficiary", emptyMap()) },
                        onSelectBeneficiary = { ben ->
                            val idVal = (ben["identifier"] as? String) ?: ""
                            val prov = (ben["provider"] as? String) ?: ""
                            if (idVal.isNotEmpty()) localPhone = idVal
                            onAction("selectBeneficiary", mapOf("identifier" to idVal, "provider" to prov))
                        },
                        onDeleteBeneficiary = { id ->
                            onAction("deleteBeneficiary", mapOf("id" to id))
                        },
                    )
                }

                item {
                    PromoBannerPill(
                        promoBanner = promoBanner,
                        isDark = isDark,
                        accent = accent,
                        onTap = { onAction("enterPromoCode", emptyMap()) },
                    )
                }

                item {
                    Surface(
                        shape = RoundedCornerShape(22.dp),
                        color = ComposeTokens.card(isDark),
                        shadowElevation = 0.dp,
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Box(
                            modifier = Modifier
                                .background(
                                    Brush.verticalGradient(
                                        colors = if (isDark) listOf(accent.copy(alpha = 0.12f), Color.Transparent)
                                        else listOf(Color(0xFFF6F9FF), Color.White),
                                    ),
                                )
                                .padding(18.dp),
                        ) {
                            Column(verticalArrangement = Arrangement.spacedBy(16.dp)) {
                                Text("AMOUNT", color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("₦", color = ComposeTokens.primaryText(isDark), fontSize = 32.sp, fontWeight = FontWeight.ExtraBold)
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
                                            fontSize = 34.sp,
                                            fontWeight = FontWeight.ExtraBold,
                                        ),
                                        cursorBrush = SolidColor(accent),
                                        decorationBox = { inner ->
                                            if (localAmount.isEmpty()) {
                                                Text("0", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.35f), fontSize = 34.sp, fontWeight = FontWeight.ExtraBold)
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
                                            SpringPressable(
                                                onClick = {
                                                    localAmount = amt
                                                    onAction("amountChanged", mapOf("amount" to amt))
                                                },
                                                modifier = Modifier.weight(1f),
                                            ) {
                                                Surface(
                                                    shape = CircleShape,
                                                    color = if (active) accent else if (isDark) Color.White.copy(alpha = 0.08f) else Color(0xFFF1F5F9),
                                                    modifier = Modifier.fillMaxWidth(),
                                                ) {
                                                    Box(modifier = Modifier.padding(vertical = 11.dp), contentAlignment = Alignment.Center) {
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

@Composable
private fun PromoBannerPill(
    promoBanner: String,
    isDark: Boolean,
    accent: Color,
    onTap: () -> Unit,
) {
    val active = promoBanner.isNotEmpty()
    val bg = if (active) Color(0xFF10B981).copy(alpha = 0.11f) else ComposeTokens.card(isDark)
    val stroke = if (active) Color(0xFF10B981).copy(alpha = 0.38f) else ComposeTokens.stroke(isDark)
    val fg = if (active) Color(0xFF059669) else ComposeTokens.secondaryText(isDark)
    Surface(
        shape = RoundedCornerShape(14.dp),
        color = bg,
        border = BorderStroke(1.dp, stroke),
        shadowElevation = 0.dp,
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(14.dp))
            .clickable { onTap() },
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 14.dp, vertical = 10.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            Icon(
                imageVector = if (active) Icons.Rounded.LocalOffer else Icons.Rounded.ConfirmationNumber,
                contentDescription = null,
                tint = if (active) Color(0xFF10B981) else accent,
                modifier = Modifier.size(16.dp),
            )
            Text(
                text = if (active) "Promo Active: $promoBanner" else "Have a promo code? Tap to apply",
                color = fg,
                fontSize = 12.5.sp,
                fontWeight = if (active) FontWeight.Bold else FontWeight.SemiBold,
                modifier = Modifier.weight(1f),
            )
            Text(
                text = if (active) "Change" else "Apply",
                color = if (active) Color(0xFF059669) else accent,
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold,
            )
        }
    }
}
