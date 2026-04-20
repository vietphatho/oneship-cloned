package com.onexway.oneship_driver.modules.CameraQR

import android.content.Context
import com.onexway.oneship_driver.MainActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class CameraQRFactory(private val activity: MainActivity,private val message: BinaryMessenger): PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(
        context: Context,
        viewId: Int,
        args: Any?
    ): PlatformView {
        return CameraQRWidget(activity, context, message )
    }
}
