package com.klarna.mobile.sdk.klarna_network_messaging

import android.content.Context
import android.content.res.AssetManager
import android.graphics.Typeface
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import org.mockito.MockedStatic
import org.mockito.Mockito.any
import org.mockito.Mockito.anyString
import org.mockito.Mockito.mock
import org.mockito.Mockito.mockStatic
import org.mockito.Mockito.times
import org.mockito.Mockito.`when`
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertNull
import kotlin.test.assertSame

class KlarnaMessagingFontLoaderTest {
    private val assetPath = "assets/fonts/Brand.ttf"
    private val assetKey = "flutter_assets/assets/fonts/Brand.ttf"

    private val assetManager = mock(AssetManager::class.java)
    private val context = mock(Context::class.java)
    private val flutterAssets = mock(FlutterPlugin.FlutterAssets::class.java)

    private lateinit var typefaceStatic: MockedStatic<Typeface>
    private lateinit var logStatic: MockedStatic<Log>

    @BeforeTest
    fun setUp() {
        `when`(context.assets).thenReturn(assetManager)
        `when`(flutterAssets.getAssetFilePathByName(assetPath)).thenReturn(assetKey)
        typefaceStatic = mockStatic(Typeface::class.java)
        logStatic = mockStatic(Log::class.java)
    }

    @AfterTest
    fun tearDown() {
        typefaceStatic.close()
        logStatic.close()
    }

    @Test
    fun loadsTheFontFromTheFlutterAssetKey() {
        val typeface = mock(Typeface::class.java)
        typefaceStatic.`when`<Typeface> { Typeface.createFromAsset(assetManager, assetKey) }.thenReturn(typeface)

        val loaded = KlarnaMessagingFontLoader(flutterAssets).load(context, assetPath)

        assertSame(typeface, loaded)
    }

    @Test
    fun cachesALoadedFont() {
        val typeface = mock(Typeface::class.java)
        typefaceStatic.`when`<Typeface> { Typeface.createFromAsset(assetManager, assetKey) }.thenReturn(typeface)
        val loader = KlarnaMessagingFontLoader(flutterAssets)

        assertSame(typeface, loader.load(context, assetPath))
        assertSame(typeface, loader.load(context, assetPath))

        typefaceStatic.verify({ Typeface.createFromAsset(any(), anyString()) }, times(1))
    }

    @Test
    fun returnsNullWhenTheFontCannotBeLoaded() {
        typefaceStatic
            .`when`<Typeface> { Typeface.createFromAsset(assetManager, assetKey) }
            .thenThrow(RuntimeException("Font asset not found $assetKey"))

        val loaded = KlarnaMessagingFontLoader(flutterAssets).load(context, assetPath)

        assertNull(loaded)
        logStatic.verify({ Log.w(anyString(), anyString(), any(Throwable::class.java)) }, times(1))
    }

    @Test
    fun retriesAFontThatFailedToLoad() {
        val typeface = mock(Typeface::class.java)
        typefaceStatic
            .`when`<Typeface> { Typeface.createFromAsset(assetManager, assetKey) }
            .thenThrow(RuntimeException("Font asset not found $assetKey"))
            .thenReturn(typeface)
        val loader = KlarnaMessagingFontLoader(flutterAssets)

        assertNull(loader.load(context, assetPath))
        assertSame(typeface, loader.load(context, assetPath))
    }
}
