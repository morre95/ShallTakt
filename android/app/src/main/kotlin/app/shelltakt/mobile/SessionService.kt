package app.shelltakt.mobile

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder

/**
 * Keeps the process alive while SSH sessions are open in the background. Does no
 * work of its own: the connections live in the Flutter engine. The notification
 * shows how many sessions are open and never what is in them.
 */
class SessionService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notification = buildNotification(
            title = intent?.getStringExtra(EXTRA_TITLE).orEmpty(),
            body = intent?.getStringExtra(EXTRA_BODY).orEmpty(),
            channelName = intent?.getStringExtra(EXTRA_CHANNEL_NAME).orEmpty(),
            disconnectLabel = intent?.getStringExtra(EXTRA_DISCONNECT_LABEL).orEmpty(),
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        // A restarted process has no sessions, so there is nothing to restore.
        return START_NOT_STICKY
    }

    private fun buildNotification(
        title: String,
        body: String,
        channelName: String,
        disconnectLabel: String,
    ): Notification {
        val builder =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                getSystemService(NotificationManager::class.java).createNotificationChannel(
                    NotificationChannel(
                        CHANNEL_ID,
                        channelName,
                        NotificationManager.IMPORTANCE_LOW,
                    ),
                )
                Notification.Builder(this, CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(this)
            }
        return builder
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(openApp(action = null))
            .addAction(
                Notification.Action.Builder(
                    null,
                    disconnectLabel,
                    openApp(MainActivity.ACTION_DISCONNECT),
                ).build(),
            )
            .setOngoing(true)
            .build()
    }

    /**
     * Returns to the activity that has the sessions, also from the system's file
     * picker on top of it. Without CLEAR_TOP that would start a second activity.
     */
    private fun openApp(action: String?): PendingIntent = PendingIntent.getActivity(
        this,
        0,
        Intent(this, MainActivity::class.java)
            .setAction(action)
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_IMMUTABLE,
    )

    companion object {
        private const val NOTIFICATION_ID = 1
        private const val CHANNEL_ID = "sessions"
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_BODY = "body"
        private const val EXTRA_CHANNEL_NAME = "channelName"
        private const val EXTRA_DISCONNECT_LABEL = "disconnectLabel"

        /** Starts the service, or updates the notification of a running one. */
        fun start(
            context: Context,
            title: String,
            body: String,
            channelName: String,
            disconnectLabel: String,
        ) {
            val intent = Intent(context, SessionService::class.java)
                .putExtra(EXTRA_TITLE, title)
                .putExtra(EXTRA_BODY, body)
                .putExtra(EXTRA_CHANNEL_NAME, channelName)
                .putExtra(EXTRA_DISCONNECT_LABEL, disconnectLabel)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, SessionService::class.java))
        }
    }
}
