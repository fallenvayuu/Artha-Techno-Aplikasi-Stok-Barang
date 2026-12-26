package com.cvartatechno.cv_artha_techno_stok

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Menjadwalkan ulang semua alarm tersimpan saat HP selesai restart,
 * aplikasi diperbarui, atau pengguna mengubah jam/zona waktu.
 */
class AlarmBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        SyncForegroundService.clearLegacyNotification(context)
        AlarmScheduler.rescheduleAll(context)
    }
}
