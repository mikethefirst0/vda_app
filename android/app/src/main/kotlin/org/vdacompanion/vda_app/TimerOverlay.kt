package org.vdacompanion.vda_app

import android.content.Context
import android.graphics.PixelFormat
import android.os.Build
import android.provider.Settings
import android.view.Gravity
import android.view.WindowManager

internal data class OverlayPoint(val x: Int, val y: Int)

internal fun clampOverlayPosition(
    x: Int,
    y: Int,
    size: Int,
    width: Int,
    height: Int,
): OverlayPoint = OverlayPoint(
    x = x.coerceIn(0, (width - size).coerceAtLeast(0)),
    y = y.coerceIn(0, (height - size).coerceAtLeast(0)),
)

class TimerOverlay(
    private val context: Context,
    private val events: Events,
) {
    interface Events {
        fun onTap()
        fun onDoubleTap()
        fun onLongPress()
    }

    private val wm =
        context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val density = context.resources.displayMetrics.density
    private var view: TimerBubbleView? = null
    private var params: WindowManager.LayoutParams? = null

    fun allowed(): Boolean =
        Build.VERSION.SDK_INT < 23 || Settings.canDrawOverlays(context)

    fun show(remainingMs: Long, totalMs: Long, running: Boolean, speaker: Int) {
        val existing = view
        if (existing != null) {
            existing.update(remainingMs, totalMs, running, speaker)
            return
        }
        if (!allowed()) return
        val v = TimerBubbleView(
            context,
            onTap = { events.onTap() },
            onDoubleTap = { events.onDoubleTap() },
            onLongPress = { events.onLongPress() },
            onDrag = { dx, dy -> move(dx, dy) },
        )
        val metrics = context.resources.displayMetrics
        val size = v.desiredSize()
        val margin = (12 * density).toInt()
        val p = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            if (Build.VERSION.SDK_INT >= 26) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            },
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT,
        )
        p.gravity = Gravity.TOP or Gravity.START
        p.x = (metrics.widthPixels - size - margin).coerceAtLeast(margin)
        p.y = (metrics.heightPixels * 0.3f).toInt()
        v.update(remainingMs, totalMs, running, speaker)
        try {
            wm.addView(v, p)
            view = v
            params = p
        } catch (_: Exception) {
            // Permission revoked or window type not allowed; keep app-only bubble.
        }
    }

    private fun move(dx: Float, dy: Float) {
        val p = params ?: return
        val v = view ?: return
        val metrics = context.resources.displayMetrics
        val size = v.desiredSize()
        val clamped = clampOverlayPosition(
            p.x + dx.toInt(),
            p.y + dy.toInt(),
            size,
            metrics.widthPixels,
            metrics.heightPixels,
        )
        p.x = clamped.x
        p.y = clamped.y
        try {
            wm.updateViewLayout(v, p)
        } catch (_: Exception) {
        }
    }

    fun update(remainingMs: Long, totalMs: Long, running: Boolean, speaker: Int) {
        view?.update(remainingMs, totalMs, running, speaker)
    }

    fun hide() {
        val v = view ?: return
        view = null
        params = null
        try {
            wm.removeView(v)
        } catch (_: Exception) {
        }
    }
}
