package com.onexway.oneship_driver.modules.CameraPreview

import android.content.Context
import android.os.Build
import androidx.annotation.RequiresApi
import com.onexway.oneship_driver.MainActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class CameraPreviewFactory(private val activity: MainActivity,private val message: BinaryMessenger): PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    @RequiresApi(Build.VERSION_CODES.P)
    override fun create(
        context: Context,
        viewId: Int,
        args: Any?
    ): PlatformView {
        val creationParams = args as? Map<*, *>
        val cameraType = creationParams?.get("camera") as? String ?: "back"
        return CameraPreviewWidget(activity, context, message,cameraType)
    }
}
