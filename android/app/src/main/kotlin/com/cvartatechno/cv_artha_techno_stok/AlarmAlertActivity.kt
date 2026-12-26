package com.cvartatechno.cv_artha_techno_stok

import android.app.Activity
import android.app.KeyguardManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Layar pop-up alarm penuh yang langsung muncul di atas layar kunci / layar mati
 * dengan tema biru navy #04162B CV Artha Techno — tanpa menunggu engine Flutter boot.
 */
class AlarmAlertActivity : Activity() {

    private var alarmId: Int = 1
    private var alarmTitle: String = "Alarm CV Artha Techno"
    private var alarmBody: String = ""
    private var toneUri: String = ""
    private var toneTitle: String = ""
    private var vibrate: Boolean = true

    private val closeReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            finish()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableShowOverLockScreen()

        alarmId = intent.getIntExtra(AlarmScheduler.EXTRA_ID, 1)
        alarmTitle = intent.getStringExtra(AlarmScheduler.EXTRA_TITLE) ?: "Alarm CV Artha Techno"
        alarmBody = intent.getStringExtra(AlarmScheduler.EXTRA_BODY) ?: ""
        toneUri = intent.getStringExtra(AlarmScheduler.EXTRA_TONE_URI) ?: ""
        toneTitle = intent.getStringExtra(AlarmScheduler.EXTRA_TONE_TITLE) ?: ""
        vibrate = intent.getBooleanExtra(AlarmScheduler.EXTRA_VIBRATE, true)

        val filter = IntentFilter(AlarmRingService.ACTION_CLOSE_ALERT_UI)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(closeReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(closeReceiver, filter)
        }

        buildUi()
    }

    override fun onDestroy() {
        try {
            unregisterReceiver(closeReceiver)
        } catch (_: Throwable) {
        }
        super.onDestroy()
    }

    @Suppress("DEPRECATION")
    private fun enableShowOverLockScreen() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
            val km = getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
            km?.requestDismissKeyguard(this, null)
        } else {
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON,
            )
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        window.statusBarColor = Color.parseColor("#04162B")
        window.navigationBarColor = Color.parseColor("#04162B")
    }

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()

    private fun buildUi() {
        val localeId = Locale("id", "ID")
        val now = Date()
        val timeText = SimpleDateFormat("HH:mm", localeId).format(now)
        val dateText = SimpleDateFormat("EEEE, dd MMMM yyyy", localeId).format(now)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(28), dp(56), dp(28), dp(40))
            background = GradientDrawable(
                GradientDrawable.Orientation.TOP_BOTTOM,
                intArrayOf(
                    Color.parseColor("#04162B"),
                    Color.parseColor("#062A4D"),
                    Color.parseColor("#04213F"),
                ),
            )
        }

        val badge = TextView(this).apply {
            text = "ALARM • CV ARTHA TECHNO"
            setTextColor(Color.parseColor("#7FE3F5"))
            textSize = 12f
            letterSpacing = 0.2f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
        }
        root.addView(badge)

        val iconView = ImageView(this).apply {
            setImageResource(R.drawable.ic_notification_large)
            scaleType = ImageView.ScaleType.FIT_CENTER
        }
        root.addView(
            iconView,
            LinearLayout.LayoutParams(dp(92), dp(92)).apply {
                topMargin = dp(24)
            },
        )

        val timeView = TextView(this).apply {
            text = timeText
            setTextColor(Color.WHITE)
            textSize = 62f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
        }
        root.addView(
            timeView,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply {
                topMargin = dp(18)
            },
        )

        val dateView = TextView(this).apply {
            text = dateText
            setTextColor(Color.parseColor("#B5F3FF"))
            textSize = 15f
            gravity = Gravity.CENTER
        }
        root.addView(dateView)

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(18), dp(20), dp(18))
            background = GradientDrawable().apply {
                cornerRadius = dp(22).toFloat()
                setColor(Color.parseColor("#24FFFFFF"))
                setStroke(dp(1), Color.parseColor("#557FE3F5"))
            }
        }
        val titleView = TextView(this).apply {
            text = alarmTitle
            setTextColor(Color.WHITE)
            textSize = 19f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
        }
        card.addView(titleView)

        if (alarmBody.isNotBlank()) {
            val bodyView = TextView(this).apply {
                text = alarmBody
                setTextColor(Color.parseColor("#E4F6FF"))
                textSize = 14.5f
                gravity = Gravity.CENTER
                setPadding(0, dp(8), 0, 0)
            }
            card.addView(bodyView)
        }

        val toneLabel = if (toneTitle.isNotBlank()) toneTitle else "Alarm Default HP"
        val toneView = TextView(this).apply {
            text = "Nada: $toneLabel"
            setTextColor(Color.parseColor("#7FE3F5"))
            textSize = 12.5f
            gravity = Gravity.CENTER
            setPadding(0, dp(10), 0, 0)
        }
        card.addView(toneView)

        root.addView(
            card,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply {
                topMargin = dp(26)
            },
        )

        val spacer = LinearLayout(this)
        root.addView(spacer, LinearLayout.LayoutParams(1, 0, 1f))

        val dismissBtn = Button(this).apply {
            text = "MATIKAN ALARM"
            setTextColor(Color.WHITE)
            textSize = 16f
            typeface = Typeface.DEFAULT_BOLD
            isAllCaps = false
            background = GradientDrawable().apply {
                cornerRadius = dp(999).toFloat()
                setColor(Color.parseColor("#DC2626"))
            }
            setOnClickListener {
                AlarmRingService.stop(applicationContext)
                finish()
            }
        }
        root.addView(
            dismissBtn,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(58),
            ),
        )

        val snoozeBtn = Button(this).apply {
            text = "Tunda 10 Menit"
            setTextColor(Color.parseColor("#E4F6FF"))
            textSize = 15f
            typeface = Typeface.DEFAULT_BOLD
            isAllCaps = false
            background = GradientDrawable().apply {
                cornerRadius = dp(999).toFloat()
                setColor(Color.parseColor("#22FFFFFF"))
                setStroke(dp(1), Color.parseColor("#7FE3F5"))
            }
            setOnClickListener {
                val snoozeIntent = Intent(applicationContext, AlarmReceiver::class.java).apply {
                    action = AlarmScheduler.ACTION_ALARM_SNOOZE
                    putExtra(AlarmScheduler.EXTRA_ID, alarmId)
                    putExtra(AlarmScheduler.EXTRA_TITLE, alarmTitle)
                    putExtra(AlarmScheduler.EXTRA_BODY, alarmBody)
                    putExtra(AlarmScheduler.EXTRA_TONE_URI, toneUri)
                    putExtra(AlarmScheduler.EXTRA_TONE_TITLE, toneTitle)
                    putExtra(AlarmScheduler.EXTRA_VIBRATE, vibrate)
                }
                sendBroadcast(snoozeIntent)
                finish()
            }
        }
        root.addView(
            snoozeBtn,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(52),
            ).apply {
                topMargin = dp(12)
            },
        )

        setContentView(root)
    }
}
