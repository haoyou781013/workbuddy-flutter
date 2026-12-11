package com.hy.wbflutter

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Flutter 侧的全部原生入口：启动/停止网关服务、查询状态。
 * 其余 UI 全在 Flutter 里，这里只做 MethodChannel 桥。
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "workbuddy/gateway")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        try {
                            val prefs = Prefs(this)
                            call.argument<Int>("port")?.let { prefs.setPort(it) }
                            call.argument<Boolean>("lan")?.let { prefs.setLan(it) }
                            call.argument<String>("password")?.let { prefs.setPanelPwd(it) }
                            val i = Intent(this, GatewayService::class.java)
                            i.action = GatewayService.ACTION_START
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                startForegroundService(i)
                            } else {
                                startService(i)
                            }
                            result.success(true)
                        } catch (t: Throwable) {
                            result.error("start_failed", t.message, null)
                        }
                    }

                    "stop" -> {
                        try {
                            val i = Intent(this, GatewayService::class.java)
                            i.action = GatewayService.ACTION_STOP
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                startForegroundService(i)
                            } else {
                                startService(i)
                            }
                            result.success(true)
                        } catch (t: Throwable) {
                            result.error("stop_failed", t.message, null)
                        }
                    }

                    "status" -> result.success(
                        mapOf(
                            "running" to PyRunner.isRunning(),
                            "starting" to PyRunner.isStarting(),
                            "phase" to PyRunner.phase(),
                            "error" to PyRunner.error(),
                            "port" to PyRunner.port(),
                            "lan" to PyRunner.lanMode(),
                            "baseUrl" to PyRunner.baseUrl(),
                            "manuallyStopped" to Prefs(this).manuallyStopped(),
                        )
                    )

                    else -> result.notImplemented()
                }
            }
    }
}
