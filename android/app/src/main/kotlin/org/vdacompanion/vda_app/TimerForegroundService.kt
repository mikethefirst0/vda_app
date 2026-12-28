package org.vdacompanion.vda_app

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/**
 * Keeps the process in the foreground while the sharing timer counts down.
 *
 * Android freezes (and later kills) cached background processes, which stops
 * the Dart isolate that owns the countdown and the "time is up" alert. While
 * this service runs the process stays active, and a partial wake lock keeps
 * the CPU awake with the screen off so the Dart timers keep firing. The
 * service owns only the silent status notification (the same id as
 * [TimerNotifier.ONGOING_ID]); the timer state itself stays in Dart
 * (`lib/timer.dart`).
 */
class TimerForegroundService : Service() {
    private var wakeLock: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notification = TimerNotifier.status(
            this,
            remainingMs = intent?.getLongExtra(EXTRA_REMAINING_MS, 0L) ?: 0L,
            totalMs = intent?.getLongExtra(EXTRA_TOTAL_MS, 1000L) ?: 1000L,
            running = true,
            speaker = intent?.getIntExtra(EXTRA_SPEAKER, 1) ?: 1,
        )
        try {
            if (Build.VERSION.SDK_INT >= 34) {
                startForeground(
                    TimerNotifier.ONGOING_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
                )
            } else {
                startForeground(TimerNotifier.ONGOING_ID, notification)
            }
        } catch (_: Exception) {
            // Android refused the foreground start (for example, started from
            // the background). Stop quietly: the Dart timer keeps working.
            stopSelf()
            return START_NOT_STICKY
        }
        running = true
        acquireWakeLock()
        return START_NOT_STICKY
    }

    private fun acquireWakeLock() {
        if (wakeLock == null) {
            val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
            wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, WAKE_LOCK_TAG).apply {
                setReferenceCounted(false)
            }
        }
        val lock = wakeLock ?: return
        if (!lock.isHeld) {
            try {
                lock.acquire()
            } catch (_: SecurityException) {
            }
        }
    }

    /**
     * Leaves the foreground state right now, on the calling (main) thread, and
     * asks Android to destroy the service. Dart posts the paused status
     * notification immediately after `timerForegroundStop`; if the foreground
     * notification were removed later in [onDestroy], it would cancel that
     * paused notification too.
     */
    internal fun stopForegroundNow() {
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        running = false
        if (instance === this) {
            instance = null
        }
        wakeLock?.let { lock ->
            if (lock.isHeld) {
                lock.release()
            }
        }
        wakeLock = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }

    companion object {
        const val WAKE_LOCK_TAG = "opora:timer"
        private const val EXTRA_REMAINING_MS = "remainingMs"
        private const val EXTRA_TOTAL_MS = "totalMs"
        private const val EXTRA_SPEAKER = "speaker"

        /** True while the service has called `startForeground` and is alive. */
        @Volatile
        var running: Boolean = false
            private set

        /** The live service instance, if Android has already created it. */
        @Volatile
        private var instance: TimerForegroundService? = null

        internal fun intent(c: Context, remainingMs: Long, totalMs: Long, speaker: Int): Intent =
            Intent(c, TimerForegroundService::class.java)
                .putExtra(EXTRA_REMAINING_MS, remainingMs)
                .putExtra(EXTRA_TOTAL_MS, totalMs)
                .putExtra(EXTRA_SPEAKER, speaker)

        /** Starts the foreground countdown. Returns false when Android refuses. */
        fun start(c: Context, remainingMs: Long, totalMs: Long, speaker: Int): Boolean {
            val i = intent(c, remainingMs, totalMs, speaker)
            return try {
                if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(i) else c.startService(i)
                true
            } catch (_: Exception) {
                false
            }
        }

        /** Refreshes the status notification while the service is running. */
        fun update(c: Context, remainingMs: Long, totalMs: Long, speaker: Int) {
            if (!running) return
            TimerNotifier.show(c, remainingMs, totalMs, true, speaker)
        }

        /** Stops the foreground countdown and removes its notification. */
        fun stop(c: Context) {
            running = false
            val live = instance
            if (live != null) {
                live.stopForegroundNow()
                return
            }
            try {
                c.stopService(Intent(c, TimerForegroundService::class.java))
            } catch (_: Exception) {
            }
        }
    }
}
