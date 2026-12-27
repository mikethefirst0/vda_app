package org.vdacompanion.vda_app

import android.Manifest
import android.app.*
import android.content.*
import android.content.pm.PackageManager
import android.os.Build
import java.util.Calendar
import java.util.TimeZone

internal fun nextReminderMillis(
    nowMillis: Long,
    minute: Int,
    timeZone: TimeZone = TimeZone.getDefault(),
): Long {
    require(minute in 0..1439)
    val cal = Calendar.getInstance(timeZone).apply {
        timeInMillis = nowMillis
        set(Calendar.HOUR_OF_DAY, minute / 60)
        set(Calendar.MINUTE, minute % 60)
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
        if (timeInMillis <= nowMillis) add(Calendar.DATE, 1)
    }
    return cal.timeInMillis
}

class DailyReminder : BroadcastReceiver() {
    companion object {
        private const val CHANNEL = "personal_time"
        private const val ACTION = "org.vdacompanion.vda_app.DAILY"
        // Slots: 0 — daily reading, 1 — evening inventory, 2 — evening summary,
        // 3 — step of the day. Must match `_slots` in lib/reminders.dart.
        private const val SLOT_COUNT = 4
        private fun prefs(c: Context) = c.getSharedPreferences("opora_times", Context.MODE_PRIVATE)
        private fun manager(c: Context) = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        fun allowed(c: Context): Boolean {
            if (Build.VERSION.SDK_INT >= 33 &&
                c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return false
            val manager = manager(c)
            if (Build.VERSION.SDK_INT >= 24 && !manager.areNotificationsEnabled()) return false
            if (Build.VERSION.SDK_INT >= 26 && manager.getNotificationChannel(CHANNEL)?.importance == NotificationManager.IMPORTANCE_NONE) return false
            return true
        }
        fun configure(c: Context, slot: Int, minute: Int) {
            require(slot in 0 until SLOT_COUNT && minute in -1..1439)
            val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(c, DailyReminder::class.java).setAction(ACTION).putExtra("slot",slot)
            val token = PendingIntent.getBroadcast(c,slot,intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            if (minute == -1) {
                am.cancel(token)
                manager(c).cancel(320+slot)
            } else {
                val next = nextReminderMillis(System.currentTimeMillis(), minute)
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, token)
            }
            prefs(c).edit().putInt("slot$slot",minute).apply()
        }
        fun restore(c: Context){
            for(slot in 0 until SLOT_COUNT){
                val minute=prefs(c).getInt("slot$slot",-1)
                if(minute>=0)configure(c,slot,minute)
            }
        }
    }
    override fun onReceive(c:Context,intent:Intent){
        if(intent.action!=ACTION){ restore(c);return }
        val slot=intent.getIntExtra("slot",-1)
        if(slot !in 0 until SLOT_COUNT)return
        val minute=prefs(c).getInt("slot$slot",-1)
        if(minute<0)return
        configure(c,slot,minute)
        if(!allowed(c))return
        val nm=manager(c)
        val open=PendingIntent.getActivity(c,slot,Intent(c,MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP),PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        val builder=if(Build.VERSION.SDK_INT>=26){
            nm.createNotificationChannel(NotificationChannel(CHANNEL,"Напоминания",NotificationManager.IMPORTANCE_DEFAULT))
            Notification.Builder(c,CHANNEL)
        }else{
            @Suppress("DEPRECATION")
            Notification.Builder(c)
        }
        val notification=builder.setSmallIcon(R.drawable.ic_reminder)
            .setContentTitle("Время для себя")
            .setContentText("Откройте приложение, когда будет удобно.")
            .setVisibility(Notification.VISIBILITY_PRIVATE).setAutoCancel(true).setContentIntent(open).build()
        try {nm.notify(320+slot,notification)} catch (_:SecurityException) {return}
    }
}
