package app.flutter.picorigin

import android.content.Intent
import android.net.Uri
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "picorigin/browser"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getBrowsers" -> result.success(getBrowsers())
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                        val packageName = call.argument<String>("packageName")
                        if (url.isNullOrBlank() || packageName.isNullOrBlank()) {
                            result.success(false)
                        } else {
                            result.success(openUrl(url, packageName))
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun getBrowsers(): List<Map<String, String>> {
        val intents = listOf("http", "https").map { scheme ->
            Intent(Intent.ACTION_VIEW, Uri.fromParts(scheme, "", null)).apply {
                addCategory(Intent.CATEGORY_BROWSABLE)
            }
        }
        val activities = intents.flatMap { intent ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.queryIntentActivities(
                    intent,
                    PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_ALL.toLong())
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.queryIntentActivities(intent, PackageManager.MATCH_ALL)
            }
        }
        return activities.map { info ->
            mapOf(
                "name" to info.loadLabel(packageManager).toString(),
                "packageName" to info.activityInfo.packageName
            )
        }.distinctBy { it["packageName"] }.sortedBy { it["name"]?.lowercase() }
    }

    private fun openUrl(url: String, packageName: String): Boolean = try {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
            setPackage(packageName)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(intent)
        true
    } catch (_: Exception) {
        false
    }
}
