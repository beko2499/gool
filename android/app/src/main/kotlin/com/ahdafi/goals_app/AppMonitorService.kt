package com.ahdafi.goals_app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat

class AppMonitorService : Service() {
    private var blockedApps: List<String> = emptyList()
    private val handler = Handler(Looper.getMainLooper())
    private var monitoringRunnable: Runnable? = null
    private var lastCheckedApp: String? = null

    companion object {
        private const val CHANNEL_ID = "AppMonitorChannel"
        private const val NOTIFICATION_ID = 1
        private const val CHECK_INTERVAL = 1000L // Check every second
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        intent?.getStringArrayListExtra("blockedApps")?.let {
            blockedApps = it
        }

        android.util.Log.d("AppMonitor", "Service started! Blocked apps: $blockedApps")

        startForeground(NOTIFICATION_ID, createNotification())
        startMonitoring()

        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        stopMonitoring()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "App Monitor",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Monitoring blocked apps"
            }

            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            intent,
            PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("وضع التركيز نشط")
            .setContentText("${blockedApps.size} تطبيق محظور")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()
    }

    private fun startMonitoring() {
        monitoringRunnable = object : Runnable {
            override fun run() {
                checkForegroundApp()
                handler.postDelayed(this, CHECK_INTERVAL)
            }
        }
        handler.post(monitoringRunnable!!)
    }

    private fun stopMonitoring() {
        monitoringRunnable?.let {
            handler.removeCallbacks(it)
        }
    }

    private fun checkForegroundApp() {
        val currentApp = getForegroundApp()
        
        android.util.Log.d("AppMonitor", "Checking foreground app: $currentApp, blocked apps: $blockedApps")

        if (currentApp != null &&
            blockedApps.contains(currentApp) &&
            currentApp != packageName &&
            currentApp != lastCheckedApp) {

            android.util.Log.d("AppMonitor", "BLOCKED! Showing block screen for: $currentApp")
            lastCheckedApp = currentApp
            showBlockScreen(currentApp)

            // Reset after a short delay to allow re-blocking if user tries again
            handler.postDelayed({
                lastCheckedApp = null
            }, 2000)
        }
    }

    private fun getForegroundApp(): String? {
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val time = System.currentTimeMillis()

        val stats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            time - 1000 * 10,
            time
        )

        if (stats != null && stats.isNotEmpty()) {
            val sortedStats = stats.sortedByDescending { it.lastTimeUsed }
            return sortedStats.firstOrNull()?.packageName
        }

        return null
    }

    private fun showBlockScreen(packageName: String) {
        android.util.Log.d("AppMonitor", "Launching block overlay service...")
        BlockOverlayService.show(this, packageName, getAppName(packageName))
    }

    private fun getAppName(packageName: String): String {
        return try {
            val appInfo = packageManager.getApplicationInfo(packageName, 0)
            packageManager.getApplicationLabel(appInfo).toString()
        } catch (e: Exception) {
            packageName
        }
    }
}
