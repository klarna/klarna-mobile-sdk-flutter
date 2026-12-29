package com.klarna.mobile.sdk.klarna_network_messaging

import android.content.Context
import android.graphics.Typeface
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import java.util.concurrent.ConcurrentHashMap

internal class KlarnaMessagingFontLoader(
    private val flutterAssets: FlutterPlugin.FlutterAssets,
) {
    private val cache = ConcurrentHashMap<String, Typeface>()

    fun load(
        context: Context,
        assetPath: String,
    ): Typeface? {
        cache[assetPath]?.let { return it }
        return try {
            val key = flutterAssets.getAssetFilePathByName(assetPath)
            Typeface.createFromAsset(context.assets, key).also { cache[assetPath] = it }
        } catch (e: Exception) {
            Log.w(TAG, "Failed to load font asset '$assetPath', using the default font", e)
            null
        }
    }

    companion object {
        private const val TAG = "KlarnaMessaging"
    }
}
