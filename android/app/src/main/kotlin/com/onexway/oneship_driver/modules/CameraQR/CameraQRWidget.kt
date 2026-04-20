package com.onexway.oneship_driver.modules.CameraQR

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.util.Log
import android.view.View
import android.view.ViewGroup
import androidx.annotation.OptIn
import androidx.camera.core.CameraSelector
import androidx.camera.core.ExperimentalGetImage
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.onexway.oneship_driver.MainActivity
import com.onexway.oneship_driver.utils.AppConstants
import com.google.mlkit.vision.barcode.BarcodeScanner
import com.google.mlkit.vision.barcode.BarcodeScannerOptions
import com.google.mlkit.vision.barcode.BarcodeScanning
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.common.InputImage
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugins.sharedpreferences.TAG
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class CameraQRWidget(
    private val activity: MainActivity,
    private val context: Context,
    message: BinaryMessenger,
) : PlatformView {
    private val previewView = PreviewView(context).apply {
        implementationMode = PreviewView.ImplementationMode.COMPATIBLE
        scaleType = PreviewView.ScaleType.FILL_CENTER
    }

    private lateinit var cameraExecutor: ExecutorService
    private var cameraProvider: ProcessCameraProvider? = null

    private val channel = MethodChannel(message, AppConstants.CHANNEL_CAMERA_QR)

    private val barcodeOptions =
        BarcodeScannerOptions.Builder().setBarcodeFormats(Barcode.FORMAT_QR_CODE, Barcode.FORMAT_CODE_128)
            .enableAllPotentialBarcodes().build()
    private val imageAnalysis = ImageAnalysis.Builder()
        .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST).build()
    private var lastQrValue: String? = null
    private var lastScanTime = 0L
    private val SCAN_DELAY = 500L // ms
    companion object {
        private val REQUEST_CODE_PERMISSIONS = 10
        private val REQUIRED_PERMISSIONS = mutableListOf(Manifest.permission.CAMERA).toTypedArray()

    }

    init {
        previewView.layoutParams = ViewGroup.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT
        )

        if (allPermissionsGranted()) {
            startCamera()
        } else {
            ActivityCompat.requestPermissions(
                activity,
                REQUIRED_PERMISSIONS,
                REQUEST_CODE_PERMISSIONS
            )
        }
        activity.permissionResult = { requestCode, _, grantResults ->
            if (requestCode == REQUEST_CODE_PERMISSIONS) {
                val granted = grantResults.all { it == PackageManager.PERMISSION_GRANTED }
                if (granted) {
                    startCamera()
                }
            } else {
                Log.e("TAG", "=== Error requestCode===: $requestCode")
            }
        }
        cameraExecutor = Executors.newSingleThreadExecutor()

        val scanner = BarcodeScanning.getClient(barcodeOptions)


        imageAnalysis.setAnalyzer(
            cameraExecutor
        ) { imageProxy -> processImageProxy(scanner, imageProxy) }

    }

    @OptIn(ExperimentalGetImage::class)
    private fun processImageProxy(scanner: BarcodeScanner, imageProxy: ImageProxy) {
        val now = System.currentTimeMillis()
        if(now - lastScanTime<SCAN_DELAY) {
            imageProxy.close()
            return
        }
        lastScanTime = now
        val mediaImage = imageProxy.image
        if (mediaImage != null) {
            val rotationDegrees = imageProxy.imageInfo.rotationDegrees
            val image = InputImage.fromMediaImage(mediaImage, rotationDegrees)

            scanner.process(image).addOnSuccessListener { barcodes ->
                for (barcode in barcodes) {
                    val rawValue = barcode.rawValue?:continue
                    if(rawValue.isEmpty() || rawValue==lastQrValue ) continue
                    lastQrValue = rawValue
                    channel.invokeMethod("onQRCodeScanned", rawValue)
                    break;

                }

            }.addOnFailureListener { e ->
                Log.e(TAG, "Barcode processing failed", e)
            }.addOnCompleteListener {
                imageProxy.close()
            }
        }
    }


    private fun allPermissionsGranted() = REQUIRED_PERMISSIONS.all {
        ContextCompat.checkSelfPermission(context, it) == PackageManager.PERMISSION_GRANTED
    }

    private fun startCamera() {
        val cameraProviderFuture = ProcessCameraProvider.getInstance(context)

        cameraProviderFuture.addListener({
            // Used to bind the lifecycle of cameras to the lifecycle owner
            val newCameraProvider: ProcessCameraProvider = cameraProviderFuture.get()
            cameraProvider = newCameraProvider

            // Preview
            val surfacePreview = Preview.Builder()
                .setTargetRotation(previewView.display.rotation)
                .build()
                .also {
                    it.surfaceProvider = previewView.surfaceProvider
                }
            // Select back camera as a default
            val cameraSelector = CameraSelector.DEFAULT_BACK_CAMERA

            try {
                newCameraProvider.unbindAll()
                newCameraProvider.bindToLifecycle(
                    activity,
                    cameraSelector,
                    surfacePreview,
                    imageAnalysis
                )
            } catch (exc: Exception) {
                // Do nothing on exception
            }
        }, ContextCompat.getMainExecutor(context))
    }

    override fun getView(): View = previewView

    override fun dispose() {
        cameraExecutor.shutdown()
        cameraProvider?.unbindAll()
        imageAnalysis.clearAnalyzer()
    }
}
