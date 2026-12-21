package rs.raf.rma.network_status

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin

class NetworkStatusPlugin : FlutterPlugin, NetworkApi {
    private lateinit var connectivity: ConnectivityManager
    private val events = NetworkEvents()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        connectivity = binding.applicationContext
            .getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        NetworkApi.setUp(binding.binaryMessenger, this)
        ChangesStreamHandler.register(binding.binaryMessenger, events)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        NetworkApi.setUp(binding.binaryMessenger, null)
        events.stop()
    }

    override fun current(): NetworkState = stateOf(connectivity.activeNetwork)

    private fun stateOf(network: Network?): NetworkState {
        val capabilities = network?.let(connectivity::getNetworkCapabilities)
        return stateOf(capabilities)
    }

    private fun stateOf(capabilities: NetworkCapabilities?): NetworkState {
        val online = capabilities != null &&
            capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) &&
            capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
        return if (online) NetworkState.ONLINE else NetworkState.OFFLINE
    }

    private inner class NetworkEvents : ChangesStreamHandler() {
        private val main = Handler(Looper.getMainLooper())
        private var sink: PigeonEventSink<NetworkState>? = null
        private var callback: ConnectivityManager.NetworkCallback? = null

        override fun onListen(p0: Any?, sink: PigeonEventSink<NetworkState>) {
            stop()
            this.sink = sink
            sink.success(current())
            val callback = object : ConnectivityManager.NetworkCallback() {
                override fun onCapabilitiesChanged(network: Network, capabilities: NetworkCapabilities) {
                    send(stateOf(capabilities))
                }

                override fun onLost(network: Network) {
                    send(NetworkState.OFFLINE)
                }
            }
            this.callback = callback
            connectivity.registerDefaultNetworkCallback(callback)
        }

        override fun onCancel(p0: Any?) {
            stop()
        }

        fun stop() {
            callback?.let(connectivity::unregisterNetworkCallback)
            callback = null
            sink = null
        }

        private fun send(state: NetworkState) {
            main.post { sink?.success(state) }
        }
    }
}
