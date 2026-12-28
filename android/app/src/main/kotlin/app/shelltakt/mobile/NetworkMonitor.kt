package app.shelltakt.mobile

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.os.Handler
import android.os.Looper

/**
 * Tells when the phone gets another network, such as mobile data instead of
 * Wi-Fi, and when it has none. Android calls back on a thread of its own, but
 * Flutter only takes messages on the main thread.
 */
class NetworkMonitor(
    context: Context,
    private val onChanged: (isAvailable: Boolean) -> Unit,
) : ConnectivityManager.NetworkCallback() {
    private val connectivity = context.getSystemService(ConnectivityManager::class.java)
    private val mainThread = Handler(Looper.getMainLooper())

    fun start() = connectivity.registerDefaultNetworkCallback(this)

    fun stop() {
        connectivity.unregisterNetworkCallback(this)
        mainThread.removeCallbacksAndMessages(null)
    }

    override fun onAvailable(network: Network) = report(true)

    override fun onLost(network: Network) = report(false)

    private fun report(isAvailable: Boolean) {
        mainThread.post { onChanged(isAvailable) }
    }
}
