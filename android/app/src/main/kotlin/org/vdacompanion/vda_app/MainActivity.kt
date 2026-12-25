package org.vdacompanion.vda_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Build
import android.Manifest
import android.content.pm.PackageManager

class MainActivity : FlutterActivity(){
    private var pending: MethodChannel.Result? = null
    override fun configureFlutterEngine(engine:FlutterEngine){
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger,"opora/reminders").setMethodCallHandler { call,result ->
            when(call.method){
                "allow" -> {
                    if(Build.VERSION.SDK_INT>=33&&checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)!=PackageManager.PERMISSION_GRANTED){
                        if(pending!=null){result.success(false)}else{
                            pending=result
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS),703)
                        }
                    }else{result.success(DailyReminder.allowed(this))}
                }
                "set" -> try {
                    DailyReminder.configure(this,call.argument<Int>("slot")!!,call.argument<Int>("minute")!!)
                    result.success(true)
                }catch(e:Exception){result.error("schedule","Cannot schedule notification",null)}
                else -> result.notImplemented()
            }
        }
    }
    override fun onRequestPermissionsResult(code:Int,permissions:Array<out String>,results:IntArray){
        super.onRequestPermissionsResult(code,permissions,results)
        if(code==703){
            pending?.success(DailyReminder.allowed(this))
            pending=null
        }
    }
}
