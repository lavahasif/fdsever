package com.hasif.fdserver.fdserver.siteguard

import android.app.Activity
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.net.Uri
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.MediaController
import android.widget.TextView
import android.widget.VideoView
import java.io.File
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Full-screen native video player launched automatically when a blocked app, blocked URL,
 * or the 10-minute continuous YouTube kill switch triggers with Custom Video diversion enabled.
 *
 * Works offline and even when the Flutter engine is not running.
 */
class CustomVideoPlayerActivity : Activity() {

    private var videoView: VideoView? = null
    private var isPreview: Boolean = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        isRunning.set(true)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)

        isPreview = intent.getBooleanExtra(EXTRA_IS_PREVIEW, false)
        val source = intent.getStringExtra(EXTRA_VIDEO_SOURCE)
            ?.takeIf { it.isNotBlank() }
            ?: SiteGuardPrefs.getCustomVideoSource(this)
        val reason = intent.getStringExtra(EXTRA_REASON) ?: "Focus Diversion"

        if (source.isBlank()) {
            isRunning.set(false)
            finish()
            return
        }

        // If it's a web page link (e.g. YouTube/Vimeo) rather than a direct media file, delegate to ACTION_VIEW
        val lower = source.lowercase()
        val isHttpWebPage = (lower.startsWith("http://") || lower.startsWith("https://")) &&
            !(lower.endsWith(".mp4") || lower.endsWith(".m3u8") || lower.endsWith(".webm") || lower.endsWith(".mkv"))
        if (isHttpWebPage) {
            try {
                val viewIntent = Intent(Intent.ACTION_VIEW, Uri.parse(source)).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(viewIntent)
            } catch (_: Throwable) {
            }
            isRunning.set(false)
            finish()
            return
        }

        val dp = { value: Int ->
            TypedValue.applyDimension(
                TypedValue.COMPLEX_UNIT_DIP,
                value.toFloat(),
                resources.displayMetrics
            ).toInt()
        }

        val root = FrameLayout(this).apply {
            setBackgroundColor(Color.BLACK)
        }

        val player = VideoView(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
                Gravity.CENTER
            )
        }
        videoView = player

        val mediaController = MediaController(this)
        mediaController.setAnchorView(player)
        player.setMediaController(mediaController)

        val statusText = TextView(this).apply {
            text = "Loading video..."
            setTextColor(Color.parseColor("#A1A1AA"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f)
            gravity = Gravity.CENTER
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
                Gravity.CENTER
            )
        }

        // Top overlay bar with reason and close button
        val topBar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setBackgroundColor(Color.parseColor("#AA09090B"))
            setPadding(dp(16), dp(36), dp(16), dp(12))
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
                Gravity.TOP
            )
        }

        val titleView = TextView(this).apply {
            text = reason
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
            setTypeface(null, Typeface.BOLD)
            layoutParams = LinearLayout.LayoutParams(
                0,
                ViewGroup.LayoutParams.WRAP_CONTENT,
                1f
            )
        }

        val closeBtn = Button(this).apply {
            text = if (isPreview) "Close" else "Done (Home)"
            isAllCaps = false
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f)
            setPadding(dp(14), dp(6), dp(14), dp(6))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#059669"))
                cornerRadius = dp(10).toFloat()
            }
            setOnClickListener { exitPlayerSafely() }
        }

        topBar.addView(titleView)
        topBar.addView(closeBtn)

        root.addView(player)
        root.addView(statusText)
        root.addView(topBar)
        setContentView(root)

        player.setOnPreparedListener { mp ->
            statusText.visibility = android.view.View.GONE
            mp.isLooping = false
            player.start()
        }
        player.setOnCompletionListener {
            // Video finished playing — exit cleanly instead of restarting or looping
            exitPlayerSafely()
        }
        player.setOnErrorListener { _, _, _ ->
            statusText.text = "Unable to play video:\n$source"
            statusText.visibility = android.view.View.VISIBLE
            true
        }

        try {
            if (source.startsWith("content://") || source.startsWith("file://") ||
                source.startsWith("http://") || source.startsWith("https://")
            ) {
                player.setVideoURI(Uri.parse(source))
            } else {
                val f = File(source)
                if (f.exists()) {
                    player.setVideoPath(f.absolutePath)
                } else {
                    statusText.text = "Video file not found:\n$source"
                }
            }
        } catch (e: Throwable) {
            statusText.text = "Error loading video: ${e.message}"
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        exitPlayerSafely()
    }

    /**
     * When launched from a block event (not a Settings preview), send the user to the
     * Android Home screen BEFORE finishing so they never drop straight back into the
     * blocked browser tab or blocked app (which would otherwise re-trigger the block loop).
     */
    private fun exitPlayerSafely() {
        lastClosedAtMs = System.currentTimeMillis()
        isRunning.set(false)
        try {
            videoView?.stopPlayback()
        } catch (_: Throwable) {
        }
        if (!isPreview) {
            try {
                val homeIntent = Intent(Intent.ACTION_MAIN).apply {
                    addCategory(Intent.CATEGORY_HOME)
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                startActivity(homeIntent)
            } catch (_: Throwable) {
            }
            finishAndRemoveTask()
        } else {
            finish()
        }
    }

    override fun onPause() {
        super.onPause()
        try {
            videoView?.pause()
        } catch (_: Throwable) {
        }
    }

    override fun onDestroy() {
        lastClosedAtMs = System.currentTimeMillis()
        isRunning.set(false)
        try {
            videoView?.stopPlayback()
        } catch (_: Throwable) {
        }
        super.onDestroy()
    }

    companion object {
        const val EXTRA_VIDEO_SOURCE = "video_source"
        const val EXTRA_REASON = "reason"
        const val EXTRA_IS_PREVIEW = "is_preview"

        val isRunning = AtomicBoolean(false)

        @Volatile
        var lastClosedAtMs: Long = 0L

        @Volatile
        private var lastLaunchedAtMs: Long = 0L

        fun launch(
            context: Context,
            reason: String,
            explicitSource: String? = null,
            isPreview: Boolean = false
        ): Boolean {
            val now = System.currentTimeMillis()
            // Prevent recursive/duplicate launches while already playing or within 4s cooldown
            if (!isPreview) {
                if (isRunning.get()) return true
                if (now - lastLaunchedAtMs < 4_000L) return true
                if (now - lastClosedAtMs < 3_000L) return true
            }

            val source = explicitSource?.takeIf { it.isNotBlank() }
                ?: SiteGuardPrefs.getCustomVideoSource(context)
            if (source.isBlank()) return false

            return try {
                lastLaunchedAtMs = now
                val intent = Intent(context, CustomVideoPlayerActivity::class.java).apply {
                    putExtra(EXTRA_VIDEO_SOURCE, source)
                    putExtra(EXTRA_REASON, reason)
                    putExtra(EXTRA_IS_PREVIEW, isPreview)
                    addFlags(
                        Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP or
                            Intent.FLAG_ACTIVITY_CLEAR_TOP
                    )
                }
                if (context is Activity) {
                    context.startActivity(intent)
                } else {
                    val pending = PendingIntent.getActivity(
                        context,
                        7421,
                        intent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
                    pending.send()
                }
                true
            } catch (_: Throwable) {
                false
            }
        }
    }
}
