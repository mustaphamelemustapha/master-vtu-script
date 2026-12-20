package com.mmtech.kullomadata.compose

import androidx.compose.foundation.BorderStroke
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
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun ComposeTransferScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val walletBalance = (payload["walletBalance"] as? String) ?: "₦0.00"
    val identifier = (payload["identifier"] as? String) ?: ""
    val amount = (payload["amount"] as? String) ?: ""
    val verifying = payload["verifying"] as? Boolean ?: false
    val verifiedName = (payload["verifiedName"] as? String) ?: ""
    val verifyError = (payload["verifyError"] as? String) ?: ""
    val submitting = payload["submitting"] as? Boolean ?: false

    var localId by remember(identifier) { mutableStateOf(identifier) }
    var localAmt by remember(amount) { mutableStateOf(amount) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        ComposeSubpageHeader(
            title = "Transfer Funds",
            subtitle = "Balance: $walletBalance",
            isDark = isDark,
            onBack = { onAction("back", emptyMap()) },
        )

        LazyColumn(
            modifier = Modifier.weight(1f),
            contentPadding = PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            item {
                Surface(
                    shape = RoundedCornerShape(18.dp),
                    color = ComposeTokens.card(isDark),
                    shadowElevation = if (isDark) 0.dp else 2.dp,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("RECIPIENT PHONE OR EMAIL", color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            BasicTextField(
                                value = localId,
                                onValueChange = {
                                    localId = it
                                    onAction("identifierChanged", mapOf("identifier" to it))
                                },
                                singleLine = true,
                                textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 16.sp, fontWeight = FontWeight.SemiBold),
                                cursorBrush = SolidColor(accent),
                                decorationBox = { inner ->
                                    if (localId.isEmpty()) Text("0803 000 0000 or email", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f), fontSize = 15.5.sp)
                                    inner()
                                },
                                modifier = Modifier.weight(1f),
                            )
                            if (verifying) {
                                CircularProgressIndicator(modifier = Modifier.size(18.dp), strokeWidth = 2.dp, color = accent)
                            }
                        }
                    }
                }
            }

            if (verifiedName.isNotEmpty()) {
                item {
                    Surface(shape = RoundedCornerShape(14.dp), color = ComposeTokens.emerald.copy(alpha = 0.12f), modifier = Modifier.fillMaxWidth()) {
                        Row(modifier = Modifier.padding(12.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Icon(Icons.Rounded.Verified, contentDescription = null, tint = ComposeTokens.emerald, modifier = Modifier.size(18.dp))
                            Text(verifiedName, color = ComposeTokens.emerald, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                        }
                    }
                }
            } else if (verifyError.isNotEmpty()) {
                item {
                    Text(verifyError, color = ComposeTokens.danger, fontSize = 13.sp, modifier = Modifier.padding(horizontal = 4.dp))
                }
            }

            item {
                Surface(
                    shape = RoundedCornerShape(20.dp),
                    color = ComposeTokens.card(isDark),
                    shadowElevation = if (isDark) 0.dp else 2.dp,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text("AMOUNT", color = ComposeTokens.secondaryText(isDark), fontSize = 10.5.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.8.sp)
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text("₦", color = ComposeTokens.primaryText(isDark), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold)
                            Spacer(Modifier.width(6.dp))
                            BasicTextField(
                                value = localAmt,
                                onValueChange = { next ->
                                    val digits = next.filter { it.isDigit() }
                                    localAmt = digits
                                    onAction("amountChanged", mapOf("amount" to digits))
                                },
                                singleLine = true,
                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 30.sp, fontWeight = FontWeight.ExtraBold),
                                cursorBrush = SolidColor(accent),
                                decorationBox = { inner ->
                                    if (localAmt.isEmpty()) Text("0", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.4f), fontSize = 30.sp, fontWeight = FontWeight.ExtraBold)
                                    inner()
                                },
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                    }
                }
            }
        }

        Surface(
            color = ComposeTokens.bg(isDark).copy(alpha = 0.96f),
            modifier = Modifier.fillMaxWidth().navigationBarsPadding(),
        ) {
            Box(modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp)) {
                PrimaryCapsuleButton(
                    label = if (submitting) "Sending..." else "Send Funds",
                    accent = accent,
                    loading = submitting,
                    enabled = verifiedName.isNotEmpty() && localAmt.isNotBlank() && !submitting,
                    onClick = { onAction("send", emptyMap()) },
                )
            }
        }
    }
}

