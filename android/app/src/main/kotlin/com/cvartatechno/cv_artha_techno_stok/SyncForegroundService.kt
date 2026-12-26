package com.cvartatechno.cv_artha_techno_stok

import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/**
 * Layanan pemantau lama sudah dinonaktifkan agar tidak lagi menampilkan
 * notifikasi permanen "CV Artha Techno • Pemantau Aktif".
 * Kelas ini tetap dipertahankan untuk membersihkan notifikasi lama ID 1001 secara aman.
 */
class SyncForegroundService : Service() {

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        clearLegacyNotification(applicationContext)
        stopSelf()
        return START_NOT_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        const val CHANNEL_ID = "artha_bg_monitor"
        const val NOTIFICATION_ID = 1001

        fun start(context: Context) {
            clearLegacyNotification(context)
        }

        fun stop(context: Context) {
            clearLegacyNotification(context)
            try {
                context.stopService(Intent(context, SyncForegroundService::class.java))
            } catch (_: Throwable) {
            }
        }

        fun clearLegacyNotification(context: Context) {
            try {
                val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                nm?.cancel(NOTIFICATION_ID)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    nm?.deleteNotificationChannel(CHANNEL_ID)
                }
            } catch (_: Throwable) {
            }
        }

        /**
         * Menyalakan layar sebentar (4 detik) jika layar sedang mati saat notifikasi/alarm masuk.
         */
        @Suppress("DEPRECATION")
        fun wakeScreenBriefly(context: Context) {
            try {
                val pm = context.getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return
                if (pm.isInteractive) return
                val wl = pm.newWakeLock(
                    PowerManager.SCREEN_BRIGHT_WAKE_LOCK or
                        PowerManager.ACQUIRE_CAUSES_WAKEUP or
                        PowerManager.ON_AFTER_RELEASE,
                    "ArthaTechno::AlertWakeScreen",
                )
                wl.setReferenceCounted(false)
                wl.acquire(4000L)
            } catch (_: Throwable) {
            }
        }
    }
}
