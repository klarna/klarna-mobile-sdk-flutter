package com.klarna.mobile.sdk.klarna_network_messaging

import android.graphics.Typeface
import com.klarna.mobile.sdk.api.KlarnaTheme
import com.klarna.mobile.sdk.klarna.network.messaging.api.KlarnaMessagingBadgeAlignment
import com.klarna.mobile.sdk.klarna.network.messaging.api.KlarnaMessagingPlacementConfiguration
import com.klarna.mobile.sdk.klarna.network.messaging.api.KlarnaMessagingTextAlignment
import org.mockito.Mockito.mock
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertSame

class KlarnaMessagingNativeMappingTest {
    private val unsetStyle =
        mapOf<String, Any?>(
            "textAlignment" to null,
            "badgeAlignment" to null,
            "fontAsset" to null,
            "fontSize" to null,
            "textColor" to null,
        )

    @Test
    fun toThemeMapsKnownValues() {
        assertEquals(KlarnaTheme.LIGHT, KlarnaMessagingNativeMapping.toTheme("light"))
        assertEquals(KlarnaTheme.DARK, KlarnaMessagingNativeMapping.toTheme("dark"))
        assertEquals(KlarnaTheme.AUTOMATIC, KlarnaMessagingNativeMapping.toTheme("automatic"))
    }

    @Test
    fun toThemeReturnsNullForUnknownOrEmpty() {
        assertNull(KlarnaMessagingNativeMapping.toTheme(null))
        assertNull(KlarnaMessagingNativeMapping.toTheme(""))
        assertNull(KlarnaMessagingNativeMapping.toTheme("sepia"))
    }

    @Test
    fun toTextAlignmentMapsToNativeValues() {
        assertEquals(KlarnaMessagingTextAlignment.START, KlarnaMessagingNativeMapping.toTextAlignment("start"))
        assertEquals(KlarnaMessagingTextAlignment.CENTER, KlarnaMessagingNativeMapping.toTextAlignment("center"))
        assertEquals(KlarnaMessagingTextAlignment.END, KlarnaMessagingNativeMapping.toTextAlignment("end"))
    }

    @Test
    fun toTextAlignmentReturnsNullForUnknown() {
        assertNull(KlarnaMessagingNativeMapping.toTextAlignment(null))
        assertNull(KlarnaMessagingNativeMapping.toTextAlignment("left"))
        assertNull(KlarnaMessagingNativeMapping.toTextAlignment(1))
    }

    @Test
    fun toBadgeAlignmentMapsToNativeValues() {
        assertEquals(KlarnaMessagingBadgeAlignment.START, KlarnaMessagingNativeMapping.toBadgeAlignment("start"))
        assertEquals(KlarnaMessagingBadgeAlignment.END, KlarnaMessagingNativeMapping.toBadgeAlignment("end"))
        assertEquals(
            KlarnaMessagingBadgeAlignment.START_OF_TEXT,
            KlarnaMessagingNativeMapping.toBadgeAlignment("startOfText"),
        )
    }

    @Test
    fun toBadgeAlignmentReturnsNullForUnknown() {
        assertNull(KlarnaMessagingNativeMapping.toBadgeAlignment(null))
        assertNull(KlarnaMessagingNativeMapping.toBadgeAlignment("endOfText"))
        assertNull(KlarnaMessagingNativeMapping.toBadgeAlignment(2))
    }

    @Test
    fun buildConfigurationBuildsABadgeWithEveryField() {
        val style = KlarnaMessagingNativeMapping.buildStyle(mapOf("textAlignment" to "end")) { null }

        val configuration =
            KlarnaMessagingNativeMapping.buildConfiguration("CreditPromotionBadge", KlarnaTheme.DARK, 4999L, "USD", style)

        val badge = assertIs<KlarnaMessagingPlacementConfiguration.CreditPromotionBadge>(configuration)
        assertEquals(4999L, badge.amount)
        assertEquals("USD", badge.currency)
        assertEquals(KlarnaTheme.DARK, badge.theme)
        assertSame(style, badge.style)
    }

    @Test
    fun buildConfigurationDefaultsToAutoSize() {
        for (placementType in listOf("CreditPromotionAutoSize", null, "unknown")) {
            val configuration =
                KlarnaMessagingNativeMapping.buildConfiguration(placementType, null, 1000L, "EUR", null)

            val autoSize = assertIs<KlarnaMessagingPlacementConfiguration.CreditPromotionAutoSize>(configuration)
            assertEquals(1000L, autoSize.amount)
            assertEquals("EUR", autoSize.currency)
            assertNull(autoSize.theme)
            assertNull(autoSize.style)
        }
    }

    @Test
    fun buildStyleIsNullWhenNoStyleFieldIsSet() {
        var fontRequested = false

        assertNull(KlarnaMessagingNativeMapping.buildStyle(unsetStyle) { fontRequested = true; null })
        assertNull(KlarnaMessagingNativeMapping.buildStyle(emptyMap()) { fontRequested = true; null })
        assertFalse(fontRequested)
    }

    @Test
    fun buildStyleMapsEveryField() {
        val typeface = mock(Typeface::class.java)
        val requested = mutableListOf<String>()

        val style =
            KlarnaMessagingNativeMapping.buildStyle(
                mapOf(
                    "textAlignment" to "center",
                    "badgeAlignment" to "startOfText",
                    "fontAsset" to "assets/fonts/Brand.ttf",
                    "fontSize" to 18.0,
                    "textColor" to 0x80FF0000L,
                ),
            ) {
                requested += it
                typeface
            }

        assertNotNull(style)
        assertEquals(KlarnaMessagingTextAlignment.CENTER, style.textAlignment)
        assertEquals(KlarnaMessagingBadgeAlignment.START_OF_TEXT, style.badgeAlignment)
        assertSame(typeface, style.font)
        assertEquals(18f, style.fontSize)
        assertEquals(0x80FF0000.toInt(), style.textColor)
        assertEquals(listOf("assets/fonts/Brand.ttf"), requested)
    }

    @Test
    fun buildStyleKeepsTheOtherFieldsWhenTheFontFailsToLoad() {
        val style =
            KlarnaMessagingNativeMapping.buildStyle(
                unsetStyle + mapOf("fontAsset" to "assets/fonts/Missing.ttf", "fontSize" to 12),
            ) { null }

        assertNotNull(style)
        assertNull(style.font)
        assertEquals(12f, style.fontSize)
    }

    @Test
    fun buildStyleDoesNotLoadAnEmptyFontAsset() {
        var fontRequested = false

        val style =
            KlarnaMessagingNativeMapping.buildStyle(
                unsetStyle + mapOf("fontAsset" to "", "textAlignment" to "start"),
            ) {
                fontRequested = true
                null
            }

        assertNotNull(style)
        assertNull(style.font)
        assertEquals(KlarnaMessagingTextAlignment.START, style.textAlignment)
        assertFalse(fontRequested)
    }

    @Test
    fun buildStyleIgnoresUnknownAlignments() {
        val style =
            KlarnaMessagingNativeMapping.buildStyle(
                unsetStyle + mapOf("textAlignment" to "left", "badgeAlignment" to "endOfText"),
            ) { null }

        assertNotNull(style)
        assertNull(style.textAlignment)
        assertNull(style.badgeAlignment)
    }
}
