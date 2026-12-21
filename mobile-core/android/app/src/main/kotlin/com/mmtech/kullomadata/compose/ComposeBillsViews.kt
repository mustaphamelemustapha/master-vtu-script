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
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
private fun StepProgressBar(step: Int, labels: List<String>, accent: Color, isDark: Boolean) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 6.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        labels.forEachIndexed { idx, label ->
            val active = idx <= step
            Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(4.dp)
                        .clip(CircleShape)
                        .background(if (active) accent else ComposeTokens.secondaryText(isDark).copy(alpha = 0.2f)),
                )
                Text(
                    text = label,
                    color = if (idx == step) accent else ComposeTokens.secondaryText(isDark),
                    fontSize = 11.sp,
                    fontWeight = if (idx == step) FontWeight.Bold else FontWeight.Medium,
                    maxLines = 1,
                )
            }
        }
    }
}

@Composable
fun ComposeElectricityScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val context = LocalContext.current
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val walletBalance = (payload["walletBalance"] as? String) ?: "₦0.00"
    val step = (payload["step"] as? Number)?.toInt() ?: 0
    val loadingCatalog = payload["loadingCatalog"] as? Boolean ?: false
    val selectedDiscoName = (payload["selectedDiscoName"] as? String) ?: ""
    val meterType = (payload["meterType"] as? String) ?: "prepaid"
    val meterNumber = (payload["meterNumber"] as? String) ?: ""
    val verifying = payload["verifying"] as? Boolean ?: false
    val customerName = (payload["customerName"] as? String) ?: ""
    val customerAddress = (payload["customerAddress"] as? String) ?: ""
    val amount = (payload["amount"] as? String) ?: ""
    val phone = (payload["phone"] as? String) ?: ""
    val submitting = payload["submitting"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    @Suppress("UNCHECKED_CAST")
    val discos = (payload["discos"] as? List<Map<String, Any?>>) ?: emptyList()

    @Suppress("UNCHECKED_CAST")
    val beneficiaries = (payload["beneficiaries"] as? List<Map<String, Any?>>) ?: emptyList()

    var searchQuery by remember { mutableStateOf("") }
    var localMeter by remember(meterNumber) { mutableStateOf(meterNumber) }
    var localAmount by remember(amount) { mutableStateOf(amount) }
    var localPhone by remember(phone) { mutableStateOf(phone) }
    val quickAmounts = listOf("1000", "2000", "5000", "10000", "15000", "20000")

    val filteredDiscos = remember(discos, searchQuery) {
        if (searchQuery.isBlank()) discos
        else discos.filter { ((it["name"] as? String) ?: "").contains(searchQuery, ignoreCase = true) }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        ComposeSubpageHeader(
            title = if (step == 0) "Electricity" else selectedDiscoName.ifBlank { "Electricity" },
            subtitle = "Wallet: $walletBalance",
            isDark = isDark,
            onBack = {
                if (step > 0) onAction("stepBack", emptyMap())
                else onAction("back", emptyMap())
            },
            trailing = {
                Surface(
                    shape = CircleShape,
                    color = ComposeTokens.card(isDark),
                    shadowElevation = 0.dp,
                    modifier = Modifier.size(38.dp).clip(CircleShape).clickable { onAction("openHistory", emptyMap()) },
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Icon(Icons.Rounded.History, contentDescription = "History", tint = ComposeTokens.primaryText(isDark), modifier = Modifier.size(19.dp))
                    }
                }
            },
        )

        StepProgressBar(step = step, labels = listOf("1. Provider", "2. Meter", "3. Amount"), accent = accent, isDark = isDark)

        when (step) {
            0 -> {
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    contentPadding = PaddingValues(16.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    item {
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = ComposeTokens.card(isDark),
                            shadowElevation = 0.dp,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Row(
                                modifier = Modifier.padding(horizontal = 14.dp, vertical = 12.dp),
                                verticalAlignment = Alignment.CenterVertically,
                            ) {
                                Icon(Icons.Rounded.Search, contentDescription = null, tint = ComposeTokens.secondaryText(isDark), modifier = Modifier.size(18.dp))
                                Spacer(Modifier.width(8.dp))
                                BasicTextField(
                                    value = searchQuery,
                                    onValueChange = { searchQuery = it },
                                    singleLine = true,
                                    textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 15.sp),
                                    cursorBrush = SolidColor(accent),
                                    decorationBox = { inner ->
                                        if (searchQuery.isEmpty()) Text("Search electricity provider...", color = ComposeTokens.secondaryText(isDark), fontSize = 15.sp)
                                        inner()
                                    },
                                    modifier = Modifier.fillMaxWidth(),
                                )
                            }
                        }
                    }

                    if (beneficiaries.isNotEmpty()) {
                        item {
                            SavedBillBeneficiaryRow(
                                beneficiaries = beneficiaries,
                                currentIdentifier = localMeter,
                                accent = accent,
                                isDark = isDark,
                                onSelect = { ben ->
                                    val idVal = (ben["identifier"] as? String) ?: ""
                                    val prov = (ben["provider"] as? String) ?: ""
                                    localMeter = idVal
                                    onAction("selectBeneficiary", mapOf("identifier" to idVal, "provider" to prov))
                                },
                                onDelete = { bid -> onAction("deleteBeneficiary", mapOf("id" to bid)) },
                            )
                        }
                    }

                    if (loadingCatalog && discos.isEmpty()) {
                        item {
                            Box(Modifier.fillMaxWidth().padding(48.dp), contentAlignment = Alignment.Center) {
                                CircularProgressIndicator(color = accent)
                            }
                        }
                    } else {
                        items(filteredDiscos.chunked(2)) { pair ->
                            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                                pair.forEach { disco ->
                                    val id = (disco["id"] as? String) ?: ""
                                    val name = (disco["name"] as? String) ?: ""
                                    val imgPath = (disco["imagePath"] as? String) ?: ""
                                    val bmp = remember(imgPath) { ComposeTokens.loadFlutterAsset(context, imgPath) }

                                    SpringPressable(
                                        onClick = { onAction("selectDisco", mapOf("id" to id)) },
                                        modifier = Modifier.weight(1f),
                                    ) {
                                        Surface(
                                            shape = RoundedCornerShape(20.dp),
                                            color = ComposeTokens.card(isDark),
                                            shadowElevation = 0.dp,
                                            modifier = Modifier.fillMaxWidth(),
                                        ) {
                                            Column(
                                                modifier = Modifier.padding(16.dp),
                                                horizontalAlignment = Alignment.CenterHorizontally,
                                                verticalArrangement = Arrangement.spacedBy(10.dp),
                                            ) {
                                                if (bmp != null) {
                                                    Image(bmp, contentDescription = name, contentScale = ContentScale.Crop, modifier = Modifier.size(52.dp).clip(RoundedCornerShape(14.dp)))
                                                } else {
                                                    Box(
                                                        modifier = Modifier.size(52.dp).clip(RoundedCornerShape(14.dp)).background(Color(0xFFF59E0B).copy(alpha = 0.14f)),
                                                        contentAlignment = Alignment.Center,
                                                    ) {
                                                        Icon(Icons.Rounded.Bolt, contentDescription = null, tint = Color(0xFFF59E0B), modifier = Modifier.size(26.dp))
                                                    }
                                                }
                                                Text(
                                                    text = name,
                                                    color = ComposeTokens.primaryText(isDark),
                                                    fontWeight = FontWeight.Bold,
                                                    fontSize = 13.5.sp,
                                                    textAlign = TextAlign.Center,
                                                    maxLines = 2,
                                                    overflow = TextOverflow.Ellipsis,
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

            1 -> {
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    contentPadding = PaddingValues(16.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp),
                ) {
                    item {
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = if (isDark) Color.White.copy(alpha = 0.06f) else Color(0xFFE2E8F0).copy(alpha = 0.65f),
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Row(modifier = Modifier.padding(4.dp)) {
                                listOf("prepaid" to "Prepaid", "postpaid" to "Postpaid").forEach { (id, label) ->
                                    val active = meterType == id
                                    Surface(
                                        shape = RoundedCornerShape(12.dp),
                                        color = if (active) ComposeTokens.card(isDark) else Color.Transparent,
                                        shadowElevation = 0.dp,
                                        modifier = Modifier
                                            .weight(1f)
                                            .clip(RoundedCornerShape(12.dp))
                                            .clickable { onAction("meterTypeChanged", mapOf("meterType" to id)) },
                                    ) {
                                        Box(Modifier.padding(vertical = 10.dp), contentAlignment = Alignment.Center) {
                                            Text(
                                                text = label,
                                                color = if (active) accent else ComposeTokens.secondaryText(isDark),
                                                fontWeight = FontWeight.Bold,
                                                fontSize = 14.sp,
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }

                    item {
                        Surface(
                            shape = RoundedCornerShape(20.dp),
                            color = ComposeTokens.card(isDark),
                            shadowElevation = 0.dp,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                Text("METER NUMBER", color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
                                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                    BasicTextField(
                                        value = localMeter,
                                        onValueChange = {
                                            localMeter = it
                                            onAction("meterChanged", mapOf("meterNumber" to it))
                                        },
                                        singleLine = true,
                                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                        textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 19.sp, fontWeight = FontWeight.ExtraBold),
                                        cursorBrush = SolidColor(accent),
                                        decorationBox = { inner ->
                                            if (localMeter.isEmpty()) Text("Enter meter number", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.45f), fontSize = 18.sp)
                                            inner()
                                        },
                                        modifier = Modifier.weight(1f),
                                    )
                                    if (localMeter.filter { it.isDigit() }.length >= 6) {
                                        Surface(
                                            shape = CircleShape,
                                            color = Color(0xFFF59E0B).copy(alpha = 0.14f),
                                            modifier = Modifier
                                                .size(34.dp)
                                                .clip(CircleShape)
                                                .clickable { onAction("saveBeneficiary", emptyMap()) },
                                        ) {
                                            Box(contentAlignment = Alignment.Center) {
                                                Icon(Icons.Rounded.BookmarkAdd, contentDescription = "Save meter", tint = Color(0xFFD97706), modifier = Modifier.size(17.dp))
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    if (beneficiaries.isNotEmpty()) {
                        item {
                            SavedBillBeneficiaryRow(
                                beneficiaries = beneficiaries,
                                currentIdentifier = localMeter,
                                accent = accent,
                                isDark = isDark,
                                onSelect = { ben ->
                                    val idVal = (ben["identifier"] as? String) ?: ""
                                    val prov = (ben["provider"] as? String) ?: ""
                                    localMeter = idVal
                                    onAction("selectBeneficiary", mapOf("identifier" to idVal, "provider" to prov))
                                },
                                onDelete = { bid -> onAction("deleteBeneficiary", mapOf("id" to bid)) },
                            )
                        }
                    }

                    if (errorMessage.isNotEmpty()) {
                        item { Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp, fontWeight = FontWeight.Medium) }
                    }

                    item {
                        PrimaryCapsuleButton(
                            label = if (verifying) "Verifying..." else "Verify Meter",
                            accent = accent,
                            loading = verifying,
                            enabled = localMeter.trim().length >= 8 && !verifying,
                            onClick = { onAction("verifyMeter", emptyMap()) },
                        )
                    }
                }
            }

            else -> {
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 8.dp, bottom = 104.dp),
                    verticalArrangement = Arrangement.spacedBy(14.dp),
                ) {
                    item {
                        Surface(
                            shape = RoundedCornerShape(18.dp),
                            color = ComposeTokens.emerald.copy(alpha = 0.12f),
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                                Icon(Icons.Rounded.Verified, contentDescription = null, tint = ComposeTokens.emerald)
                                Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                                    Text(customerName.ifBlank { "Verified Customer" }, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 15.sp)
                                    if (customerAddress.isNotEmpty()) {
                                        Text(customerAddress, color = ComposeTokens.secondaryText(isDark), fontSize = 12.sp)
                                    }
                                    Text("Meter: $localMeter ($meterType)", color = ComposeTokens.emerald, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
                                }
                            }
                        }
                    }

                    item {
                        Surface(
                            shape = RoundedCornerShape(22.dp),
                            color = ComposeTokens.card(isDark),
                            shadowElevation = 0.dp,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Column(modifier = Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
                                Text("AMOUNT", color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("₦", color = ComposeTokens.primaryText(isDark), fontSize = 30.sp, fontWeight = FontWeight.ExtraBold)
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
                                        textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 32.sp, fontWeight = FontWeight.ExtraBold),
                                        cursorBrush = SolidColor(accent),
                                        modifier = Modifier.fillMaxWidth(),
                                    )
                                }
                                quickAmounts.chunked(3).forEach { row ->
                                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                        row.forEach { amt ->
                                            val active = localAmount == amt
                                            Surface(
                                                shape = CircleShape,
                                                color = if (active) accent else if (isDark) Color.White.copy(alpha = 0.08f) else Color(0xFFF1F5F9),
                                                modifier = Modifier
                                                    .weight(1f)
                                                    .clip(CircleShape)
                                                    .clickable {
                                                        localAmount = amt
                                                        onAction("amountChanged", mapOf("amount" to amt))
                                                    },
                                            ) {
                                                Box(Modifier.padding(vertical = 10.dp), contentAlignment = Alignment.Center) {
                                                    Text("₦$amt", color = if (active) Color.White else ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 13.sp)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    item {
                        Surface(
                            shape = RoundedCornerShape(18.dp),
                            color = ComposeTokens.card(isDark),
                            shadowElevation = 0.dp,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                                Text("SMS PHONE (OPTIONAL)", color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold)
                                BasicTextField(
                                    value = localPhone,
                                    onValueChange = {
                                        localPhone = it
                                        onAction("phoneChanged", mapOf("phone" to it))
                                    },
                                    singleLine = true,
                                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                                    textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 16.sp, fontWeight = FontWeight.SemiBold),
                                    cursorBrush = SolidColor(accent),
                                    decorationBox = { inner ->
                                        if (localPhone.isEmpty()) Text("0803 000 0000", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f))
                                        inner()
                                    },
                                    modifier = Modifier.fillMaxWidth(),
                                )
                            }
                        }
                    }

                    if (errorMessage.isNotEmpty()) {
                        item { Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp) }
                    }
                }

                Surface(
                    color = ComposeTokens.bg(isDark).copy(alpha = 0.96f),
                    modifier = Modifier.fillMaxWidth().navigationBarsPadding(),
                ) {
                    Box(modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp)) {
                        PrimaryCapsuleButton(
                            label = if (submitting) "Processing..." else "Pay Electricity",
                            accent = accent,
                            loading = submitting,
                            enabled = localAmount.isNotBlank() && !submitting,
                            onClick = { onAction("buy", emptyMap()) },
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun ComposeCableScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val context = LocalContext.current
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val walletBalance = (payload["walletBalance"] as? String) ?: "₦0.00"
    val step = (payload["step"] as? Number)?.toInt() ?: 0
    val selectedProviderName = (payload["selectedProviderName"] as? String) ?: ""
    val smartcardNumber = (payload["smartcardNumber"] as? String) ?: ""
    val verifying = payload["verifying"] as? Boolean ?: false
    val customerName = (payload["customerName"] as? String) ?: ""
    val loadingPackages = payload["loadingPackages"] as? Boolean ?: false
    val selectedPackageCode = (payload["selectedPackageCode"] as? String) ?: ""
    val phone = (payload["phone"] as? String) ?: ""
    val submitting = payload["submitting"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    @Suppress("UNCHECKED_CAST")
    val providers = (payload["providers"] as? List<Map<String, Any?>>) ?: emptyList()

    @Suppress("UNCHECKED_CAST")
    val packages = (payload["packages"] as? List<Map<String, Any?>>) ?: emptyList()

    @Suppress("UNCHECKED_CAST")
    val beneficiaries = (payload["beneficiaries"] as? List<Map<String, Any?>>) ?: emptyList()

    var localSmartcard by remember(smartcardNumber) { mutableStateOf(smartcardNumber) }
    var localPhone by remember(phone) { mutableStateOf(phone) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        ComposeSubpageHeader(
            title = if (step == 0) "Cable TV" else selectedProviderName.ifBlank { "Cable TV" },
            subtitle = "Wallet: $walletBalance",
            isDark = isDark,
            onBack = {
                if (step > 0) onAction("stepBack", emptyMap())
                else onAction("back", emptyMap())
            },
            trailing = {
                Surface(
                    shape = CircleShape,
                    color = ComposeTokens.card(isDark),
                    shadowElevation = 0.dp,
                    modifier = Modifier.size(38.dp).clip(CircleShape).clickable { onAction("openHistory", emptyMap()) },
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Icon(Icons.Rounded.History, contentDescription = "History", tint = ComposeTokens.primaryText(isDark), modifier = Modifier.size(19.dp))
                    }
                }
            },
        )

        StepProgressBar(step = step, labels = listOf("1. Provider", "2. Smartcard", "3. Bouquet"), accent = accent, isDark = isDark)

        when (step) {
            0 -> {
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    contentPadding = PaddingValues(16.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    if (beneficiaries.isNotEmpty()) {
                        item {
                            SavedBillBeneficiaryRow(
                                beneficiaries = beneficiaries,
                                currentIdentifier = localSmartcard,
                                accent = accent,
                                isDark = isDark,
                                onSelect = { ben ->
                                    val idVal = (ben["identifier"] as? String) ?: ""
                                    val prov = (ben["provider"] as? String) ?: ""
                                    localSmartcard = idVal
                                    onAction("selectBeneficiary", mapOf("identifier" to idVal, "provider" to prov))
                                },
                                onDelete = { bid -> onAction("deleteBeneficiary", mapOf("id" to bid)) },
                            )
                        }
                    }
                    items(providers.chunked(2)) { pair ->
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                            pair.forEach { prov ->
                                val id = (prov["id"] as? String) ?: ""
                                val name = (prov["name"] as? String) ?: ""
                                val imgPath = (prov["imagePath"] as? String) ?: ""
                                val bmp = remember(imgPath) { ComposeTokens.loadFlutterAsset(context, imgPath) }

                                SpringPressable(
                                    onClick = { onAction("selectProvider", mapOf("id" to id)) },
                                    modifier = Modifier.weight(1f),
                                ) {
                                    Surface(
                                        shape = RoundedCornerShape(22.dp),
                                        color = ComposeTokens.card(isDark),
                                        shadowElevation = 0.dp,
                                        modifier = Modifier.fillMaxWidth(),
                                    ) {
                                        Column(
                                            modifier = Modifier.padding(20.dp),
                                            horizontalAlignment = Alignment.CenterHorizontally,
                                            verticalArrangement = Arrangement.spacedBy(10.dp),
                                        ) {
                                            if (bmp != null) {
                                                Image(bmp, contentDescription = name, contentScale = ContentScale.Crop, modifier = Modifier.size(56.dp).clip(RoundedCornerShape(14.dp)))
                                            } else {
                                                Box(
                                                    modifier = Modifier.size(56.dp).clip(RoundedCornerShape(14.dp)).background(Color(0xFF8B5CF6).copy(alpha = 0.14f)),
                                                    contentAlignment = Alignment.Center,
                                                ) {
                                                    Icon(Icons.Rounded.Tv, contentDescription = null, tint = Color(0xFF8B5CF6), modifier = Modifier.size(28.dp))
                                                }
                                            }
                                            Text(name, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.Bold, fontSize = 15.sp)
                                        }
                                    }
                                }
                            }
                            if (pair.size == 1) Spacer(Modifier.weight(1f))
                        }
                    }
                }
            }

            1 -> {
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    contentPadding = PaddingValues(16.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp),
                ) {
                    item {
                        Surface(
                            shape = RoundedCornerShape(20.dp),
                            color = ComposeTokens.card(isDark),
                            shadowElevation = 0.dp,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                Text("SMARTCARD / IUC NUMBER", color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold)
                                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                    BasicTextField(
                                        value = localSmartcard,
                                        onValueChange = {
                                            localSmartcard = it
                                            onAction("smartcardChanged", mapOf("smartcard" to it))
                                        },
                                        singleLine = true,
                                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                        textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 19.sp, fontWeight = FontWeight.ExtraBold),
                                        cursorBrush = SolidColor(accent),
                                        decorationBox = { inner ->
                                            if (localSmartcard.isEmpty()) Text("Enter smartcard or IUC", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.45f), fontSize = 18.sp)
                                            inner()
                                        },
                                        modifier = Modifier.weight(1f),
                                    )
                                    if (localSmartcard.trim().length >= 6) {
                                        Surface(
                                            shape = CircleShape,
                                            color = Color(0xFFF59E0B).copy(alpha = 0.14f),
                                            modifier = Modifier
                                                .size(34.dp)
                                                .clip(CircleShape)
                                                .clickable { onAction("saveBeneficiary", emptyMap()) },
                                        ) {
                                            Box(contentAlignment = Alignment.Center) {
                                                Icon(Icons.Rounded.BookmarkAdd, contentDescription = "Save smartcard", tint = Color(0xFFD97706), modifier = Modifier.size(17.dp))
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    if (beneficiaries.isNotEmpty()) {
                        item {
                            SavedBillBeneficiaryRow(
                                beneficiaries = beneficiaries,
                                currentIdentifier = localSmartcard,
                                accent = accent,
                                isDark = isDark,
                                onSelect = { ben ->
                                    val idVal = (ben["identifier"] as? String) ?: ""
                                    val prov = (ben["provider"] as? String) ?: ""
                                    localSmartcard = idVal
                                    onAction("selectBeneficiary", mapOf("identifier" to idVal, "provider" to prov))
                                },
                                onDelete = { bid -> onAction("deleteBeneficiary", mapOf("id" to bid)) },
                            )
                        }
                    }

                    if (errorMessage.isNotEmpty()) {
                        item { Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp) }
                    }

                    item {
                        PrimaryCapsuleButton(
                            label = if (verifying) "Verifying..." else "Verify & Continue",
                            accent = accent,
                            loading = verifying,
                            enabled = localSmartcard.trim().length >= 6 && !verifying,
                            onClick = { onAction("verifySmartcard", emptyMap()) },
                        )
                    }
                }
            }

            else -> {
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    contentPadding = PaddingValues(16.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    if (customerName.isNotEmpty()) {
                        item {
                            Surface(shape = RoundedCornerShape(16.dp), color = ComposeTokens.emerald.copy(alpha = 0.12f), modifier = Modifier.fillMaxWidth()) {
                                Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                    Icon(Icons.Rounded.Verified, contentDescription = null, tint = ComposeTokens.emerald, modifier = Modifier.size(18.dp))
                                    Text(customerName, color = ComposeTokens.emerald, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                                }
                            }
                        }
                    }

                    item {
                        Surface(
                            shape = RoundedCornerShape(18.dp),
                            color = ComposeTokens.card(isDark),
                            shadowElevation = 0.dp,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                Text("PHONE NUMBER", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                                BasicTextField(
                                    value = localPhone,
                                    onValueChange = {
                                        localPhone = it
                                        onAction("phoneChanged", mapOf("phone" to it))
                                    },
                                    singleLine = true,
                                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                                    textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 16.sp, fontWeight = FontWeight.SemiBold),
                                    cursorBrush = SolidColor(accent),
                                    modifier = Modifier.fillMaxWidth(),
                                )
                            }
                        }
                    }

                    if (loadingPackages && packages.isEmpty()) {
                        item {
                            Box(Modifier.fillMaxWidth().padding(36.dp), contentAlignment = Alignment.Center) {
                                CircularProgressIndicator(color = accent)
                            }
                        }
                    } else {
                        items(packages) { pkg ->
                            val code = (pkg["code"] as? String) ?: ""
                            val name = (pkg["name"] as? String) ?: ""
                            val price = (pkg["price"] as? String) ?: ""
                            val active = code == selectedPackageCode && code.isNotEmpty()

                            SpringPressable(
                                onClick = { onAction("selectPackage", mapOf("code" to code)) },
                                modifier = Modifier.fillMaxWidth(),
                            ) {
                                Surface(
                                    shape = RoundedCornerShape(18.dp),
                                    color = if (active && !isDark) Color(0xFFF3F7FF) else ComposeTokens.card(isDark),
                                    border = if (active) BorderStroke(1.5.dp, accent) else null,
                                    shadowElevation = 0.dp,
                                    modifier = Modifier.fillMaxWidth(),
                                ) {
                                    Row(modifier = Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                                        Text(name, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 14.5.sp, modifier = Modifier.weight(1f), maxLines = 2, overflow = TextOverflow.Ellipsis)
                                        Spacer(Modifier.width(10.dp))
                                        Text(price, color = accent, fontWeight = FontWeight.ExtraBold, fontSize = 15.sp)
                                        if (active) {
                                            Spacer(Modifier.width(8.dp))
                                            Icon(Icons.Rounded.CheckCircle, contentDescription = null, tint = accent, modifier = Modifier.size(18.dp))
                                        }
                                    }
                                }
                            }
                        }
                    }

                    if (errorMessage.isNotEmpty()) {
                        item { Text(errorMessage, color = ComposeTokens.danger, fontSize = 13.sp) }
                    }
                }

                Surface(
                    color = ComposeTokens.bg(isDark).copy(alpha = 0.96f),
                    modifier = Modifier.fillMaxWidth().navigationBarsPadding(),
                ) {
                    Box(modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp)) {
                        PrimaryCapsuleButton(
                            label = if (submitting) "Processing..." else "Pay Cable TV",
                            accent = accent,
                            loading = submitting,
                            enabled = selectedPackageCode.isNotEmpty() && !submitting,
                            onClick = { onAction("buy", emptyMap()) },
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun SavedBillBeneficiaryRow(
    beneficiaries: List<Map<String, Any?>>,
    currentIdentifier: String,
    accent: Color,
    isDark: Boolean,
    onSelect: (Map<String, Any?>) -> Unit,
    onDelete: (String) -> Unit,
) {
    LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        items(beneficiaries) { ben ->
            val bid = (ben["id"] as? String) ?: ""
            val label = (ben["label"] as? String) ?: ""
            val identifier = (ben["identifier"] as? String) ?: ""
            val isMatch = currentIdentifier.trim() == identifier.trim() && identifier.isNotEmpty()
            Surface(
                shape = CircleShape,
                color = if (isMatch) accent.copy(alpha = 0.12f) else ComposeTokens.card(isDark),
                border = BorderStroke(1.dp, if (isMatch) accent else ComposeTokens.stroke(isDark)),
                shadowElevation = 0.dp,
                modifier = Modifier
                    .clip(CircleShape)
                    .clickable { onSelect(ben) },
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
                    if (bid.isNotEmpty()) {
                        Icon(
                            imageVector = Icons.Rounded.Close,
                            contentDescription = "Remove",
                            tint = ComposeTokens.secondaryText(isDark),
                            modifier = Modifier
                                .size(14.dp)
                                .clickable { onDelete(bid) },
                        )
                    }
                }
            }
        }
    }
}
