package com.onexway.oneship_driver

import com.onexway.oneship_driver.modules.CameraPreview.CameraPreviewFactory
import com.onexway.oneship_driver.modules.CameraQR.CameraQRFactory
import com.onexway.oneship_driver.modules.MethodHandler.MethodHandler
import com.onexway.oneship_driver.utils.AppConstants
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    var permissionResult: ((requestCode: Int, permissions: Array<out String>, grantResults: IntArray) -> Unit)? =
        null

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        permissionResult?.invoke(requestCode, permissions, grantResults)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodHandler().initMethod(flutterEngine.dartExecutor.binaryMessenger, activity)

        flutterEngine.platformViewsController.registry.registerViewFactory(
            AppConstants.CHANNEL_CAMERA_PREVIEW,
            CameraPreviewFactory(this, flutterEngine.dartExecutor.binaryMessenger)
        )

        flutterEngine.platformViewsController.registry.registerViewFactory(AppConstants.QR_CAMERA_VIEW_CHANNEL,
            CameraQRFactory(this, flutterEngine.dartExecutor.binaryMessenger))
    }
}
