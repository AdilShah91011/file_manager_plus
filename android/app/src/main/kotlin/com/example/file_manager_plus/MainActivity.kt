package com.example.file_manager_plus

import android.accounts.AccountManager
import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    // 🌟 Channels for our tasks
    private val THUMB_CHANNEL = "file_manager_plus/video_thumbnail"
    private val ACCOUNTS_CHANNEL = "com.file_manager_plus/accounts"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // 2. Device Email Accounts Channel Handler
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACCOUNTS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getDeviceEmails" -> {
                        try {
                            val am = AccountManager.get(this)
                            // com.google accounts fetch karein
                            val accounts = am.getAccountsByType("com.google")

                            if (accounts.isNotEmpty()) {
                                val emailList = accounts.map { it.name }
                                result.success(emailList)
                            } else {
                                // Agar fir bhi native check block ho, toh an empty list send karein taaki Flutter capture kare
                                result.success(emptyList<String>())
                            }
                        } catch (e: Exception) {
                            result.error("UNAVAILABLE", "Failed to fetch accounts", e.localizedMessage)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        // 2. 🌟 New Device Email Accounts Channel Handler
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACCOUNTS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getDeviceEmails" -> {
                        try {
                            val am = AccountManager.get(this)
                            // "com.google" filter picks Google accounts seamlessly
                            val accounts = am.getAccountsByType("com.google")
                            val emailList = accounts.map { it.name }
                            result.success(emailList)
                        } catch (e: Exception) {
                            result.error("UNAVAILABLE", "Failed to fetch accounts", e.localizedMessage)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun generateThumbnail(path: String, maxWidth: Int, quality: Int): ByteArray? {
        val retriever = MediaMetadataRetriever()
        return try {
            retriever.setDataSource(path)

            val frame: Bitmap = retriever.getFrameAtTime(
                1_000_000L,
                MediaMetadataRetriever.OPTION_CLOSEST_SYNC
            ) ?: retriever.frameAtTime ?: return null

            val scale = maxWidth.toFloat() / frame.width.toFloat()
            val targetWidth = maxWidth
            val targetHeight = (frame.height * scale).toInt().coerceAtLeast(1)
            val scaled = Bitmap.createScaledBitmap(frame, targetWidth, targetHeight, true)

            val stream = ByteArrayOutputStream()
            scaled.compress(Bitmap.CompressFormat.JPEG, quality, stream)
            stream.toByteArray()
        } catch (e: Exception) {
            null
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
    }
}