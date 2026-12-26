package com.cvartatechno.cv_artha_techno_stok

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/**
 * Penjadwal alarm native berbasis AlarmManager.setAlarmClock().
 * Prioritas tertinggi di Android — tidak tertunda Doze Mode, tetap membunyikan
 * alarm suara & membuka pop-up layar penuh saat layar terkunci atau mati.
 */
object AlarmScheduler {

    private const val PREFS_NAME = "artha_native_alarm_prefs"
    private const val KEY_ALARMS_JSON = "saved_alarms_json"
    private const val KEY_DEFAULT_TONE_URI = "default_tone_uri"
    private const val KEY_DEFAULT_TONE_TITLE = "default_tone_title"

    const val ACTION_ALARM_FIRE = "com.cvartatechno.ACTION_ALARM_FIRE"
    const val ACTION_ALARM_DISMISS = "com.cvartatechno.ACTION_ALARM_DISMISS"
    const val ACTION_ALARM_SNOOZE = "com.cvartatechno.ACTION_ALARM_SNOOZE"

    const val EXTRA_ID = "alarm_id"
    const val EXTRA_TITLE = "alarm_title"
    const val EXTRA_BODY = "alarm_body"
    const val EXTRA_TRIGGER_MS = "alarm_trigger_ms"
    const val EXTRA_TONE_URI = "alarm_tone_uri"
    const val EXTRA_TONE_TITLE = "alarm_tone_title"
    const val EXTRA_VIBRATE = "alarm_vibrate"
    const val EXTRA_REPEAT_DAYS = "alarm_repeat_days"
    const val EXTRA_IS_SERVICE = "alarm_is_service"

    data class StoredAlarm(
        val id: Int,
        val title: String,
        val body: String,
        val triggerAtMs: Long,
        val toneUri: String,
        val toneTitle: String,
        val vibrate: Boolean,
        val repeatDays: List<Int>, // 1=Senin .. 7=Minggu
        val isServiceAlarm: Boolean,
    ) {
        fun toJson(): JSONObject = JSONObject().apply {
            put("id", id)
            put("title", title)
            put("body", body)
            put("triggerAtMs", triggerAtMs)
            put("toneUri", toneUri)
            put("toneTitle", toneTitle)
            put("vibrate", vibrate)
            put("isServiceAlarm", isServiceAlarm)
            put("repeatDays", JSONArray(repeatDays))
        }

        companion object {
            fun fromJson(obj: JSONObject): StoredAlarm {
                val days = mutableListOf<Int>()
                val arr = obj.optJSONArray("repeatDays")
                if (arr != null) {
                    for (i in 0 until arr.length()) {
                        days.add(arr.getInt(i))
                    }
                }
                return StoredAlarm(
                    id = obj.getInt("id"),
                    title = obj.optString("title", "Alarm Servis"),
                    body = obj.optString("body", ""),
                    triggerAtMs = obj.getLong("triggerAtMs"),
                    toneUri = obj.optString("toneUri", ""),
                    toneTitle = obj.optString("toneTitle", ""),
                    vibrate = obj.optBoolean("vibrate", true),
                    repeatDays = days,
                    isServiceAlarm = obj.optBoolean("isServiceAlarm", false),
                )
            }
        }
    }

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun setDefaultTone(context: Context, uri: String, title: String) {
        prefs(context).edit()
            .putString(KEY_DEFAULT_TONE_URI, uri)
            .putString(KEY_DEFAULT_TONE_TITLE, title)
            .apply()
    }

    fun getDefaultTone(context: Context): Map<String, String> {
        val p = prefs(context)
        return mapOf(
            "uri" to (p.getString(KEY_DEFAULT_TONE_URI, "") ?: ""),
            "title" to (p.getString(KEY_DEFAULT_TONE_TITLE, "") ?: "Alarm Default HP"),
        )
    }

