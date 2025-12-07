package com.ahdafi.goals_app

import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView

class BlockOverlayService : Service() {
    
    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private val handler = Handler(Looper.getMainLooper())
    
    companion object {
        private const val EXTRA_APP_NAME = "appName"
        private const val EXTRA_PACKAGE_NAME = "packageName"
        
        fun show(context: Context, packageName: String, appName: String) {
            val intent = Intent(context, BlockOverlayService::class.java)
            intent.putExtra(EXTRA_APP_NAME, appName)
            intent.putExtra(EXTRA_PACKAGE_NAME, packageName)
            context.startService(intent)
        }
    }
    
    override fun onBind(intent: Intent?): IBinder? = null
    
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val appName = intent?.getStringExtra(EXTRA_APP_NAME) ?: ""
        val packageName = intent?.getStringExtra(EXTRA_PACKAGE_NAME) ?: ""
        
        android.util.Log.d("BlockOverlay", "Showing overlay for: $appName ($packageName)")
        
        showOverlay(appName)
        
        // Auto dismiss after 3 seconds
        handler.postDelayed({
            hideOverlay()
            // Return to our app
            val mainIntent = Intent(this, MainActivity::class.java)
            mainIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            startActivity(mainIntent)
            stopSelf()
        }, 3000)
        
        return START_NOT_STICKY
    }
    
    private fun showOverlay(appName: String) {
        if (overlayView != null) return
        
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        
        val layoutParams = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            else
                WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        )
        layoutParams.gravity = Gravity.CENTER
        
        overlayView = createOverlayView(appName)
        
        try {
            windowManager?.addView(overlayView, layoutParams)
            android.util.Log.d("BlockOverlay", "Overlay view added successfully")
        } catch (e: Exception) {
            android.util.Log.e("BlockOverlay", "Error adding overlay: ${e.message}")
        }
    }
    
    private fun createOverlayView(appName: String): View {
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#E53935"))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.MATCH_PARENT
            )
        }
        
        // Icon
        val iconText = TextView(this).apply {
            text = "🚫"
            textSize = 80f
            gravity = Gravity.CENTER
        }
        
        // Title
        val titleText = TextView(this).apply {
            text = "تطبيق محظور"
            textSize = 36f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(20, 40, 20, 20)
        }
        
        // Message
        val messageText = TextView(this).apply {
            text = "التطبيق \"$appName\" محظور حالياً\n\nأنجز هدفك أولاً!"
            textSize = 20f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(40, 20, 40, 20)
        }
        
        // Back text
        val backText = TextView(this).apply {
            text = "العودة للتطبيق..."
            textSize = 16f
            setTextColor(Color.parseColor("#FFCCCC"))
            gravity = Gravity.CENTER
            setPadding(20, 60, 20, 20)
        }
        
        layout.addView(iconText)
        layout.addView(titleText)
        layout.addView(messageText)
        layout.addView(backText)
        
        return layout
    }
    
    private fun hideOverlay() {
        overlayView?.let {
            try {
                windowManager?.removeView(it)
                android.util.Log.d("BlockOverlay", "Overlay view removed")
            } catch (e: Exception) {
                android.util.Log.e("BlockOverlay", "Error removing overlay: ${e.message}")
            }
        }
        overlayView = null
    }
    
    override fun onDestroy() {
        super.onDestroy()
        hideOverlay()
    }
}
