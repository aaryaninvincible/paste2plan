package com.paste2plan.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import com.paste2plan.app.R

class Paste2PlanWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_next_task).apply {
                val taskTitle = widgetData.getString("next_task_title", "No upcoming task")
                val taskTime = widgetData.getString("next_task_time", "All clear for today")
                val progress = widgetData.getString("daily_progress", "0% Done")
                val streak = widgetData.getString("streak_info", "🔥 Start your daily routine")

                setTextViewText(R.id.widget_task_title, taskTitle)
                setTextViewText(R.id.widget_task_time, taskTime)
                setTextViewText(R.id.widget_progress_text, progress)
                setTextViewText(R.id.widget_streak_text, streak)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
