package com.cvartatechno.cv_artha_techno_stok

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import java.util.Locale

/**
 * Helper deteksi merk perangkat (Vivo, Oppo, Xiaomi, Tecno, Infinix, Samsung, Realme, dll.),
 * pemuatan daftar audio bawaan perangkat via RingtoneManager, resolusi nama file penyimpanan,
 * dan preview suara langsung pada kanal AUDIO ALARM.
 */
object ToneHelper {

    private var previewPlayer: MediaPlayer? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var autoStopRunnable: Runnable? = null

    fun getDeviceInfo(): Map<String, String> {
        val manufacturer = (Build.MANUFACTURER ?: "").trim()
        val model = (Build.MODEL ?: "").trim()
        val brand = detectBrandLabel(manufacturer, Build.BRAND ?: "", model)
        return mapOf(
            "manufacturer" to manufacturer,
            "model" to model,
            "brand" to brand,
        )
    }

    private fun detectBrandLabel(manufacturer: String, brand: String, model: String): String {
        val combined = "$manufacturer $brand $model".lowercase(Locale.ROOT)
        return when {
            combined.contains("vivo") || combined.contains("iqoo") -> "Vivo"
            combined.contains("oppo") -> "Oppo"
            combined.contains("oneplus") -> "OnePlus"
            combined.contains("realme") -> "Realme"
            combined.contains("xiaomi") || combined.contains("redmi") || combined.contains("poco") -> "Xiaomi"
            combined.contains("tecno") -> "Tecno"
            combined.contains("infinix") -> "Infinix"
            combined.contains("itel") -> "itel"
            combined.contains("samsung") -> "Samsung"
            combined.contains("asus") || combined.contains("rog") -> "ASUS"
            combined.contains("google") || combined.contains("pixel") -> "Google Pixel"
            combined.contains("huawei") || combined.contains("honor") -> "Huawei/Honor"
            combined.contains("motorola") || combined.contains("moto") -> "Motorola"
            combined.contains("nokia") -> "Nokia"
            combined.contains("sony") -> "Sony"
            manufacturer.isNotEmpty() -> manufacturer.replaceFirstChar { it.uppercaseChar() }
            brand.isNotEmpty() -> brand.replaceFirstChar { it.uppercaseChar() }
            else -> "Android"
        }
    }

    /**
     * Mengambil semua audio bawaan alarm, dering, dan notifikasi yang terpasang di perangkat.
     * Otomatis mengikuti koleksi audio bawaan Vivo, Oppo, Xiaomi, Tecno, Infinix, Samsung, dll.
     */
    fun listBuiltInTones(context: Context): List<Map<String, String>> {
        val result = mutableListOf<Map<String, String>>()
        val seenUris = mutableSetOf<String>()

        fun addDefaultEntry(type: Int, label: String, category: String) {
            try {
                val defaultUri = RingtoneManager.getDefaultUri(type) ?: return
                val uriStr = defaultUri.toString()
                if (seenUris.add(uriStr)) {
                    val actualTitle = try {
                        RingtoneManager.getRingtone(context, defaultUri)?.getTitle(context)
                    } catch (_: Throwable) {
                        null
                    }
                    val display = if (!actualTitle.isNullOrBlank()) "$label ($actualTitle)" else label
                    result.add(
                        mapOf(
                            "title" to display,
                            "uri" to uriStr,
                            "category" to category,
                        ),
                    )
                }
            } catch (_: Throwable) {
            }
        }

        addDefaultEntry(RingtoneManager.TYPE_ALARM, "Alarm Default HP", "Alarm")
        addDefaultEntry(RingtoneManager.TYPE_RINGTONE, "Dering Default HP", "Dering")

        fun scanType(type: Int, category: String) {
            try {
                val rm = RingtoneManager(context).apply { setType(type) }
                val cursor = rm.cursor ?: return
                cursor.use { c ->
                    while (c.moveToNext()) {
                        try {
                            val title = c.getString(RingtoneManager.TITLE_COLUMN_INDEX) ?: continue
                            val uri = rm.getRingtoneUri(c.position) ?: continue
                            val uriStr = uri.toString()
                            if (title.isNotBlank() && seenUris.add(uriStr)) {
                                result.add(
                                    mapOf(
                                        "title" to title.trim(),
                                        "uri" to uriStr,
                                        "category" to category,
                                    ),
                                )
                            }
                        } catch (_: Throwable) {
                        }
                    }
                }
            } catch (_: Throwable) {
            }
        }

        scanType(RingtoneManager.TYPE_ALARM, "Alarm")
        scanType(RingtoneManager.TYPE_RINGTONE, "Dering")
        scanType(RingtoneManager.TYPE_NOTIFICATION, "Notif")

        return result
    }

    fun resolveDisplayTitle(context: Context, uri: Uri): String {
        try {
            val cr = context.contentResolver
            cr.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                if (c.moveToFirst()) {
                    val idx = c.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (idx >= 0) {
                        val name = c.getString(idx)
                        if (!name.isNullOrBlank()) return name
                    }
                }
            }
        } catch (_: Throwable) {
        }
        try {
            val title = RingtoneManager.getRingtone(context, uri)?.getTitle(context)
            if (!title.isNullOrBlank()) return title
        } catch (_: Throwable) {
        }
        return uri.lastPathSegment ?: "Audio Pilihan"
    }

    fun resolveFallbackAlarmUri(context: Context, preferredUri: String?): Uri? {
        if (!preferredUri.isNullOrBlank()) {
            try {
                return Uri.parse(preferredUri)
            } catch (_: Throwable) {
            }
        }
        val savedDefault = AlarmScheduler.getDefaultTone(context)["uri"] ?: ""
        if (savedDefault.isNotBlank()) {
            try {
                return Uri.parse(savedDefault)
            } catch (_: Throwable) {
            }
        }
        return RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
    }

    fun previewTone(context: Context, uriString: String?): Boolean {
        stopPreview()
        val candidates = listOfNotNull(
            uriString?.takeIf { it.isNotBlank() }?.let { Uri.parse(it) },
            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM),
            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE),
            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION),
        )
        for (uri in candidates) {
            try {
                val player = MediaPlayer().apply {
                    setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ALARM)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build(),
                    )
                    setDataSource(context.applicationContext, uri)
                    isLooping = false
                    prepare()
                    start()
                }
                previewPlayer = player
                player.setOnCompletionListener { stopPreview() }
                val stopTask = Runnable { stopPreview() }
                autoStopRunnable = stopTask
                mainHandler.postDelayed(stopTask, 12_000L)
                return true
            } catch (_: Throwable) {
            }
        }
        return false
    }

    fun stopPreview() {
        autoStopRunnable?.let { mainHandler.removeCallbacks(it) }
        autoStopRunnable = null
        try {
            previewPlayer?.let {
                if (it.isPlaying) it.stop()
                it.reset()
                it.release()
            }
        } catch (_: Throwable) {
        } finally {
            previewPlayer = null
        }
    }
}
