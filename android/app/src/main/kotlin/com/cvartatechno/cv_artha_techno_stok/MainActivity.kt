package com.cvartatechno.cv_artha_techno_stok

import android.annotation.SuppressLint
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val channelName = "com.cvartatechno/bg_service"

    private var pendingAudioResult: MethodChannel.Result? = null
    private var pendingRingtoneResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Bersihkan notifikasi lama "Pemantau Aktif" segera saat aplikasi dibuka.
        SyncForegroundService.clearLegacyNotification(applicationContext)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "startService", "stopService" -> {
                    SyncForegroundService.stop(applicationContext)
                    result.success(true)
                }

                "wakeScreen" -> {
                    SyncForegroundService.wakeScreenBriefly(applicationContext)
                    result.success(true)
                }

                "isIgnoringBatteryOptimizations" -> {
                    result.success(isIgnoringBatteryOptimizations())
                }

                "requestIgnoreBatteryOptimizations" -> {
                    requestIgnoreBatteryOptimizations()
                    result.success(true)
                }

                "openWhatsApp" -> {
                    val phone = call.argument<String>("phone") ?: ""
                    val message = call.argument<String>("message") ?: ""
                    result.success(openWhatsApp(phone, message))
                }

                "getDeviceInfo" -> {
                    result.success(ToneHelper.getDeviceInfo())
                }

                "listDeviceAlarmTones" -> {
                    result.success(ToneHelper.listBuiltInTones(applicationContext))
                }

                "pickAudioFromStorage" -> {
                    launchAudioDocumentPicker(result)
                }

                "openSystemRingtonePicker" -> {
                    val currentUri = call.argument<String>("currentUri") ?: ""
                    launchSystemRingtonePicker(currentUri, result)
                }

                "previewTone" -> {
                    val uri = call.argument<String>("uri") ?: ""
                    result.success(ToneHelper.previewTone(applicationContext, uri))
                }

                "stopPreview" -> {
                    ToneHelper.stopPreview()
                    result.success(true)
                }

                "setDefaultAlarmTone" -> {
                    val uri = call.argument<String>("uri") ?: ""
                    val title = call.argument<String>("title") ?: "Alarm Default HP"
                    AlarmScheduler.setDefaultTone(applicationContext, uri, title)
                    result.success(true)
                }

                "getDefaultAlarmTone" -> {
                    result.success(AlarmScheduler.getDefaultTone(applicationContext))
                }

                "scheduleNativeAlarm" -> {
                    val id = call.argument<Int>("id") ?: 1
                    val title = call.argument<String>("title") ?: "Alarm Servis"
                    val body = call.argument<String>("body") ?: ""
                    val triggerAtMs = (call.argument<Number>("triggerAtMs"))?.toLong() ?: 0L
                    val toneUri = call.argument<String>("toneUri") ?: ""
                    val toneTitle = call.argument<String>("toneTitle") ?: ""
                    val vibrate = call.argument<Boolean>("vibrate") ?: true
                    val repeatDays = call.argument<List<Int>>("repeatDays") ?: emptyList()
                    val isServiceAlarm = call.argument<Boolean>("isServiceAlarm") ?: false

                    val alarm = AlarmScheduler.StoredAlarm(
                        id = id,
                        title = title,
                        body = body,
                        triggerAtMs = triggerAtMs,
                        toneUri = toneUri,
                        toneTitle = toneTitle,
                        vibrate = vibrate,
                        repeatDays = repeatDays,
                        isServiceAlarm = isServiceAlarm,
                    )
                    result.success(AlarmScheduler.schedule(applicationContext, alarm))
                }

                "cancelNativeAlarm" -> {
                    val id = call.argument<Int>("id") ?: 1
                    AlarmScheduler.cancel(applicationContext, id)
                    result.success(true)
                }

                "cancelAllServiceNativeAlarms" -> {
                    AlarmScheduler.cancelAllServiceAlarms(applicationContext)
                    result.success(true)
                }

                "canScheduleExactAlarms" -> {
                    result.success(AlarmScheduler.canScheduleExactAlarms(applicationContext))
                }

                "openExactAlarmSettings" -> {
                    openExactAlarmSettings()
                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        ToneHelper.stopPreview()
        super.onDestroy()
    }

    private fun launchAudioDocumentPicker(result: MethodChannel.Result) {
        if (pendingAudioResult != null) {
            pendingAudioResult?.success(null)
            pendingAudioResult = null
        }
        pendingAudioResult = result
        try {
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "audio/*"
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
            }
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQ_PICK_AUDIO)
        } catch (_: Throwable) {
            pendingAudioResult = null
            result.success(null)
        }
    }

    private fun launchSystemRingtonePicker(currentUri: String, result: MethodChannel.Result) {
        if (pendingRingtoneResult != null) {
            pendingRingtoneResult?.success(null)
            pendingRingtoneResult = null
        }
        pendingRingtoneResult = result
        try {
            val existing = if (currentUri.isNotBlank()) {
                Uri.parse(currentUri)
            } else {
                RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            }
            val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
                putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM)
                putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, "Pilih Nada Alarm Bawaan HP")
                putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
                putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
                if (existing != null) {
                    putExtra(RingtoneManager.EXTRA_RINGTONE_EXISTING_URI, existing)
                }
            }
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQ_PICK_RINGTONE)
        } catch (_: Throwable) {
            pendingRingtoneResult = null
            result.success(null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == REQ_PICK_AUDIO) {
            val res = pendingAudioResult
            pendingAudioResult = null
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                res?.success(null)
                return
            }
            val uri = data.data!!
            try {
                contentResolver.takePersistableUriPermission(
                    uri,
                    Intent.FLAG_GRANT_READ_URI_PERMISSION,
                )
            } catch (_: Throwable) {
            }
            val title = ToneHelper.resolveDisplayTitle(applicationContext, uri)
            res?.success(mapOf("uri" to uri.toString(), "title" to title))
            return
        }

        if (requestCode == REQ_PICK_RINGTONE) {
            val res = pendingRingtoneResult
            pendingRingtoneResult = null
            if (resultCode != Activity.RESULT_OK || data == null) {
                res?.success(null)
                return
            }
            val uri: Uri? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
            }
            if (uri == null) {
                res?.success(null)
                return
            }
            val title = ToneHelper.resolveDisplayTitle(applicationContext, uri)
            res?.success(mapOf("uri" to uri.toString(), "title" to title))
        }
    }

    private fun openExactAlarmSettings() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        try {
            val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                data = Uri.parse("package:$packageName")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
        } catch (_: Throwable) {
        }
    }

    private fun openWhatsApp(phone: String, message: String): Boolean {
        return try {
            val encoded = Uri.encode(message)
            val uri = Uri.parse("https://wa.me/$phone?text=$encoded")
            val intent = Intent(Intent.ACTION_VIEW, uri).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            true
        } catch (_: Throwable) {
            false
        }
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return true
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    @SuppressLint("BatteryLife")
    private fun requestIgnoreBatteryOptimizations() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        if (isIgnoringBatteryOptimizations()) return
        try {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                data = Uri.parse("package:$packageName")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
        } catch (_: Throwable) {
            try {
                val fallback = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(fallback)
            } catch (_: Throwable) {
            }
        }
    }

    companion object {
        private const val REQ_PICK_AUDIO = 9401
        private const val REQ_PICK_RINGTONE = 9402
    }
}