    fun loadAll(context: Context): MutableList<StoredAlarm> {
        val raw = prefs(context).getString(KEY_ALARMS_JSON, "[]") ?: "[]"
        val list = mutableListOf<StoredAlarm>()
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                list.add(StoredAlarm.fromJson(arr.getJSONObject(i)))
            }
        } catch (_: Throwable) {
        }
        return list
    }

    private fun saveAll(context: Context, list: List<StoredAlarm>) {
        val arr = JSONArray()
        for (a in list) arr.put(a.toJson())
        prefs(context).edit().putString(KEY_ALARMS_JSON, arr.toString()).apply()
    }

    fun schedule(context: Context, alarm: StoredAlarm, persist: Boolean = true): Boolean {
        val now = System.currentTimeMillis()
        val effectiveTrigger = if (alarm.repeatDays.isNotEmpty() && alarm.triggerAtMs <= now) {
            val cal = Calendar.getInstance().apply { timeInMillis = alarm.triggerAtMs }
            computeNextRepeatMs(
                hour = cal.get(Calendar.HOUR_OF_DAY),
                minute = cal.get(Calendar.MINUTE),
                repeatDays = alarm.repeatDays,
                afterMs = now,
            )
        } else {
            alarm.triggerAtMs
        }

        if (effectiveTrigger <= now + 500L) {
            return false
        }

        val updated = alarm.copy(triggerAtMs = effectiveTrigger)
        if (persist) {
            val all = loadAll(context).filterNot { it.id == updated.id }.toMutableList()
            all.add(updated)
            saveAll(context, all)
        }

        val am = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return false
        val pendingIntent = buildReceiverIntent(context, updated)

        val showIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val showFlags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val showPending = PendingIntent.getActivity(context, updated.id, showIntent, showFlags)

        return try {
            val info = AlarmManager.AlarmClockInfo(updated.triggerAtMs, showPending)
            am.setAlarmClock(info, pendingIntent)
            true
        } catch (_: SecurityException) {
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    am.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        updated.triggerAtMs,
                        pendingIntent,
                    )
                } else {
                    am.setExact(AlarmManager.RTC_WAKEUP, updated.triggerAtMs, pendingIntent)
                }
                true
            } catch (_: Throwable) {
                false
            }
        } catch (_: Throwable) {
            false
        }
    }

    fun cancel(context: Context, id: Int) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = ACTION_ALARM_FIRE
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val pi = PendingIntent.getBroadcast(context, id, intent, flags)
        am?.cancel(pi)
        pi.cancel()

        val remaining = loadAll(context).filterNot { it.id == id }
        saveAll(context, remaining)
    }

    fun removeFromStorageOnly(context: Context, id: Int) {
        val remaining = loadAll(context).filterNot { it.id == id }
        saveAll(context, remaining)
    }

    fun cancelAllServiceAlarms(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val all = loadAll(context)
        val keep = mutableListOf<StoredAlarm>()
        for (a in all) {
            if (a.isServiceAlarm) {
                val intent = Intent(context, AlarmReceiver::class.java).apply {
                    action = ACTION_ALARM_FIRE
                }
                val pi = PendingIntent.getBroadcast(context, a.id, intent, flags)
                am?.cancel(pi)
                pi.cancel()
            } else {
                keep.add(a)
            }
        }
        saveAll(context, keep)
    }

    fun rescheduleAll(context: Context) {
        val now = System.currentTimeMillis()
        val all = loadAll(context)
        val updatedList = mutableListOf<StoredAlarm>()
        for (a in all) {
            if (a.repeatDays.isNotEmpty()) {
                val cal = Calendar.getInstance().apply { timeInMillis = a.triggerAtMs }
                val nextMs = if (a.triggerAtMs <= now) {
                    computeNextRepeatMs(
                        hour = cal.get(Calendar.HOUR_OF_DAY),
                        minute = cal.get(Calendar.MINUTE),
                        repeatDays = a.repeatDays,
                        afterMs = now,
                    )
                } else {
                    a.triggerAtMs
                }
                val item = a.copy(triggerAtMs = nextMs)
                if (schedule(context, item, persist = false)) {
                    updatedList.add(item)
                }
            } else if (a.triggerAtMs > now + 500L) {
                if (schedule(context, a, persist = false)) {
                    updatedList.add(a)
                }
            }
        }
        saveAll(context, updatedList)
    }

    fun computeNextRepeatMs(
        hour: Int,
        minute: Int,
        repeatDays: List<Int>,
        afterMs: Long,
    ): Long {
        val allowed = repeatDays.toSet()
        for (offset in 0..7) {
            val cal = Calendar.getInstance().apply {
                timeInMillis = afterMs
                add(Calendar.DAY_OF_YEAR, offset)
                set(Calendar.HOUR_OF_DAY, hour)
                set(Calendar.MINUTE, minute)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val isoDay = calendarDayToIso(cal.get(Calendar.DAY_OF_WEEK))
            if (allowed.contains(isoDay) && cal.timeInMillis > afterMs + 1000L) {
                return cal.timeInMillis
            }
        }
        return afterMs + 24L * 60L * 60L * 1000L
    }

    private fun calendarDayToIso(calDay: Int): Int {
        return when (calDay) {
            Calendar.MONDAY -> 1
            Calendar.TUESDAY -> 2
            Calendar.WEDNESDAY -> 3
            Calendar.THURSDAY -> 4
            Calendar.FRIDAY -> 5
            Calendar.SATURDAY -> 6
            Calendar.SUNDAY -> 7
            else -> 1
        }
    }

    private fun buildReceiverIntent(context: Context, alarm: StoredAlarm): PendingIntent {
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = ACTION_ALARM_FIRE
            putExtra(EXTRA_ID, alarm.id)
            putExtra(EXTRA_TITLE, alarm.title)
            putExtra(EXTRA_BODY, alarm.body)
            putExtra(EXTRA_TRIGGER_MS, alarm.triggerAtMs)
            putExtra(EXTRA_TONE_URI, alarm.toneUri)
            putExtra(EXTRA_TONE_TITLE, alarm.toneTitle)
            putExtra(EXTRA_VIBRATE, alarm.vibrate)
            putExtra(EXTRA_REPEAT_DAYS, alarm.repeatDays.toIntArray())
            putExtra(EXTRA_IS_SERVICE, alarm.isServiceAlarm)
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        return PendingIntent.getBroadcast(context, alarm.id, intent, flags)
    }

    fun canScheduleExactAlarms(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        val am = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return false
        return am.canScheduleExactAlarms()
    }
}
