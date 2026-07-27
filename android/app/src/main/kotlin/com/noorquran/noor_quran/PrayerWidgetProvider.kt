package com.noorquran.noor_quran

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin

/**
 * Android home-screen widget showing the current time, current/next prayer,
 * today's five prayer times, and where the user last left off reading. Data
 * is written by [HomeWidgetService] (Dart side) via the `home_widget`
 * plugin's shared-preferences bridge and read here on every widget update.
 */
class PrayerWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        val prefs = HomeWidgetPlugin.getData(context)

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_widget_layout)

            val currentPrayer = prefs.getString("current_prayer_name", null)
            views.setTextViewText(
                R.id.widget_current_prayer_badge,
                if (currentPrayer.isNullOrEmpty()) "Before Fajr" else "Now: $currentPrayer"
            )

            val nextPrayerName = prefs.getString("next_prayer_name", "--") ?: "--"
            val nextPrayerTime = prefs.getString("next_prayer_time", "--:--") ?: "--:--"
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