@Composable
fun ComposeExamScreen(
    payload: Map<String, Any?>,
    onAction: (String, Map<String, Any?>) -> Unit,
) {
    val isDark = payload["isDark"] as? Boolean ?: false
    val accent = ComposeTokens.parseHex(payload["primaryHex"] as? String)
    val walletBalance = (payload["walletBalance"] as? String) ?: "₦0.00"
    val selectedExam = (payload["selectedExam"] as? String) ?: "waec"
    val loadingPackages = payload["loadingPackages"] as? Boolean ?: false
    val selectedPackageCode = (payload["selectedPackageCode"] as? String) ?: ""
    val quantity = (payload["quantity"] as? Number)?.toInt() ?: 1
    val phone = (payload["phone"] as? String) ?: ""
    val totalFormatted = (payload["totalFormatted"] as? String) ?: "₦0.00"
    val submitting = payload["submitting"] as? Boolean ?: false
    val errorMessage = (payload["errorMessage"] as? String) ?: ""

    @Suppress("UNCHECKED_CAST")
    val examTypes = (payload["examTypes"] as? List<String>) ?: listOf("waec", "neco", "nabteb")

    @Suppress("UNCHECKED_CAST")
    val packages = (payload["packages"] as? List<Map<String, Any?>>) ?: emptyList()

    var localPhone by remember(phone) { mutableStateOf(phone) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(ComposeTokens.bg(isDark)),
    ) {
        ComposeSubpageHeader(
            title = "Exam PINs",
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
            contentPadding = PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp),
        ) {
            item {
                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    items(examTypes) { exam ->
                        val active = exam.equals(selectedExam, ignoreCase = true)
                        Surface(
                            shape = CircleShape,
                            color = if (active) accent else ComposeTokens.card(isDark),
                            border = if (active) null else BorderStroke(1.dp, ComposeTokens.stroke(isDark)),
                            modifier = Modifier
                                .clip(CircleShape)
                                .clickable { onAction("selectExam", mapOf("exam" to exam)) },
                        ) {
                            Text(
                                text = exam.uppercase(),
                                color = if (active) Color.White else ComposeTokens.primaryText(isDark),
                                fontSize = 13.sp,
                                fontWeight = FontWeight.Bold,
                                modifier = Modifier.padding(horizontal = 16.dp, vertical = 9.dp),
                            )
                        }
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

                    Surface(
                        shape = RoundedCornerShape(16.dp),
                        color = if (active) accent.copy(alpha = if (isDark) 0.22f else 0.08f) else ComposeTokens.card(isDark),
                        border = BorderStroke(if (active) 1.5.dp else 0.dp, if (active) accent else Color.Transparent),
                        shadowElevation = if (isDark) 0.dp else 1.5.dp,
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(16.dp))
                            .clickable { onAction("selectPackage", mapOf("code" to code)) },
                    ) {
                        Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text(name, color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 14.5.sp, modifier = Modifier.weight(1f))
                            Text(price, color = accent, fontWeight = FontWeight.Bold, fontSize = 14.5.sp)
                        }
                    }
                }
            }

            item {
                Surface(
                    shape = RoundedCornerShape(18.dp),
                    color = ComposeTokens.card(isDark),
                    shadowElevation = if (isDark) 0.dp else 1.5.dp,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                        Text("Quantity", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.SemiBold, fontSize = 15.sp, modifier = Modifier.weight(1f))
                        IconButton(onClick = { if (quantity > 1) onAction("quantityChanged", mapOf("quantity" to quantity - 1)) }) {
                            Icon(Icons.Rounded.RemoveCircleOutline, contentDescription = "Decrease", tint = accent)
                        }
                        Text("$quantity", color = ComposeTokens.primaryText(isDark), fontWeight = FontWeight.ExtraBold, fontSize = 17.sp)
                        IconButton(onClick = { if (quantity < 10) onAction("quantityChanged", mapOf("quantity" to quantity + 1)) }) {
                            Icon(Icons.Rounded.AddCircleOutline, contentDescription = "Increase", tint = accent)
                        }
                    }
                }
            }

            item {
                Surface(
                    shape = RoundedCornerShape(18.dp),
                    color = ComposeTokens.card(isDark),
                    shadowElevation = if (isDark) 0.dp else 1.5.dp,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Row(modifier = Modifier.padding(horizontal = 14.dp, vertical = 12.dp), verticalAlignment = Alignment.CenterVertically) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text("PHONE NUMBER", color = ComposeTokens.secondaryText(isDark), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                            BasicTextField(
                                value = localPhone,
                                onValueChange = {
                                    localPhone = it
                                    onAction("phoneChanged", mapOf("phone" to it))
                                },
                                singleLine = true,
                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                                textStyle = TextStyle(color = ComposeTokens.primaryText(isDark), fontSize = 15.5.sp, fontWeight = FontWeight.SemiBold),
                                cursorBrush = SolidColor(accent),
                                decorationBox = { inner ->
                                    if (localPhone.isEmpty()) Text("0803 000 0000", color = ComposeTokens.secondaryText(isDark).copy(alpha = 0.5f))
                                    inner()
                                },
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                        IconButton(onClick = { onAction("pickContact", emptyMap()) }) {
                            Icon(Icons.Rounded.Contacts, contentDescription = "Pick contact", tint = accent)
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
                    label = if (submitting) "Processing..." else "Buy PIN ($totalFormatted)",
                    accent = accent,
                    loading = submitting,
                    enabled = selectedPackageCode.isNotEmpty() && !submitting,
                    onClick = { onAction("buy", emptyMap()) },
                )
            }
        }
    }
}
