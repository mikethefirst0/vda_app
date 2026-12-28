package org.vdacompanion.vda_app

import android.app.Activity
import android.os.Build
import android.view.WindowManager

/** Hides the app content from the recent apps screen. */
object PrivacyWindow {
    fun apply(activity: Activity, hidden: Boolean) {
        if (Build.VERSION.SDK_INT >= 33) {
            // Keeps the user's own screenshots working.
            activity.setRecentsScreenshotEnabled(!hidden)
        } else if (hidden) {
            activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}