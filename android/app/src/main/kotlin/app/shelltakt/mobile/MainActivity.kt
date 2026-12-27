package app.shelltakt.mobile

import android.Manifest
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.activity.OnBackPressedCallback
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** A FragmentActivity, because the biometric prompt needs one. */
class MainActivity : FlutterFragmentActivity() {
    private var permissionResult: MethodChannel.Result? = null

    private val permissionRequest =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) { isGranted ->
            permissionResult?.success(isGranted)
            permissionResult = null
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Registered before Flutter's own callback, so it only runs when Flutter
        // has nothing left to go back to. Finishing the activity would end every
        // SSH session; leaving it in the background does not.
        onBackPressedDispatcher.addCallback(
            object : OnBackPressedCallback(true) {
                override fun handleOnBackPressed() {
                    moveTaskToBack(true)
                }
            },
        )
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler(::onMethodCall)
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setKeepScreenOn" -> {
                setWindowFlag(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON, call.arguments())
                result.success(null)
            }
            "setSecureScreen" -> {
                setWindowFlag(WindowManager.LayoutParams.FLAG_SECURE, call.arguments())
                result.success(null)
            }
            "requestNotificationPermission" -> requestNotificationPermission(result)
            "startSessionService" -> {
                SessionService.start(
                    this,
                    title = call.argument<String>("title").orEmpty(),
                    body = call.argument<String>("body").orEmpty(),
                    channelName = call.argument<String>("channelName").orEmpty(),
                )
                result.success(null)
            }
            "stopSessionService" -> {
                SessionService.stop(this)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun setWindowFlag(flag: Int, isEnabled: Boolean?) {
        if (isEnabled == true) window.addFlags(flag) else window.clearFlags(flag)
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }
        // A second question replaces the first, which then counts as refused.
        permissionResult?.success(false)
        permissionResult = result
        permissionRequest.launch(Manifest.permission.POST_NOTIFICATIONS)
    }

    private companion object {
        /** Must match lib/core/platform/device_service.dart. */
        const val CHANNEL = "app.shelltakt.mobile/device"
    }
}
