package com.ahdafi.goals_app

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView

class BlockScreenActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Make fullscreen and show over other apps
        window.setFlags(
            WindowManager.LayoutParams.FLAG_FULLSCREEN or
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
            WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED,
            WindowManager.LayoutParams.FLAG_FULLSCREEN or
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
            WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED
        )

        val packageName = intent.getStringExtra("packageName") ?: ""
        val appName = intent.getStringExtra("appName") ?: ""

        android.util.Log.d("BlockScreen", "Showing block screen for: $appName ($packageName)")

        setContentView(createBlockScreenLayout(appName))

        // Auto dismiss after 3 seconds and return to our app
        Handler(Looper.getMainLooper()).postDelayed({
            android.util.Log.d("BlockScreen", "Dismissing and returning to MainActivity")
            // Return to our app
            val mainIntent = Intent(this, MainActivity::class.java)
            mainIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            startActivity(mainIntent)
            finish()
        }, 3000)
    }

    private fun createBlockScreenLayout(appName: String): LinearLayout {
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#D32F2F"))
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
            textSize = 32f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(20, 40, 20, 20)
        }

        // Message
        val messageText = TextView(this).apply {
            text = "التطبيق \"$appName\" محظور حالياً\n\nأنجز هدفك أولاً!"
            textSize = 18f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(40, 20, 40, 20)
        }

        // Back button text
        val backText = TextView(this).apply {
            text = "العودة للتطبيق..."
            textSize = 14f
            setTextColor(Color.parseColor("#FFCCCC"))
            gravity = Gravity.CENTER
            setPadding(20, 40, 20, 20)
        }

        layout.addView(iconText)
        layout.addView(titleText)
        layout.addView(messageText)
        layout.addView(backText)

        return layout
    }

    override fun onBackPressed() {
        // Prevent back button
        // Do nothing - force user to wait for auto dismiss
    }
}
