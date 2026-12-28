package org.vdacompanion.vda_app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var timerPending: MethodChannel.Result? = null
    private var bioPending: MethodChannel.Result? = null
    private var meetingPending: MethodChannel.Result? = null
    private var timerChannel: MethodChannel? = null
    private var timerOverlay: TimerOverlay? = null
    private var shortcutChannel: MethodChannel? = null
    private var pendingAction: String? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        pendingAction = shortcutAction(intent)
        shortcutChannel = MethodChannel(engine.dartExecutor.binaryMessenger, "opora/shortcuts").also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(pendingAction)
                    pendingAction = null
                } else {
                    result.notImplemented()
                }
            }
        }
        val updates = MethodChannel(engine.dartExecutor.binaryMessenger, "opora/update")
        UpdateInstaller.listener = { code, message ->
            runOnUiThread { updates.invokeMethod("status", mapOf("code" to code, "message" to message)) }
        }
        updates.setMethodCallHandler { call, result ->
            when (call.method) {
                "abis" -> result.success(UpdateInstaller.abis())
                "canInstall" -> result.success(UpdateInstaller.canInstall(this))
                "allowInstall" -> {
                    startActivity(UpdateInstaller.allowIntent(this))
                    result.success(null)
                }
                "install" -> {
                    val path = call.arguments as? String
                    if (path == null) {
                        result.error("args", "path required", null)
                    } else {
                        Thread {
                            try {
                                UpdateInstaller.install(this, java.io.File(path))
                                runOnUiThread { result.success(null) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("install", e.message, null) }
                            }
                        }.start()
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "opora/privacy")
            .setMethodCallHandler { call, result ->
                if (call.method == "hidePreview") {
                    PrivacyWindow.apply(this, call.arguments == true)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(engine.dartExecutor.binaryMessenger, "opora/reminders")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "allow" -> {
                        if (Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                        ) {
                            if (pending != null) {
                                result.success(false)
                            } else {
                                pending = result
                                requestPermissions(
                                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                    703
                                )
                            }
                        } else {
                            result.success(DailyReminder.allowed(this))
                        }
                    }
                    "set" -> try {
                        DailyReminder.configure(
                            this,
                            call.argument<Int>("slot")!!,
                            call.argument<Int>("minute")!!
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("schedule", "Cannot schedule notification", null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(engine.dartExecutor.binaryMessenger, "opora/meetings")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "available" -> result.success(true)
                    "allow" -> {
                        if (Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                        ) {
                            if (meetingPending != null) {
                                result.success(false)
                            } else {
                                meetingPending = result
                                requestPermissions(
                                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                    705
                                )
                            }
                        } else {
                            result.success(MeetingReminder.allowed(this))
                        }
                    }
                    "set" -> try {
                        MeetingReminder.configure(
                            this,
                            call.argument<String>("id")!!,
                            call.argument<Int>("day")!!,
                            call.argument<Int>("minute")!!,
                            call.argument<Int>("lead")!!,
                            call.argument<String>("title") ?: ""
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("schedule", "Cannot schedule meeting reminder", null)
                    }
                    "cancel" -> try {
                        val id = call.argument<String>("id")
                        if (id != null) MeetingReminder.cancel(this, id)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("schedule", "Cannot cancel meeting reminder", null)
                    }
                    "cancelAll" -> try {
                        MeetingReminder.cancelAll(this)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("schedule", "Cannot cancel meeting reminders", null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(engine.dartExecutor.binaryMessenger, "opora/biometrics")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "available" -> result.success(BiometricAuth.available(this))
                    "authenticate" -> {
                        if (bioPending != null) {
                            result.success(BiometricAuth.ERROR)
                        } else {
                            bioPending = result
                            BiometricAuth.authenticate(this) { outcome ->
                                val pending = bioPending
                                bioPending = null
                                pending?.success(outcome)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        timerOverlay?.hide()
        val overlay = TimerOverlay(
            applicationContext,
            object : TimerOverlay.Events {
                override fun onTap() {
                    runOnUiThread { timerChannel?.invokeMethod("overlayTap", null) }
                }

                override fun onDoubleTap() {
                    runOnUiThread { timerChannel?.invokeMethod("overlayDoubleTap", null) }
                }

                override fun onLongPress() {
                    openTimerApp()
                }
            }
        )
        timerOverlay = overlay
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, "opora/timer")
        timerChannel = channel
        channel.setMethodCallHandler { call, result ->
            val args = call.arguments as? Map<*, *>
            when (call.method) {
                "overlayAllowed" -> result.success(overlay.allowed())
                "requestOverlay" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= 23 && !Settings.canDrawOverlays(this)) {
                            startActivity(
                                Intent(
                                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                    Uri.parse("package:$packageName")
                                )
                            )
                        }
                    } catch (_: Exception) {
                    }
                    result.success(true)
                }
                "notifyAllowed" -> {
                    if (Build.VERSION.SDK_INT >= 33 &&
                        checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                    ) {
                        if (timerPending != null) {
                            result.success(false)
                        } else {
                            timerPending = result
                            requestPermissions(
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                704
                            )
                        }
                    } else {
                        result.success(TimerNotifier.allowed(this))
                    }
                }
                "timerOverlayShow" -> {
                    overlay.show(
                        longArg(args, "remainingMs"),
                        longArg(args, "totalMs"),
                        args?.get("running") == true,
                        intArg(args, "speaker")
                    )
                    result.success(true)
                }
                "timerOverlayUpdate" -> {
                    overlay.update(
                        longArg(args, "remainingMs"),
                        longArg(args, "totalMs"),
                        args?.get("running") == true,
                        intArg(args, "speaker")
                    )
                    result.success(true)
                }
                "timerOverlayHide" -> {
                    overlay.hide()
                    result.success(true)
                }
                "timerNotify" -> {
                    TimerNotifier.show(
                        this,
                        longArg(args, "remainingMs"),
                        longArg(args, "totalMs"),
                        args?.get("running") == true,
                        intArg(args, "speaker")
                    )
                    result.success(true)
                }
                "timerNotifyFinish" -> {
                    TimerNotifier.finish(this, intArg(args, "speaker"))
                    result.success(true)
                }
                "timerNotifyClear" -> {
                    TimerNotifier.clear(this)
                    result.success(true)
                }
                "timerForegroundStart" -> {
                    val started = TimerForegroundService.start(
                        this,
                        longArg(args, "remainingMs"),
                        longArg(args, "totalMs"),
                        intArg(args, "speaker")
                    )
                    result.success(started)
                }
                "timerForegroundUpdate" -> {
                    TimerForegroundService.update(
                        this,
                        longArg(args, "remainingMs"),
                        longArg(args, "totalMs"),
                        intArg(args, "speaker")
                    )
                    result.success(true)
                }
                "timerForegroundStop" -> {
                    TimerForegroundService.stop(this)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun longArg(args: Map<*, *>?, key: String): Long =
        (args?.get(key) as? Number)?.toLong() ?: 0L

    private fun intArg(args: Map<*, *>?, key: String): Int =
        (args?.get(key) as? Number)?.toInt() ?: 1

    private fun openTimerApp() {
        try {
            val intent = Intent(this, MainActivity::class.java).addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
            )
            startActivity(intent)
        } catch (_: Exception) {
        }
    }

    private fun shortcutAction(intent: Intent?): String? =
        intent?.getStringExtra("opora_action")?.takeIf { it in setOf("crisis", "timer", "quiet") }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val action = shortcutAction(intent) ?: return
        setIntent(intent)
        shortcutChannel?.invokeMethod("action", action)
    }

    override fun onRequestPermissionsResult(
        code: Int,
        permissions: Array<out String>,
        results: IntArray
    ) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code == 703) {
            pending?.success(DailyReminder.allowed(this))
            pending = null
        }
        if (code == 704) {
            timerPending?.success(TimerNotifier.allowed(this))
            timerPending = null
        }
        if (code == 705) {
            meetingPending?.success(MeetingReminder.allowed(this))
            meetingPending = null
        }
    }

    override fun onDestroy() {
        if (isFinishing) {
            timerOverlay?.hide()
            TimerNotifier.clear(this)
            TimerForegroundService.stop(this)
        }
        super.onDestroy()
    }
}
