package com.onexway.oneship_driver.modules.MethodHandler

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Rect
import android.media.MediaPlayer
import android.os.Build
import android.util.Log
import com.onexway.oneship_driver.utils.AppConstants
import com.google.mlkit.vision.common.InputImage
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import androidx.core.net.toUri
import io.flutter.plugins.sharedpreferences.TAG
import androidx.core.graphics.scale
import com.google.mlkit.vision.barcode.BarcodeScannerOptions
import com.google.mlkit.vision.barcode.BarcodeScanning
import com.google.mlkit.vision.barcode.common.Barcode

class MethodHandler() {
    fun initMethod(binaryMessenger: BinaryMessenger, context: Context){
        MethodChannel(binaryMessenger, AppConstants.CHANNEL_APP).setMethodCallHandler { call, result ->
            when (call.method){
                AppConstants.METHOD_TEXT_RECOGNIZER ->{
                    val filePath = call.argument<String>("path")
                    RecognizedHandler().textRecognized(context, filePath!!, result)
                }

                AppConstants.METHOD_FACE_DETECTOR ->{
                    val filePath = call.argument<String>("path")
                    RecognizedHandler().faceDetector(context, filePath!!, result)
                }

                AppConstants.METHOD_OPEN_DIALER ->{
                    val number = call.argument<String>("number")
                    openDialer(number!!, context)
                }

                AppConstants.PLAY_SOUND ->{
                    val filePath = call.argument<String>("path")
                    audioPlayer(filePath!!)
                }

                AppConstants.GET_APP_VERSION -> {
                    val appVersion = getAppVersion(context)
                    result.success(appVersion)
                }

                AppConstants.SCAN_NATIONAL_ID_QR ->{
                    val filePath = call.argument<String>("imgPath")
                    scanNationalIDQr(filePath!!, result)
                }
            }

        }
    }

    private fun openDialer(number: String, context: Context){
        val intent = Intent(Intent.ACTION_DIAL)
        intent.data = "tel:$number".toUri()
        context.startActivity(intent)
    }

    private fun audioPlayer(path: String){
        val mediaPlayer: MediaPlayer = MediaPlayer()

        try {
            mediaPlayer.setDataSource(path)
            mediaPlayer.prepare()
            mediaPlayer.start()
        } catch (e: Exception){
            Log.e(TAG, e.toString())
        }
    }

    private fun getAppVersion(context: Context) : String {
        return try {
            val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                context.packageManager.getPackageInfo(
                    context.packageName,
                    PackageManager.PackageInfoFlags.of(0)
                )
            } else {
                @Suppress("DEPRECATION")
                context.packageManager.getPackageInfo(context.packageName, 0)
            }
            packageInfo.versionName ?: ""
        } catch (e: Exception) {
            ""
        }
    }

    private fun scanNationalIDQr(path: String, result: MethodChannel.Result){
        val bitmap: Bitmap = BitmapFactory.decodeFile(path)

        val width = bitmap.width;
        val height = bitmap.height
        val qrW = (width*0.5).toInt()
        val qrH = (height*0.5).toInt()
        val marginRight = (width * 0.05).toInt()
        val marginTop   = (height * 0.05).toInt()

        val rect = Rect(
            width - qrW -marginRight,
            marginTop,
            width ,
            marginTop + qrH
        )

        val qrBitmap = Bitmap.createBitmap(bitmap, rect.left, rect.top, rect.width(),rect.height())

        val zoomed = qrBitmap.scale(qrBitmap.width * 3, qrBitmap.height * 3)

        val image = InputImage.fromBitmap(zoomed,0)

        val scanner = BarcodeScanning.getClient(BarcodeScannerOptions.Builder().setBarcodeFormats(Barcode.FORMAT_QR_CODE).enableAllPotentialBarcodes().build())

        scanner.process(image).addOnSuccessListener { barcodes ->
            if (barcodes.isEmpty()) {
                result.error(
                    TAG,
                    "NO_QR_CODE_DETECTED",
                    "Không thể nhận diện"
                )
                return@addOnSuccessListener
            }
            for (barcode in barcodes) {
                val rawValue = barcode.rawValue
                if (!rawValue.isNullOrBlank()) {
                    result.success(rawValue)
                    return@addOnSuccessListener
                }
            }
            result.error(
                TAG,
                "QR_DETECTED_BUT_EMPTY",
                "Phát hiện QR nhưng không đọc được dữ liệu"
            )
        }.addOnFailureListener {e ->
            result.error(
                TAG,
                "SCAN_FAILED",
                e.localizedMessage ?: "Quét QR thất bại"
            )
        }
    }
}
