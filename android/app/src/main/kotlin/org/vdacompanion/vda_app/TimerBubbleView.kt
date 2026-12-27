package org.vdacompanion.vda_app

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.GestureDetector
import android.view.MotionEvent
import android.view.View
import java.util.Locale
import kotlin.math.abs
import kotlin.math.min

@SuppressLint("ViewConstructor")
class TimerBubbleView(
    context: Context,
    private val onTap: () -> Unit,
    private val onDoubleTap: () -> Unit,
    private val onLongPress: () -> Unit,
    private val onDrag: (Float, Float) -> Unit,
) : View(context) {
    private val density = resources.displayMetrics.density
    private val sizePx = (72 * density).toInt()
    private val handler = Handler(Looper.getMainLooper())

    private var baseRemainingMs = 0L
    private var totalMs = 1L
    private var running = false
    private var speaker = 1
    private var baseAt = 0L

    private var downRawX = 0f
    private var downRawY = 0f
    private var lastRawX = 0f
    private var lastRawY = 0f
    private var dragging = false
    private val slop = (8 * density).toInt()

    private val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.argb(238, 30, 35, 42)
    }
    private val trackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = 5 * density
        strokeCap = Paint.Cap.ROUND
        color = Color.argb(70, 255, 255, 255)
    }
    private val arcPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = 5 * density
        strokeCap = Paint.Cap.ROUND
    }
    private val timePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        textAlign = Paint.Align.CENTER
        typeface = Typeface.DEFAULT_BOLD
    }
    private val badgePaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val badgeTextPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.rgb(30, 35, 42)
        textAlign = Paint.Align.CENTER
        typeface = Typeface.DEFAULT_BOLD
    }
    private val arcRect = RectF()

    private val gestures = GestureDetector(
        context,
        object : GestureDetector.SimpleOnGestureListener() {
            override fun onSingleTapConfirmed(e: MotionEvent): Boolean {
                onTap()
                return true
            }

            override fun onDoubleTap(e: MotionEvent): Boolean {
                onDoubleTap()
                return true
            }

            override fun onLongPress(e: MotionEvent) {
                onLongPress()
            }
        }
    )

    private val ticker = object : Runnable {
        override fun run() {
            invalidate()
            if (running && currentRemainingMs() > 0L) handler.postDelayed(this, 200)
        }
    }

    private fun currentRemainingMs(): Long {
        if (!running) return baseRemainingMs.coerceIn(0L, totalMs)
        val elapsed = SystemClock.elapsedRealtime() - baseAt
        return (baseRemainingMs - elapsed).coerceIn(0L, totalMs)
    }

    fun desiredSize(): Int = sizePx

    fun update(remainingMs: Long, totalMs: Long, running: Boolean, speaker: Int) {
        this.totalMs = totalMs.coerceAtLeast(1000L)
        this.baseRemainingMs = remainingMs.coerceIn(0L, this.totalMs)
        this.running = running && this.baseRemainingMs > 0L
        this.speaker = speaker.coerceAtLeast(1)
        this.baseAt = SystemClock.elapsedRealtime()
        handler.removeCallbacks(ticker)
        if (this.running) handler.postDelayed(ticker, 200)
        invalidate()
    }

    override fun onDetachedFromWindow() {
        handler.removeCallbacks(ticker)
        super.onDetachedFromWindow()
    }

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        setMeasuredDimension(sizePx, sizePx)
    }

    private val warningMs: Long
        get() = if (totalMs > 60000L) 30000L else 10000L

    override fun onDraw(canvas: Canvas) {
        val cx = width / 2f
        val cy = height / 2f
        val radius = min(cx, cy) - 2 * density
        val remaining = currentRemainingMs()
        val color = when {
            remaining <= 0L -> Color.rgb(239, 83, 80)
            remaining <= warningMs -> Color.rgb(255, 183, 77)
            else -> Color.rgb(128, 203, 196)
        }
        canvas.drawCircle(cx, cy, radius, bgPaint)
        val ringRadius = radius - 7 * density
        arcRect.set(
            cx - ringRadius,
            cy - ringRadius,
            cx + ringRadius,
            cy + ringRadius
        )
        canvas.drawCircle(cx, cy, ringRadius, trackPaint)
        val fraction = (remaining.toFloat() / totalMs.toFloat()).coerceIn(0f, 1f)
        if (fraction > 0f) {
            arcPaint.color = color
            canvas.drawArc(arcRect, -90f, 360f * fraction, false, arcPaint)
        }
        timePaint.color = if (remaining <= 0L) color else Color.WHITE
        timePaint.textSize = 16 * density
        val totalSeconds = remaining / 1000L
        val text = String.format(
            Locale.US,
            "%02d:%02d",
            totalSeconds / 60,
            totalSeconds % 60
        )
        val ty = cy - (timePaint.descent() + timePaint.ascent()) / 2f
        canvas.drawText(text, cx, ty, timePaint)
        val bx = cx + ringRadius * 0.72f
        val by = cy + ringRadius * 0.72f
        val br = 11 * density
        badgePaint.color = color
        canvas.drawCircle(bx, by, br, badgePaint)
        badgeTextPaint.textSize = 11 * density
        val label = if (speaker > 99) "99" else speaker.toString()
        val byText = by - (badgeTextPaint.descent() + badgeTextPaint.ascent()) / 2f
        canvas.drawText(label, bx, byText, badgeTextPaint)
    }

    @SuppressLint("ClickableViewAccessibility")
    override fun onTouchEvent(event: MotionEvent): Boolean {
        gestures.onTouchEvent(event)
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                downRawX = event.rawX
                downRawY = event.rawY
                lastRawX = event.rawX
                lastRawY = event.rawY
                dragging = false
            }
            MotionEvent.ACTION_MOVE -> {
                val dxTotal = event.rawX - downRawX
                val dyTotal = event.rawY - downRawY
                if (!dragging && (abs(dxTotal) > slop || abs(dyTotal) > slop)) {
                    dragging = true
                }
                if (dragging) {
                    onDrag(event.rawX - lastRawX, event.rawY - lastRawY)
                    lastRawX = event.rawX
                    lastRawY = event.rawY
                }
            }
            MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                dragging = false
            }
        }
        return true
    }
}
