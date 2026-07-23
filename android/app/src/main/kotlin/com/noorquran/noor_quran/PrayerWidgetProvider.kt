package com.noorquran.noor_quran

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

/**
 * Minimal Android home-screen widget showing the next prayer name/time and
 * today's five prayer times. Data is written by [HomeWidgetService] (Dart
 * side) via the `home_widget` plugin's shared-preferences bridge and read
 * here on every widget update.
 */
class PrayerWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        val prefs = HomeWidgetPlugin.getData(context)

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_widget_layout)

            views.setTextViewText(
                R.id.widget_next_prayer_name,
                prefs.getString("next_prayer_name", "--") ?: "--"
            )
            views.setTextViewText(
                R.id.widget_next_prayer_time,
                prefs.getString("next_prayer_time", "--:--") ?: "--:--"
            )
            views.setTextViewText(
                R.id.widget_fajr_time,
                "Fajr " + (prefs.getString("fajr_time", "--:--") ?: "--:--")
            )
            views.setTextViewText(
                R.id.widget_dhuhr_time,
                "Dhuhr " + (prefs.getString("dhuhr_time", "--:--") ?: "--:--")
            )
            views.setTextViewText(
                R.id.widget_asr_time,
                "Asr " + (prefs.getString("asr_time", "--:--") ?: "--:--")
            )
            views.setTextViewText(
                R.id.widget_maghrib_time,
                "Maghrib " + (prefs.getString("maghrib_time", "--:--") ?: "--:--")
            )
            views.setTextViewText(
                R.id.widget_isha_time,
                "Isha " + (prefs.getString("isha_time", "--:--") ?: "--:--")
            )

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
