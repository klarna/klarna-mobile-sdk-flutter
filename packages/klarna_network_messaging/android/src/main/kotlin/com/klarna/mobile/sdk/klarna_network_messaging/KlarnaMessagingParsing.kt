package com.klarna.mobile.sdk.klarna_network_messaging

import android.view.View

internal enum class MessagingPlacementKind(
    val wireValue: String,
) {
    AUTO_SIZE("CreditPromotionAutoSize"),
    BADGE("CreditPromotionBadge"),
    ;

    companion object {
        fun fromWire(value: String?): MessagingPlacementKind = entries.find { it.wireValue == value } ?: AUTO_SIZE
    }
}

internal enum class MessagingThemeKind(
    val wireValue: String,
) {
    LIGHT("light"),
    DARK("dark"),
    AUTOMATIC("automatic"),
    ;

    companion object {
        fun fromWire(value: String?): MessagingThemeKind? = entries.find { it.wireValue == value }
    }
}

internal enum class MessagingTextAlignmentKind(
    val wireValue: String,
) {
    START("start"),
    CENTER("center"),
    END("end"),
    ;

    companion object {
        fun fromWire(value: Any?): MessagingTextAlignmentKind? = entries.find { it.wireValue == value }
    }
}

internal enum class MessagingBadgeAlignmentKind(
    val wireValue: String,
) {
    START("start"),
    END("end"),
    START_OF_TEXT("startOfText"),
    ;

    companion object {
        fun fromWire(value: Any?): MessagingBadgeAlignmentKind? = entries.find { it.wireValue == value }
    }
}

internal object KlarnaMessagingParsing {
    val STYLE_KEYS = listOf("textAlignment", "badgeAlignment", "fontAsset", "fontSize", "textColor")

    fun parseAmount(value: String?): Long? = if (value.isNullOrEmpty()) null else value.toLongOrNull()

    fun resolvePlacementKind(value: String?): MessagingPlacementKind = MessagingPlacementKind.fromWire(value)

    fun resolveThemeKind(value: String?): MessagingThemeKind? = MessagingThemeKind.fromWire(value)

    fun resolveTextAlignmentKind(value: Any?): MessagingTextAlignmentKind? = MessagingTextAlignmentKind.fromWire(value)

    fun resolveBadgeAlignmentKind(value: Any?): MessagingBadgeAlignmentKind? = MessagingBadgeAlignmentKind.fromWire(value)

    fun parseLayoutDirection(value: Any?): Int? =
        when (value) {
            "rtl" -> View.LAYOUT_DIRECTION_RTL
            "ltr" -> View.LAYOUT_DIRECTION_LTR
            else -> null
        }

    fun parseFontSize(value: Any?): Float? = (value as? Number)?.toFloat()

    /** The codec sends ARGB values above 0x7FFFFFFF as a Long; its low 32 bits are the color. */
    fun parseColor(value: Any?): Int? =
        when (value) {
            is Long -> value.toInt()
            is Int -> value
            else -> null
        }

    fun isStyleSet(params: Map<String, Any?>): Boolean = STYLE_KEYS.any { params[it] != null }

    fun needsRebuildOnConfigurationChange(
        themeKind: MessagingThemeKind?,
        nightModeChanged: Boolean,
        fontScaleChanged: Boolean,
    ): Boolean = fontScaleChanged || (nightModeChanged && themeKind == MessagingThemeKind.AUTOMATIC)

    fun needsRebuild(
        previous: Map<String, Any?>,
        update: Map<String, Any?>,
    ): Boolean = update.any { (key, value) -> previous[key] != value }
}
