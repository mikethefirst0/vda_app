package org.vdacompanion.vda_app

import android.annotation.TargetApi
import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.hardware.fingerprint.FingerprintManager
import android.os.Build
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import java.util.concurrent.Executor
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Fingerprint/face confirmation for unlocking the app UI on Android 9+.
 *
 * Like the app password, this only gates the interface: the vault key stays
 * in secure storage and the encryption format is unchanged.
 */
object BiometricAuth {
    const val OK = "ok"
    const val CANCELLED = "cancelled"
    const val ERROR = "error"

    // Platform BiometricPrompt error codes, stable since API 28.
    private const val ERROR_CANCELED = 5
    private const val ERROR_USER_CANCELED = 10
    private const val ERROR_NEGATIVE_BUTTON = 13

    /** Maps a BiometricPrompt error code to a channel outcome. */
    fun outcomeForError(code: Int): String = when (code) {
        ERROR_CANCELED, ERROR_USER_CANCELED, ERROR_NEGATIVE_BUTTON -> CANCELLED
        else -> ERROR
    }

    /** True when biometrics are supported and at least one is enrolled. */
    fun available(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < 28) return false
        return availableApi28(context)
    }

    @TargetApi(28)
    private fun availableApi28(context: Context): Boolean {
        val keyguard =
            context.getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
                ?: return false
        if (!keyguard.isDeviceSecure) return false
        if (Build.VERSION.SDK_INT >= 29) return availableApi29(context)
        @Suppress("DEPRECATION")
        val fingerprints =
            context.getSystemService(Context.FINGERPRINT_SERVICE) as? FingerprintManager
                ?: return false
        @Suppress("DEPRECATION")
        return fingerprints.isHardwareDetected && fingerprints.hasEnrolledFingerprints()
    }

    @TargetApi(29)
    private fun availableApi29(context: Context): Boolean {
        val manager = context.getSystemService(BiometricManager::class.java)
            ?: return false
        return manager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) ==
            BiometricManager.BIOMETRIC_SUCCESS
    }

    /** Shows the system prompt; [onResult] is called once on the main thread. */
    fun authenticate(activity: Activity, onResult: (String) -> Unit) {
        if (Build.VERSION.SDK_INT < 28 || !available(activity)) {
            onResult(ERROR)
            return
        }
        authenticateApi28(activity, onResult)
    }

    @TargetApi(28)
    private fun authenticateApi28(activity: Activity, onResult: (String) -> Unit) {
        val main = Handler(Looper.getMainLooper())
        val executor = Executor { command -> main.post(command) }
        val finished = AtomicBoolean(false)
        val finish: (String) -> Unit = { outcome ->
            if (finished.compareAndSet(false, true)) onResult(outcome)
        }
        val callback = object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(
                result: BiometricPrompt.AuthenticationResult?
            ) {
                finish(OK)
            }

            override fun onAuthenticationError(errorCode: Int, errString: CharSequence?) {
                finish(outcomeForError(errorCode))
            }

            override fun onAuthenticationFailed() {
                // The prompt stays open: the person can try again or cancel.
            }
        }
        try {
            val prompt = BiometricPrompt.Builder(activity)
                .setTitle("Вход в «Мою опору»")
                .setNegativeButton("Ввести пароль", executor) { _, _ ->
                    finish(CANCELLED)
                }
                .build()
            prompt.authenticate(CancellationSignal(), executor, callback)
        } catch (_: Exception) {
            finish(ERROR)
        }
    }
}
