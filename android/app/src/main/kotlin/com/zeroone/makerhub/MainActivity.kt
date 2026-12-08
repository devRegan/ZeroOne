package com.zeroone.makerhub

import android.Manifest
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.pm.PackageManager
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.net.wifi.WifiManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        const val ACTION_DISCONNECT = "com.zeroone.makerhub.DISCONNECT_CONNECTIONS"
    }

    private val worker = Executors.newCachedThreadPool()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val socketLock = Any()
    private val sockets = mutableMapOf<String, BluetoothSocket>()
    private var eventSink: EventChannel.EventSink? = null
    private var connectionServiceEventSink: EventChannel.EventSink? = null
    private var multicastLock: WifiManager.MulticastLock? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.zeroone.makerhub/bluetooth_classic",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "pairedDevices" -> listPairedDevices(result)
                "connect" -> connect(
                    call.argument<String>("address"),
                    call.argument<String>("serviceUuid"),
                    result,
                )
                "write" -> write(
                    call.argument<String>("address"),
                    call.argument<ByteArray>("bytes"),
                    result,
                )
                "disconnect" -> disconnect(call.argument<String>("address"), result)
                else -> result.notImplemented()
            }
        }
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.zeroone.makerhub/bluetooth_classic/events",
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
                eventSink = sink
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.zeroone.makerhub/connection_service/events",
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
                connectionServiceEventSink = sink
                if (intent?.action == ACTION_DISCONNECT) {
                    emitDisconnectRequest()
                }
            }

            override fun onCancel(arguments: Any?) {
                connectionServiceEventSink = null
            }
        })
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.zeroone.makerhub/connection_service",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> {
                    try {
                        val serviceIntent = Intent(
                            this,
                            ConnectionForegroundService::class.java,
                        ).setAction(ConnectionForegroundService.ACTION_START)
                        startConnectionForegroundService(serviceIntent)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("connection_service_start_failed", error.message, null)
                    }
                }
                "stop" -> {
                    try {
                        val serviceIntent = Intent(
                            this,
                            ConnectionForegroundService::class.java,
                        ).setAction(ConnectionForegroundService.ACTION_STOP)
                        startConnectionForegroundService(serviceIntent)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("connection_service_stop_failed", error.message, null)
                    }
                }
                "setKeepScreenOn" -> {
                    val enabled = call.argument<Boolean>("enabled")
                    if (enabled == null) {
                        result.error("invalid_argument", "A keep-screen-on value is required.", null)
                    } else {
                        if (enabled) {
                            window.addFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            window.clearFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.zeroone.makerhub/wifi",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openWifiSettings" -> {
                    try {
                        startActivity(Intent(Settings.ACTION_WIFI_SETTINGS))
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("settings_failed", error.message, null)
                    }
                }
                "acquireMulticastLock" -> {
                    try {
                        val wifiManager =
                            applicationContext.getSystemService(WIFI_SERVICE) as WifiManager
                        val lock = multicastLock
                            ?: wifiManager.createMulticastLock("ZeroOne-mDNS").apply {
                                setReferenceCounted(false)
                                multicastLock = this
                            }
                        if (!lock.isHeld) lock.acquire()
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("multicast_lock_failed", error.message, null)
                    }
                }
                "releaseMulticastLock" -> {
                    try {
                        multicastLock?.let { if (it.isHeld) it.release() }
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("multicast_unlock_failed", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.zeroone.makerhub/camera_service",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> {
                    try {
                        val intent = Intent(
                            this,
                            CameraStreamingService::class.java,
                        )
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            startForegroundService(intent)
                        } else {
                            startService(intent)
                        }
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("camera_service_start_failed", error.message, null)
                    }
                }
                "stop" -> {
                    try {
                        stopService(
                            Intent(this, CameraStreamingService::class.java),
                        )
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("camera_service_stop_failed", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (intent.action == ACTION_DISCONNECT) {
            emitDisconnectRequest()
        }
    }

    private fun emitDisconnectRequest() {
        connectionServiceEventSink?.success("disconnect")
        setIntent(Intent(this, MainActivity::class.java))
    }

    private fun startConnectionForegroundService(intent: Intent) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun listPairedDevices(result: MethodChannel.Result) {
        if (!hasConnectPermission()) {
            result.error("permission_denied", "Bluetooth connect permission is required.", null)
            return
        }
        try {
            val adapter = bluetoothManager().adapter
            val devices = adapter?.bondedDevices.orEmpty().map { device ->
                mapOf(
                    "name" to (device.name ?: "Unknown device"),
                    "address" to device.address,
                )
            }
            result.success(devices)
        } catch (error: SecurityException) {
            result.error("permission_denied", error.message, null)
        }
    }

    private fun connect(
        address: String?,
        serviceUuid: String?,
        result: MethodChannel.Result,
    ) {
        if (!hasConnectPermission()) {
            result.error("permission_denied", "Bluetooth connect permission is required.", null)
            return
        }
        if (address.isNullOrBlank() || serviceUuid.isNullOrBlank()) {
            result.error("invalid_argument", "A device address and SPP UUID are required.", null)
            return
        }
        worker.execute {
            var candidate: BluetoothSocket? = null
            try {
                synchronized(socketLock) {
                    sockets.remove(address)?.close()
                }
                val adapter = bluetoothManager().adapter
                    ?: throw IOException("Bluetooth is not supported on this device.")
                val newSocket = adapter.getRemoteDevice(address)
                    .createRfcommSocketToServiceRecord(UUID.fromString(serviceUuid))
                candidate = newSocket
                synchronized(socketLock) { sockets[address] = newSocket }
                newSocket.connect()
                postEvent(
                    mapOf(
                        "type" to "state",
                        "state" to "connected",
                        "address" to address,
                    ),
                )
                mainHandler.post { result.success(null) }
                worker.execute { readLoop(address, newSocket) }
            } catch (error: Exception) {
                try {
                    candidate?.close()
                } catch (closeError: IOException) {
                    error.addSuppressed(closeError)
                }
                synchronized(socketLock) {
                    if (sockets[address] === candidate) sockets.remove(address)
                }
                mainHandler.post {
                    result.error("connection_failed", error.message, null)
                }
            }
        }
    }

    private fun write(
        address: String?,
        bytes: ByteArray?,
        result: MethodChannel.Result,
    ) {
        if (address.isNullOrBlank()) {
            result.error("invalid_argument", "A Bluetooth device address is required.", null)
            return
        }
        if (bytes == null) {
            result.error("invalid_argument", "No bytes were provided.", null)
            return
        }
        worker.execute {
            try {
                val activeSocket = synchronized(socketLock) { sockets[address] }
                    ?: throw IOException("No Bluetooth device is connected.")
                val output = activeSocket.outputStream
                var offset = 0
                while (offset < bytes.size) {
                    val end = minOf(offset + 512, bytes.size)
                    output.write(bytes, offset, end - offset)
                    offset = end
                }
                output.flush()
                mainHandler.post { result.success(null) }
            } catch (error: Exception) {
                mainHandler.post {
                    result.error("write_failed", error.message, null)
                }
            }
        }
    }

    private fun disconnect(address: String?, result: MethodChannel.Result) {
        if (address.isNullOrBlank()) {
            result.error("invalid_argument", "A Bluetooth device address is required.", null)
            return
        }
        worker.execute {
            val activeSocket = synchronized(socketLock) {
                sockets.remove(address)
            }
            try {
                activeSocket?.close()
                postEvent(
                    mapOf(
                        "type" to "state",
                        "state" to "disconnected",
                        "address" to address,
                    ),
                )
                mainHandler.post { result.success(null) }
            } catch (error: Exception) {
                mainHandler.post {
                    result.error("disconnect_failed", error.message, null)
                }
            }
        }
    }

    private fun readLoop(address: String, activeSocket: BluetoothSocket) {
        val buffer = ByteArray(1024)
        try {
            val input = activeSocket.inputStream
            while (true) {
                val count = input.read(buffer)
                if (count < 0) break
                postEvent(
                    mapOf(
                        "type" to "data",
                        "address" to address,
                        "bytes" to buffer.copyOf(count),
                    ),
                )
            }
            postEvent(
                mapOf(
                    "type" to "state",
                    "state" to "disconnected",
                    "address" to address,
                ),
            )
        } catch (error: IOException) {
            val isCurrent = synchronized(socketLock) {
                sockets[address] === activeSocket
            }
            if (isCurrent) {
                postEvent(
                    mapOf(
                        "type" to "error",
                        "address" to address,
                        "message" to error.message,
                    ),
                )
                postEvent(
                    mapOf(
                        "type" to "state",
                        "state" to "disconnected",
                        "address" to address,
                    ),
                )
            }
        } finally {
            synchronized(socketLock) {
                if (sockets[address] === activeSocket) sockets.remove(address)
            }
            try {
                activeSocket.close()
            } catch (_: IOException) {
                // The socket may already have been closed by the disconnect path.
            }
        }
    }

    private fun postEvent(event: Map<String, Any?>) {
        mainHandler.post { eventSink?.success(event) }
    }

    private fun bluetoothManager() =
        getSystemService(BLUETOOTH_SERVICE) as BluetoothManager

    private fun hasConnectPermission(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED

    override fun onDestroy() {
        multicastLock?.let { if (it.isHeld) it.release() }
        multicastLock = null
        synchronized(socketLock) {
            sockets.values.forEach { activeSocket ->
                try {
                    activeSocket.close()
                } catch (error: IOException) {
                    Log.w("ZeroOne", "Could not close a Bluetooth socket.", error)
                }
            }
            sockets.clear()
        }
        worker.shutdownNow()
        super.onDestroy()
    }
}
