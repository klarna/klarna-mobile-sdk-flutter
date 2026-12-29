package com.klarna.mobile.sdk.klarna_network_messaging

import android.graphics.Typeface
import com.klarna.mobile.sdk.api.KlarnaTheme
import com.klarna.mobile.sdk.klarna.network.messaging.api.KlarnaMessagingBadgeAlignment
import com.klarna.mobile.sdk.klarna.network.messaging.api.KlarnaMessagingPlacementConfiguration
import com.klarna.mobile.sdk.klarna.network.messaging.api.KlarnaMessagingPlacementStyle
import com.klarna.mobile.sdk.klarna.network.messaging.api.KlarnaMessagingTextAlignment

internal object KlarnaMessagingNativeMapping {
    fun toTheme(value: String?): KlarnaTheme? =
        when (KlarnaMessagingParsing.resolveThemeKind(value)) {
            MessagingThemeKind.LIGHT -> KlarnaTheme.LIGHT
            MessagingThemeKind.DARK -> KlarnaTheme.DARK
            MessagingThemeKind.AUTOMATIC -> KlarnaTheme.AUTOMATIC
            null -> null
        }

    fun toTextAlignment(value: Any?): KlarnaMessagingTextAlignment? =
        when (KlarnaMessagingParsing.resolveTextAlignmentKind(value)) {
            MessagingTextAlignmentKind.START -> KlarnaMessagingTextAlignment.START
            MessagingTextAlignmentKind.CENTER -> KlarnaMessagingTextAlignment.CENTER
            MessagingTextAlignmentKind.END -> KlarnaMessagingTextAlignment.END
            null -> null
        }

    fun toBadgeAlignment(value: Any?): KlarnaMessagingBadgeAlignment? =
        when (KlarnaMessagingParsing.resolveBadgeAlignmentKind(value)) {
            MessagingBadgeAlignmentKind.START -> KlarnaMessagingBadgeAlignment.START
            MessagingBadgeAlignmentKind.END -> KlarnaMessagingBadgeAlignment.END
            MessagingBadgeAlignmentKind.START_OF_TEXT -> KlarnaMessagingBadgeAlignment.START_OF_TEXT
            null -> null
        }

    fun buildConfiguration(
        placementType: String?,
        theme: KlarnaTheme?,
        amount: Long,
        currency: String,
        style: KlarnaMessagingPlacementStyle?,
    ): KlarnaMessagingPlacementConfiguration =
        when (KlarnaMessagingParsing.resolvePlacementKind(placementType)) {
            MessagingPlacementKind.BADGE -> {
                KlarnaMessagingPlacementConfiguration.CreditPromotionBadge(theme, amount, currency, style)
            }

            MessagingPlacementKind.AUTO_SIZE -> {
                KlarnaMessagingPlacementConfiguration.CreditPromotionAutoSize(theme, amount, currency, style)
            }
        }

    fun buildStyle(
        params: Map<String, Any?>,
        loadFont: (String) -> Typeface?,
    ): KlarnaMessagingPlacementStyle? {
        if (!KlarnaMessagingParsing.isStyleSet(params)) return null
        val fontAsset = (params["fontAsset"] as? String)?.takeIf { it.isNotEmpty() }
        return KlarnaMessagingPlacementStyle(
            textAlignment = toTextAlignment(params["textAlignment"]),
            badgeAlignment = toBadgeAlignment(params["badgeAlignment"]),
            font = fontAsset?.let(loadFont),
            fontSize = KlarnaMessagingParsing.parseFontSize(params["fontSize"]),
            textColor = KlarnaMessagingParsing.parseColor(params["textColor"]),
        )
    }
}
