package org.vdacompanion.vda_app

import android.app.Activity
import android.app.Application
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class BiometricAuthTest {
    private lateinit var app: Application

    @Before
    fun setUp() {
        app = RuntimeEnvironment.getApplication()
    }

    @Test
    fun userCancellationsMapToCancelled() {
        assertEquals(BiometricAuth.CANCELLED, BiometricAuth.outcomeForError(5))
        assertEquals(BiometricAuth.CANCELLED, BiometricAuth.outcomeForError(10))
        assertEquals(BiometricAuth.CANCELLED, BiometricAuth.outcomeForError(13))
    }

    @Test
    fun otherErrorsMapToError() {
        assertEquals(BiometricAuth.ERROR, BiometricAuth.outcomeForError(1))
        assertEquals(BiometricAuth.ERROR, BiometricAuth.outcomeForError(7))
        assertEquals(BiometricAuth.ERROR, BiometricAuth.outcomeForError(9))
        assertEquals(BiometricAuth.ERROR, BiometricAuth.outcomeForError(11))
    }

    @Test
    fun unavailableWithoutSecureLockScreenOrEnrolledBiometrics() {
        // Robolectric's default device has neither a secure keyguard nor prints.
        assertFalse(BiometricAuth.available(app))
    }

    @Test
    fun authenticateReportsErrorWhenUnavailable() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        var outcome: String? = null
        BiometricAuth.authenticate(activity) { outcome = it }
        assertEquals(BiometricAuth.ERROR, outcome)
    }
}
