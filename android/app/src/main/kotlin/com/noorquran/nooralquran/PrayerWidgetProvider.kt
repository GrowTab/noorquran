package com.noorquran.nooralquran

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import java.util.Calendar

/**
 * Android home-screen widget showing the current time, current/next prayer,
 * today's five prayer times, and where the user last left off reading. The
 * five prayer times are written once a day by [HomeWidgetService] (Dart
 * side), but which prayer is "current"/"next" is recomputed here against
 * the real wall clock on every `onUpdate` (the OS ticks this on its own via
 * `updatePeriodMillis`, no app-open required) — computing it once in Dart
 * and caching the resulting label would go stale the moment the clock
 * crosses into the next prayer window.
 */
class PrayerWidgetProvider : AppWidgetProvider() {

    private val prayerPrefKeys = listOf(
        "Fajr" to "fajr_time",
        "Dhuhr" to "dhuhr_time",
        "Asr" to "asr_time",
        "Maghrib" to "maghrib_time",
        "Isha" to "isha_time",
    )

    /** Minutes since midnight for a "HH:mm" string, or null if missing/unparsable. */
    private fun minutesOfDay(hhmm: String?): Int? {
        val parts = hhmm?.split(":") ?: return null
        if (parts.size != 2) return null
        val hour = parts[0].toIntOrNull() ?: return null
        val minute = parts[1].toIntOrNull() ?: return null
        return hour * 60 + minute
    }

    /** Returns (currentPrayerName?, nextPrayerName, nextPrayerTime) for right now. */
    private fun computeCurrentAndNext(prefs: SharedPreferences): Triple<String?, String, String> {
        val prayers = prayerPrefKeys.map { (name, key) -> Triple(name, prefs.getString(key, null), minutesOfDay(prefs.getString(key, null))) }
        val now = Calendar.getInstance()
        val nowMinutes = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)

        var currentPrayer: String? = null
        var nextPrayer = prayers.first().first
        var nextPrayerTime = prayers.first().second ?: "--:--"

        for (i in prayers.indices) {
            val (name, time, minutes) = prayers[i]
            if (minutes == null) continue
            if (nowMinutes < minutes) {
                currentPrayer = if (i == 0) null else prayers[i - 1].first
                nextPrayer = name
                nextPrayerTime = time ?: "--:--"
                return Triple(currentPrayer, nextPrayer, nextPrayerTime)
            }
            if (i == prayers.size - 1) {
                // Past Isha — still "in" Isha until Fajr tomorrow.
                currentPrayer = name
            }
        }
        return Triple(currentPrayer, nextPrayer, nextPrayerTime)
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        val prefs = HomeWidgetPlugin.getData(context)
        val (currentPrayer, nextPrayerName, nextPrayerTime) = computeCurrentAndNext(prefs)

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_widget_layout)

            views.setTextViewText(
                R.id.widget_current_prayer_badge,
                if (currentPrayer.isNullOrEmpty()) "Before Fajr" else "Now: $currentPrayer"
            )

            views.setTextViewText(R.id.widget_next_prayer_line, "Next: $nextPrayerName • $nextPrayerTime")

            views.setTextViewText(
                R.id.widget_fajr_time,
                "Fajr\n" + (prefs.getString("fajr_time", "--:--") ?: "--:--")
            )
            views.setTextViewText(
                R.id.widget_dhuhr_time,
                "Dhuhr\n" + (prefs.getString("dhuhr_time", "--:--") ?: "--:--")
            )
            views.setTextViewText(
                R.id.widget_asr_time,
                "Asr\n" + (prefs.getString("asr_time", "--:--") ?: "--:--")
            )
            views.setTextViewText(
                R.id.widget_maghrib_time,
                "Maghrib\n" + (prefs.getString("maghrib_time", "--:--") ?: "--:--")
            )
            views.setTextViewText(
                R.id.widget_isha_time,
                "Isha\n" + (prefs.getString("isha_time", "--:--") ?: "--:--")
            )

            val lastReadSurah = prefs.getString("last_read_surah_name", null)
            val lastReadSurahNumber = prefs.getString("last_read_surah_number", null)
            val lastReadAyah = prefs.getString("last_read_ayah", null)
            if (!lastReadSurah.isNullOrEmpty() && !lastReadSurahNumber.isNullOrEmpty() && !lastReadAyah.isNullOrEmpty()) {
                views.setTextViewText(
                    R.id.widget_continue_reading,
                    "Continue: $lastReadSurah • Ayah $lastReadAyah"
                )
                views.setViewVisibility(R.id.widget_continue_reading_row, View.VISIBLE)

                // Tapping this row should resume playback at the exact ayah
                // shown here, not just open the app to Home — see
                // HomeWidgetDeepLinkHandler (Dart side) for where this URI
                // is consumed.
                val deepLinkUri = Uri.parse(
                    "noorquran://continue-reading?surah=$lastReadSurahNumber&ayah=$lastReadAyah"
                )
                views.setOnClickPendingIntent(
                    R.id.widget_continue_reading_row,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, deepLinkUri)
                )
            } else {
                views.setViewVisibility(R.id.widget_continue_reading_row, View.GONE)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
