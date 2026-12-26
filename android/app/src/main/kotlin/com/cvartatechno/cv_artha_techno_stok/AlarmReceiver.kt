package com.cvartatechno.cv_artha_techno_stok

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

/**
 * Receiver eksekusi alarm tepat waktu, tombol Matikan, dan Tunda 10 Menit.
 */
class AlarmReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            AlarmScheduler.ACTION_ALARM_DISMISS -> {
                AlarmRingService.stop(context)
                return
            }

            AlarmScheduler.ACTION_ALARM_SNOOZE -> {
                AlarmRingService.stop(context)
                val id = intent.getIntExtra(AlarmScheduler.EXTRA_ID, 1)
                val title = intent.getStringExtra(AlarmScheduler.EXTRA_TITLE) ?: "Alarm CV Artha Techno"
                val body = intent.getStringExtra(AlarmScheduler.EXTRA_BODY) ?: ""
                val toneUri = intent.getStringExtra(AlarmScheduler.EXTRA_TONE_URI) ?: ""
                val toneTitle = intent.getStringExtra(AlarmScheduler.EXTRA_TONE_TITLE) ?: ""
                val vibrate = intent.getBooleanExtra(AlarmScheduler.EXTRA_VIBRATE, true)

                val snoozeTrigger = System.currentTimeMillis() + 10L * 60L * 1000L
                val snoozeAlarm = AlarmScheduler.StoredAlarm(
                    id = 500000 + (id % 100000),
                    title = "$title (Tunda 10 mnt)",
                    body = body,
                    triggerAtMs = snoozeTrigger,
                    toneUri = toneUri,
                    toneTitle = toneTitle,
                    vibrate = vibrate,
                    repeatDays = emptyList(),
                    isServiceAlarm = false,
                )
                AlarmScheduler.schedule(context, snoozeAlarm, persist = true)
                return
            }

            else -> {
                SyncForegroundService.wakeScreenBriefly(context)

                val id = intent.getIntExtra(AlarmScheduler.EXTRA_ID, 1)
                val title = intent.getStringExtra(AlarmScheduler.EXTRA_TITLE) ?: "Alarm CV Artha Techno"
                val body = intent.getStringExtra(AlarmScheduler.EXTRA_BODY) ?: "Waktunya cek jadwal servis!"
                val triggerMs = intent.getLongExtra(AlarmScheduler.EXTRA_TRIGGER_MS, System.currentTimeMillis())
                val toneUri = intent.getStringExtra(AlarmScheduler.EXTRA_TONE_URI) ?: ""
                val toneTitle = intent.getStringExtra(AlarmScheduler.EXTRA_TONE_TITLE) ?: ""
                val vibrate = intent.getBooleanExtra(AlarmScheduler.EXTRA_VIBRATE, true)
                val repeatArr = intent.getIntArrayExtra(AlarmScheduler.EXTRA_REPEAT_DAYS) ?: intArrayOf()
                val isService = intent.getBooleanExtra(AlarmScheduler.EXTRA_IS_SERVICE, false)

                // Jadwalkan ulang jika alarm berulang; kalau sekali jalan hapus dari daftar aktif.
                if (repeatArr.isNotEmpty()) {
                    val cal = Calendar.getInstance().apply { timeInMillis = triggerMs }
                    val nextMs = AlarmScheduler.computeNextRepeatMs(
                        hour = cal.get(Calendar.HOUR_OF_DAY),
                        minute = cal.get(Calendar.MINUTE),
                        repeatDays = repeatArr.toList(),
                        afterMs = System.currentTimeMillis(),
                    )
                    AlarmScheduler.schedule(
                        context,
                        AlarmScheduler.StoredAlarm(
                            id = id,
                            title = title,
                            body = body,
                            triggerAtMs = nextMs,
                            toneUri = toneUri,
                            toneTitle = toneTitle,
                            vibrate = vibrate,
                            repeatDays = repeatArr.toList(),
                            isServiceAlarm = isService,
                        ),
                        persist = true,
                    )
                } else {
                    AlarmScheduler.removeFromStorageOnly(context, id)
                }

                val serviceIntent = Intent(context, AlarmRingService::class.java).apply {
                    putExtra(AlarmScheduler.EXTRA_ID, id)
                    putExtra(AlarmScheduler.EXTRA_TITLE, title)
                    putExtra(AlarmScheduler.EXTRA_BODY, body)
                    putExtra(AlarmScheduler.EXTRA_TRIGGER_MS, triggerMs)
                    putExtra(AlarmScheduler.EXTRA_TONE_URI, toneUri)
                    putExtra(AlarmScheduler.EXTRA_TONE_TITLE, toneTitle)
                    putExtra(AlarmScheduler.EXTRA_VIBRATE, vibrate)
                }
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        context.startForegroundService(serviceIntent)
                    } else {
                        context.startService(serviceIntent)
                    }
                } catch (_: Throwable) {
                }
            }
        }
    }
}
