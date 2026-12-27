package org.vdacompanion.vda_app

import android.app.Activity
import android.view.WindowManager
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
class PrivacyWindowTest {
    private fun secure(activity: Activity): Boolean =
        activity.window.attributes.flags and WindowManager.LayoutParams.FLAG_SECURE != 0

    @Test
    @Config(sdk = [32])
    fun olderAndroidTogglesSecureFlag() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        PrivacyWindow.apply(activity, true)
        assertEquals(true, secure(activity))
        PrivacyWindow.apply(activity, false)
        assertEquals(false, secure(activity))
    }

    @Test
    @Config(sdk = [35])
    fun newerAndroidKeepsScreenshotsAllowed() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        PrivacyWindow.apply(activity, true)
        assertEquals(false, secure(activity))
        PrivacyWindow.apply(activity, false)
        assertEquals(false, secure(activity))
    }
}