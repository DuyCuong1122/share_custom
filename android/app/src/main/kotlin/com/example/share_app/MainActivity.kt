package com.example.share_app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.util.Patterns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "custom_share"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "share" -> {
                    val args = call.arguments as? Map<*, *>
                    val target = args?.get("target") as? String
                    val text = args?.get("text") as? String
                    val subject = args?.get("subject") as? String
                    val phone = args?.get("phone") as? String
                    val email = args?.get("email") as? String
                    if (target == null || text == null) {
                        result.error("ARG_ERROR", "Missing target or text", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val success = when (target) {
                            "whatsapp" -> shareToPackage("com.whatsapp", text)
                            "messenger" -> shareToPackage("com.facebook.orca", text)
                            "facebook" -> shareFacebook(text)
                            "twitter" -> shareToPackage("com.twitter.android", text)
                            "zalo" -> shareToPackage("com.zing.zalo", text)
                            "instagram" -> shareToPackage("com.instagram.android", text)
                            "sms" -> shareSms(text, phone)
                            "email" -> shareEmail(text, subject, email)
                            else -> false
                        }
                        if (success) result.success(true) else result.error("NOT_INSTALLED", "App not installed or failed", null)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun shareToPackage(packageName: String, text: String): Boolean {
        return try {
            val intent = Intent(Intent.ACTION_SEND)
            intent.type = "text/plain"
            intent.putExtra(Intent.EXTRA_TEXT, text)
            intent.`package` = packageName
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        } catch (_: Exception) {
            false
        }
    }

    private fun shareSms(text: String, phone: String?): Boolean {
        return try {
            val uri = if (!phone.isNullOrBlank()) Uri.parse("smsto:$phone") else Uri.parse("smsto:")
            val intent = Intent(Intent.ACTION_SENDTO, uri)
            intent.putExtra("sms_body", text)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun shareEmail(text: String, subject: String?, email: String?): Boolean {
        return try {
            val uriBuilder = StringBuilder("mailto:")
            if (!email.isNullOrBlank()) uriBuilder.append(email)
            val intent = Intent(Intent.ACTION_SENDTO)
            intent.data = Uri.parse(uriBuilder.toString())
            if (!subject.isNullOrBlank()) intent.putExtra(Intent.EXTRA_SUBJECT, subject)
            intent.putExtra(Intent.EXTRA_TEXT, text)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun shareFacebook(text: String): Boolean {
        val link = firstUrl(text) ?: return false
        val href = "https://www.facebook.com/sharer/sharer.php?u=" + Uri.encode(link)
        val fbUri = Uri.parse("fb://facewebmodal/f?href=" + Uri.encode(href))
        return try {
            val intent = Intent(Intent.ACTION_VIEW, fbUri)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun firstUrl(text: String): String? {
        val matcher = Patterns.WEB_URL.matcher(text)
        return if (matcher.find()) matcher.group() else null
    }
}
