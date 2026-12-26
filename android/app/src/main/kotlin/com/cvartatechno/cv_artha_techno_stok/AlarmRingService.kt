package com.cvartatechno.cv_artha_techno_stok

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.core.app.NotificationCompat

/**
 * Service pemutar suara & getar alarm — HANYA aktif selama alarm berbunyi.
 * Tidak pernah menampilkan notifikasi "sedang memantau" permanen.
 */
class AlarmRingService : Service() {

    private var mediaPlayer: MediaPlayer? = null
    private var vibrator: Vibrator? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private val handler = Handler(Looper.getMainLooper())
    private val autoStopRunnable = Runnable { stopAlarmAndSelf() }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopAlarmAndSelf()
            return START_NOT_STICKY
        }

        val id = intent?.getIntExtra(AlarmScheduler.EXTRA_ID, 1) ?: 1
        val title = intent?.getStringExtra(AlarmScheduler.EXTRA_TITLE) ?: "Alarm CV Artha Techno"
        val body = intent?.getStringExtra(AlarmScheduler.EXTRA_BODY) ?: "Waktunya cek jadwal servis!"
        val triggerMs = intent?.getLongExtra(AlarmScheduler.EXTRA_TRIGGER_MS, System.currentTimeMillis())
            ?: System.currentTimeMillis()
        val toneUri = intent?.getStringExtra(AlarmScheduler.EXTRA_TONE_URI) ?: ""
        val toneTitle = intent?.getStringExtra(AlarmScheduler.EXTRA_TONE_TITLE) ?: ""
        val vibrate = intent?.getBooleanExtra(AlarmScheduler.EXTRA_VIBRATE, true) ?: true

        ensureSilentAlarmChannel()
        acquireWakeLock()

        val notification = buildRingingNotification(
            id = id,
            title = title,
            body = body,
            triggerMs = triggerMs,
            toneUri = toneUri,
            toneTitle = toneTitle,
            vibrate = vibrate,
        )

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    RING_NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
                )
            } else {
                startForeground(RING_NOTIFICATION_ID, notification)
            }
        } catch (_: Throwable) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            nm?.notify(RING_NOTIFICATION_ID, notification)
        }

        playLoopingTone(toneUri)
        if (vibrate) startVibration()

        // Buka pop-up layar penuh (langsung menimpa layar kunci bila HP sedang terkunci/mati).
        try {
            val alertIntent = buildAlertActivityIntent(
                id = id,
                title = title,
                body = body,
                triggerMs = triggerMs,
                toneUri = toneUri,
                toneTitle = toneTitle,
                vibrate = vibrate,
            )
            startActivity(alertIntent)
        } catch (_: Throwable) {
        }

        // Pengaman baterai: otomatis senyap jika dibiarkan 90 detik tanpa respon.
        handler.removeCallbacks(autoStopRunnable)
        handler.postDelayed(autoStopRunnable, 90_000L)

        return START_NOT_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacks(autoStopRunnable)
        stopAudioAndVibration()
        releaseWakeLock()
        super.onDestroy()
    }

    private fun stopAlarmAndSelf() {
        handler.removeCallbacks(autoStopRunnable)
        stopAudioAndVibration()
        releaseWakeLock()
        sendBroadcast(Intent(ACTION_CLOSE_ALERT_UI).setPackage(packageName))
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        nm?.cancel(RING_NOTIFICATION_ID)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    private fun ensureSilentAlarmChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Alarm Berbunyi (Layar Penuh)",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Menampilkan pop-up alarm penuh di layar kunci saat jadwal tiba."
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            setBypassDnd(true)
            setSound(null, null) // Suara diputar langsung oleh MediaPlayer USAGE_ALARM agar tidak ganda.
            enableVibration(false)
            enableLights(true)
            lightColor = 0xFF22C3E6.toInt()
        }
        nm.createNotificationChannel(channel)
    }

    private fun buildAlertActivityIntent(
        id: Int,
        title: String,
        body: String,
        triggerMs: Long,
        toneUri: String,
        toneTitle: String,
        vibrate: Boolean,
    ): Intent {
        return Intent(this, AlarmAlertActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(AlarmScheduler.EXTRA_ID, id)
            putExtra(AlarmScheduler.EXTRA_TITLE, title)
            putExtra(AlarmScheduler.EXTRA_BODY, body)
            putExtra(AlarmScheduler.EXTRA_TRIGGER_MS, triggerMs)
            putExtra(AlarmScheduler.EXTRA_TONE_URI, toneUri)
            putExtra(AlarmScheduler.EXTRA_TONE_TITLE, toneTitle)
            putExtra(AlarmScheduler.EXTRA_VIBRATE, vibrate)
        }
    }

    private fun buildRingingNotification(
        id: Int,
        title: String,
        body: String,
        triggerMs: Long,
        toneUri: String,
        toneTitle: String,
        vibrate: Boolean,
    ): Notification {
        val piFlags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

        val fullScreenPending = PendingIntent.getActivity(
            this,
            id,
            buildAlertActivityIntent(id, title, body, triggerMs, toneUri, toneTitle, vibrate),
            piFlags,
        )

        val dismissIntent = Intent(this, AlarmReceiver::class.java).apply {
            action = AlarmScheduler.ACTION_ALARM_DISMISS
            putExtra(AlarmScheduler.EXTRA_ID, id)
        }
        val dismissPending = PendingIntent.getBroadcast(this, id + 100000, dismissIntent, piFlags)

        val snoozeIntent = Intent(this, AlarmReceiver::class.java).apply {
            action = AlarmScheduler.ACTION_ALARM_SNOOZE
            putExtra(AlarmScheduler.EXTRA_ID, id)
            putExtra(AlarmScheduler.EXTRA_TITLE, title)
            putExtra(AlarmScheduler.EXTRA_BODY, body)
            putExtra(AlarmScheduler.EXTRA_TONE_URI, toneUri)
            putExtra(AlarmScheduler.EXTRA_TONE_TITLE, toneTitle)
            putExtra(AlarmScheduler.EXTRA_VIBRATE, vibrate)
        }
        val snoozePending = PendingIntent.getBroadcast(this, id + 200000, snoozeIntent, piFlags)

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_notification)
            .setColor(0xFF1098DB.toInt())
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setContentIntent(fullScreenPending)
            .setFullScreenIntent(fullScreenPending, true)
            .addAction(0, "Tunda 10 Mnt", snoozePending)
            .addAction(0, "Matikan", dismissPending)
            .build()
    }

    private fun playLoopingTone(toneUri: String) {
        stopAudioAndVibration()
        val candidates = mutableListOf<Uri>()
        if (toneUri.isNotBlank()) {
            try {
                candidates.add(Uri.parse(toneUri))
            } catch (_: Throwable) {
            }
        }
        val savedDefault = AlarmScheduler.getDefaultTone(this)["uri"] ?: ""
        if (savedDefault.isNotBlank()) {
            try {
                candidates.add(Uri.parse(savedDefault))
            } catch (_: Throwable) {
            }
        }
        RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)?.let(candidates::add)
        RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)?.let(candidates::add)
        RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)?.let(candidates::add)

        for (uri in candidates) {
            try {
                val player = MediaPlayer().apply {
                    setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ALARM)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build(),
                    )
                    setDataSource(applicationContext, uri)
                    isLooping = true
                    prepare()
                    start()
                }
                mediaPlayer = player
                return
            } catch (_: Throwable) {
            }
        }
    }

    private fun startVibration() {
        try {
            val vib = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val vm = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
                vm?.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
            } ?: return
            vibrator = vib

            val pattern = longArrayOf(0L, 600L, 300L, 600L, 300L)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                val attrs = VibrationAttributes.Builder()
                    .setUsage(VibrationAttributes.USAGE_ALARM)
                    .build()
                vib.vibrate(VibrationEffect.createWaveform(pattern, 0), attrs)
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vib.vibrate(VibrationEffect.createWaveform(pattern, 0))
            } else {
                @Suppress("DEPRECATION")
                vib.vibrate(pattern, 0)
            }
        } catch (_: Throwable) {
        }
    }

    private fun stopAudioAndVibration() {
        try {
            mediaPlayer?.let {
                if (it.isPlaying) it.stop()
                it.reset()
                it.release()
            }
        } catch (_: Throwable) {
        } finally {
            mediaPlayer = null
        }

        try {
            vibrator?.cancel()
        } catch (_: Throwable) {
        } finally {
            vibrator = null
        }
    }

    @Suppress("DEPRECATION")
    private fun acquireWakeLock() {
        try {
            val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return
            if (wakeLock?.isHeld == true) return
            wakeLock = pm.newWakeLock(
                PowerManager.SCREEN_BRIGHT_WAKE_LOCK or
                    PowerManager.ACQUIRE_CAUSES_WAKEUP or
                    PowerManager.ON_AFTER_RELEASE,
                "ArthaTechno::AlarmRingingWakeLock",
            ).apply {
                setReferenceCounted(false)
                acquire(95_000L)
            }
        } catch (_: Throwable) {
        }
    }

    private fun releaseWakeLock() {
        try {
            if (wakeLock?.isHeld == true) wakeLock?.release()
        } catch (_: Throwable) {
        } finally {
            wakeLock = null
        }
    }

    companion object {
        const val CHANNEL_ID = "artha_native_alarm_v4"
        const val RING_NOTIFICATION_ID = 44001
        const val ACTION_STOP = "com.cvartatechno.ACTION_ALARM_RING_STOP"
        const val ACTION_CLOSE_ALERT_UI = "com.cvartatechno.ACTION_CLOSE_ALERT_UI"

        fun stop(context: Context) {
            try {
                val intent = Intent(context, AlarmRingService::class.java).apply {
                    action = ACTION_STOP
                }
                context.startService(intent)
            } catch (_: Throwable) {
                try {
                    context.stopService(Intent(context, AlarmRingService::class.java))
                } catch (_: Throwable) {
                }
            }
        }
    }
}
