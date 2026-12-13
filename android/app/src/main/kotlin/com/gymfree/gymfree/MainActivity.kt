package com.gymfree.gymfree

import android.app.DownloadManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.Settings
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {

    private var channel: MethodChannel? = null
    private var poseEngine: PoseEngine? = null

    /** The system tells us when a DownloadManager job finishes; forward it to Dart. */
    private val downloadDone = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val id = intent.getLongExtra(DownloadManager.EXTRA_DOWNLOAD_ID, -1L)
            if (id < 0) return
            channel?.invokeMethod("downloadComplete", downloadStatus(id))
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ContextCompat.registerReceiver(
            this,
            downloadDone,
            IntentFilter(DownloadManager.ACTION_DOWNLOAD_COMPLETE),
            ContextCompat.RECEIVER_EXPORTED, // system broadcast
        )
    }

    override fun onDestroy() {
        poseEngine?.dispose()
        poseEngine = null
        unregisterReceiver(downloadDone)
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        poseEngine = PoseEngine(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "installApk" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrEmpty()) {
                            result.error("no_path", "APK 경로가 없습니다", null)
                        } else {
                            result.success(installApk(path))
                        }
                    }
                    // Background download through the system DownloadManager:
                    // keeps going when the screen is left or the app is
                    // backgrounded, shows its own notification, survives the
                    // process being killed.
                    "startDownload" -> {
                        val url = call.argument<String>("url")
                        val fileName = call.argument<String>("fileName") ?: "app-latest.apk"
                        val title = call.argument<String>("title") ?: "Gym Free"
                        val desc = call.argument<String>("description") ?: ""
                        if (url.isNullOrEmpty()) {
                            result.error("no_url", "URL이 없습니다", null)
                        } else {
                            result.success(startDownload(url, fileName, title, desc))
                        }
                    }
                    "downloadStatus" -> {
                        val id = call.argument<Number>("id")?.toLong() ?: -1L
                        result.success(downloadStatus(id))
                    }
                    "cancelDownload" -> {
                        val id = call.argument<Number>("id")?.toLong() ?: -1L
                        if (id >= 0) downloadManager.remove(id)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private val downloadManager: DownloadManager
        get() = getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager

    private fun downloadFile(fileName: String): File =
        File(getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS), fileName)

    private fun startDownload(url: String, fileName: String, title: String, desc: String): Long {
        downloadFile(fileName).delete()
        val req = DownloadManager.Request(Uri.parse(url))
            .setTitle(title)
            .setDescription(desc)
            .setMimeType("application/vnd.android.package-archive")
            .setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE)
            .setAllowedOverMetered(true)
            .setAllowedOverRoaming(true)
            .setDestinationInExternalFilesDir(this, Environment.DIRECTORY_DOWNLOADS, fileName)
        return downloadManager.enqueue(req)
    }

    /**
     * status: "pending" | "running" | "paused" | "done" | "failed" | "unknown"
     * plus received/total bytes and, when done, the local file path.
     */
    private fun downloadStatus(id: Long): Map<String, Any?> {
        if (id < 0) return mapOf("id" to id, "status" to "unknown")
        val c = downloadManager.query(DownloadManager.Query().setFilterById(id))
            ?: return mapOf("id" to id, "status" to "unknown")
        c.use { cur ->
            if (!cur.moveToFirst()) return mapOf("id" to id, "status" to "unknown")
            val status = when (cur.getInt(cur.getColumnIndexOrThrow(DownloadManager.COLUMN_STATUS))) {
                DownloadManager.STATUS_PENDING -> "pending"
                DownloadManager.STATUS_RUNNING -> "running"
                DownloadManager.STATUS_PAUSED -> "paused"
                DownloadManager.STATUS_SUCCESSFUL -> "done"
                DownloadManager.STATUS_FAILED -> "failed"
                else -> "unknown"
            }
            val received = cur.getLong(cur.getColumnIndexOrThrow(DownloadManager.COLUMN_BYTES_DOWNLOADED_SO_FAR))
            val total = cur.getLong(cur.getColumnIndexOrThrow(DownloadManager.COLUMN_TOTAL_SIZE_BYTES))
            val reason = cur.getInt(cur.getColumnIndexOrThrow(DownloadManager.COLUMN_REASON))
            val localUri = cur.getString(cur.getColumnIndexOrThrow(DownloadManager.COLUMN_LOCAL_URI))
            val path = localUri?.let { Uri.parse(it).path }
            return mapOf(
                "id" to id,
                "status" to status,
                "received" to received,
                "total" to total,
                "reason" to reason,
                "path" to path,
            )
        }
    }

    /** Hands [path] to the system package installer. */
    private fun installApk(path: String): String {
        val file = File(path)
        if (!file.exists()) return "missing"

        // Android 8+: without "install unknown apps" we can only open that setting.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !packageManager.canRequestPackageInstalls()
        ) {
            startActivity(
                Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName"),
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
            return "need_permission"
        }

        val uri = FileProvider.getUriForFile(this, "$packageName.updateprovider", file)
        startActivity(
            Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            }
        )
        return "ok"
    }

    private companion object {
        const val CHANNEL = "gymfree/installer"
    }
}
