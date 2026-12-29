package com.klarna.mobile.sdk.klarna_network_messaging

import android.view.View
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class KlarnaMessagingParsingTest {
    @Test
    fun parseAmountReturnsNullForEmptyOrInvalid() {
        assertNull(KlarnaMessagingParsing.parseAmount(null))
        assertNull(KlarnaMessagingParsing.parseAmount(""))
        assertNull(KlarnaMessagingParsing.parseAmount("abc"))
        assertNull(KlarnaMessagingParsing.parseAmount("12.5"))
    }

    @Test
    fun parseAmountParsesIntegers() {
        assertEquals(0L, KlarnaMessagingParsing.parseAmount("0"))
        assertEquals(19900L, KlarnaMessagingParsing.parseAmount("19900"))
    }

    @Test
    fun resolvePlacementKindDefaultsToAutoSize() {
        assertEquals(MessagingPlacementKind.AUTO_SIZE, KlarnaMessagingParsing.resolvePlacementKind(null))
        assertEquals(MessagingPlacementKind.AUTO_SIZE, KlarnaMessagingParsing.resolvePlacementKind("unknown"))
        assertEquals(
            MessagingPlacementKind.AUTO_SIZE,
            KlarnaMessagingParsing.resolvePlacementKind("CreditPromotionAutoSize"),
        )
    }

    @Test
    fun resolvePlacementKindResolvesBadge() {
        assertEquals(
            MessagingPlacementKind.BADGE,
            KlarnaMessagingParsing.resolvePlacementKind("CreditPromotionBadge"),
        )
    }

    @Test
    fun resolveThemeKindMapsKnownValues() {
        assertEquals(MessagingThemeKind.LIGHT, KlarnaMessagingParsing.resolveThemeKind("light"))
        assertEquals(MessagingThemeKind.DARK, KlarnaMessagingParsing.resolveThemeKind("dark"))
        assertEquals(MessagingThemeKind.AUTOMATIC, KlarnaMessagingParsing.resolveThemeKind("automatic"))
    }

    @Test
    fun resolveThemeKindReturnsNullForUnknownOrEmpty() {
        assertNull(KlarnaMessagingParsing.resolveThemeKind(null))
        assertNull(KlarnaMessagingParsing.resolveThemeKind(""))
        assertNull(KlarnaMessagingParsing.resolveThemeKind("teal"))
    }

    @Test
    fun resolveTextAlignmentKindMapsKnownValues() {
        assertEquals(MessagingTextAlignmentKind.START, KlarnaMessagingParsing.resolveTextAlignmentKind("start"))
        assertEquals(MessagingTextAlignmentKind.CENTER, KlarnaMessagingParsing.resolveTextAlignmentKind("center"))
        assertEquals(MessagingTextAlignmentKind.END, KlarnaMessagingParsing.resolveTextAlignmentKind("end"))
    }

    @Test
    fun resolveTextAlignmentKindReturnsNullForUnknown() {
        assertNull(KlarnaMessagingParsing.resolveTextAlignmentKind(null))
        assertNull(KlarnaMessagingParsing.resolveTextAlignmentKind(""))
        assertNull(KlarnaMessagingParsing.resolveTextAlignmentKind("left"))
        assertNull(KlarnaMessagingParsing.resolveTextAlignmentKind(1))
    }

    @Test
    fun resolveBadgeAlignmentKindMapsKnownValues() {
        assertEquals(MessagingBadgeAlignmentKind.START, KlarnaMessagingParsing.resolveBadgeAlignmentKind("start"))
        assertEquals(MessagingBadgeAlignmentKind.END, KlarnaMessagingParsing.resolveBadgeAlignmentKind("end"))
        assertEquals(
            MessagingBadgeAlignmentKind.START_OF_TEXT,
            KlarnaMessagingParsing.resolveBadgeAlignmentKind("startOfText"),
        )
    }

    @Test
    fun resolveBadgeAlignmentKindReturnsNullForUnknown() {
        assertNull(KlarnaMessagingParsing.resolveBadgeAlignmentKind(null))
        assertNull(KlarnaMessagingParsing.resolveBadgeAlignmentKind("center"))
        assertNull(KlarnaMessagingParsing.resolveBadgeAlignmentKind("endOfText"))
    }

    @Test
    fun parseFontSizeReadsAnyNumber() {
        assertEquals(12.5f, KlarnaMessagingParsing.parseFontSize(12.5))
        assertEquals(14f, KlarnaMessagingParsing.parseFontSize(14))
        assertEquals(18f, KlarnaMessagingParsing.parseFontSize(18L))
        assertNull(KlarnaMessagingParsing.parseFontSize(null))
        assertNull(KlarnaMessagingParsing.parseFontSize("14"))
    }

    @Test
    fun parseColorReadsIntAndLong() {
        assertEquals(0x00FF0000, KlarnaMessagingParsing.parseColor(0x00FF0000))
        assertEquals(0x7F1A1A1A, KlarnaMessagingParsing.parseColor(0x7F1A1A1AL))
        assertNull(KlarnaMessagingParsing.parseColor(null))
        assertNull(KlarnaMessagingParsing.parseColor("#FF0000"))
        assertNull(KlarnaMessagingParsing.parseColor(1.0))
    }

    @Test
    fun parseColorReadsHighAlphaColorsSentAsLong() {
        assertEquals(0xFFFFFFFF.toInt(), KlarnaMessagingParsing.parseColor(0xFFFFFFFFL))
        assertEquals(-1, KlarnaMessagingParsing.parseColor(0xFFFFFFFFL))
        assertEquals(0x80FF0000.toInt(), KlarnaMessagingParsing.parseColor(0x80FF0000L))
    }

    @Test
    fun isStyleSetIsFalseWhenEveryStyleKeyIsNull() {
        assertFalse(KlarnaMessagingParsing.isStyleSet(emptyMap()))
        assertFalse(
            KlarnaMessagingParsing.isStyleSet(
                KlarnaMessagingParsing.STYLE_KEYS.associateWith { null } + ("theme" to "dark"),
            ),
        )
    }

    @Test
    fun isStyleSetIsTrueWhenAnyStyleKeyIsSet() {
        for (key in KlarnaMessagingParsing.STYLE_KEYS) {
            assertTrue(KlarnaMessagingParsing.isStyleSet(mapOf(key to "x")), key)
        }
    }

    @Test
    fun parseLayoutDirectionMapsFlutterDirections() {
        assertEquals(View.LAYOUT_DIRECTION_RTL, KlarnaMessagingParsing.parseLayoutDirection("rtl"))
        assertEquals(View.LAYOUT_DIRECTION_LTR, KlarnaMessagingParsing.parseLayoutDirection("ltr"))
    }

    @Test
    fun parseLayoutDirectionReturnsNullForUnknownValues() {
        for (value in listOf(null, "", "auto", 1)) {
            assertNull(KlarnaMessagingParsing.parseLayoutDirection(value), "$value")
        }
    }

    private val baseProps =
        mapOf<String, Any?>(
            "instanceId" to "instance-1",
            "placementType" to "CreditPromotionAutoSize",
            "theme" to "",
            "amount" to "1000",
            "currency" to "EUR",
            "textAlignment" to "center",
            "badgeAlignment" to null,
            "fontAsset" to null,
            "fontSize" to 18.0,
            "textColor" to null,
            "layoutDirection" to "ltr",
        )

    @Test
    fun needsRebuildIsFalseWhenNothingChanged() {
        assertFalse(KlarnaMessagingParsing.needsRebuild(baseProps, baseProps))
        assertFalse(KlarnaMessagingParsing.needsRebuild(baseProps, emptyMap()))
    }

    @Test
    fun needsRebuildIsTrueWhenAnyPlacementKeyChanges() {
        val changes =
            mapOf(
                "instanceId" to "instance-2",
                "placementType" to "CreditPromotionBadge",
                "theme" to "dark",
                "amount" to "2000",
                "currency" to "USD",
                "textAlignment" to "end",
                "badgeAlignment" to "start",
                "fontAsset" to "assets/fonts/Brand.ttf",
                "fontSize" to 12.0,
                "textColor" to 0xFF000000L,
                "layoutDirection" to "rtl",
            )
        for ((key, value) in changes) {
            assertTrue(KlarnaMessagingParsing.needsRebuild(baseProps, mapOf(key to value)), key)
        }
    }

    @Test
    fun needsRebuildIsTrueWhenAStyleFieldIsCleared() {
        assertTrue(KlarnaMessagingParsing.needsRebuild(baseProps, mapOf("textAlignment" to null)))
        assertTrue(KlarnaMessagingParsing.needsRebuild(baseProps, mapOf("fontSize" to null)))
    }

    @Test
    fun needsRebuildIgnoresAMissingKeyAndAnUnchangedNull() {
        assertFalse(KlarnaMessagingParsing.needsRebuild(baseProps, mapOf("textColor" to null)))
        assertFalse(KlarnaMessagingParsing.needsRebuild(baseProps, mapOf("amount" to "1000")))
    }

    @Test
    fun configurationChangeRebuildsForANewFontScaleWhateverTheTheme() {
        for (theme in MessagingThemeKind.entries + null) {
            assertTrue(
                KlarnaMessagingParsing.needsRebuildOnConfigurationChange(
                    themeKind = theme,
                    nightModeChanged = false,
                    fontScaleChanged = true,
                ),
                "$theme",
            )
        }
    }

    @Test
    fun configurationChangeRebuildsForANewNightModeOnlyWithTheAutomaticTheme() {
        for (theme in MessagingThemeKind.entries + null) {
            assertEquals(
                theme == MessagingThemeKind.AUTOMATIC,
                KlarnaMessagingParsing.needsRebuildOnConfigurationChange(
                    themeKind = theme,
                    nightModeChanged = true,
                    fontScaleChanged = false,
                ),
                "$theme",
            )
        }
    }

    @Test
    fun configurationChangeDoesNotRebuildWhenNothingRelevantChanged() {
        assertFalse(
            KlarnaMessagingParsing.needsRebuildOnConfigurationChange(
                themeKind = MessagingThemeKind.AUTOMATIC,
                nightModeChanged = false,
                fontScaleChanged = false,
            ),
        )
    }
}
