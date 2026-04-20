package com.onexway.oneship_driver.modules.CameraPreview

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.*
import android.os.Build
import android.util.Log
import android.view.Surface
import android.view.View
import android.view.ViewGroup
import androidx.annotation.RequiresApi
import androidx.camera.core.*
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.onexway.oneship_driver.MainActivity
import com.onexway.oneship_driver.utils.AppConstants
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

@RequiresApi(Build.VERSION_CODES.P)
class CameraPreviewWidget(
    private val activity: MainActivity,
    private val context: Context,
    message: BinaryMessenger,
    cameraType: String
) : PlatformView {

    private val previewView = PreviewView(context).apply {
        implementationMode = PreviewView.ImplementationMode.COMPATIBLE
        scaleType = PreviewView.ScaleType.FILL_CENTER
    }

    private lateinit var cameraExecutor: ExecutorService
    private var cameraProvider: ProcessCameraProvider? = null
    private var imageCapture: ImageCapture? = null
    private var captureRect: RectF? = null
    private var previewWidth = 0f
    private var previewHeight = 0f
    private val channel = MethodChannel(message, AppConstants.CHANNEL_CAMERA)

    companion object {
        private val REQUEST_CODE_PERMISSIONS = 10
        private val REQUIRED_PERMISSIONS = mutableListOf(Manifest.permission.CAMERA).toTypedArray()

    }


    init {
        previewView.layoutParams = ViewGroup.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT
        )
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "takePhoto" -> {
                    val x = (call.argument<Double>("x") ?: 0.0).toFloat()
                    val y = (call.argument<Double>("y") ?: 0.0).toFloat()
                    val w = (call.argument<Double>("width") ?: 0.0).toFloat()
                    val h = (call.argument<Double>("height") ?: 0.0).toFloat()
                    previewWidth = (call.argument<Double>("previewWidth") ?: 0.0).toFloat()
                    previewHeight = (call.argument<Double>("previewHeight") ?: 0.0).toFloat()
                    captureRect = RectF(x, y, x + w, y + h)
                    takePhoto(result)
                }

                else -> result.notImplemented()
            }
        }
        if (allPermissionsGranted()) {
            startCamera(cameraType)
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
                    startCamera(cameraType)
                }
            } else {
                Log.e("TAG", "=== Error requestCode===: $requestCode")
            }
        }
        cameraExecutor = Executors.newSingleThreadExecutor()
    }

    private fun allPermissionsGranted() = REQUIRED_PERMISSIONS.all {
        ContextCompat.checkSelfPermission(context, it) == PackageManager.PERMISSION_GRANTED
    }

    private fun startCamera(cameraType: String) {
        val cameraProviderFuture = ProcessCameraProvider.getInstance(context)

        cameraProviderFuture.addListener({
            // Used to bind the lifecycle of cameras to the lifecycle owner
            val newCameraProvider: ProcessCameraProvider = cameraProviderFuture.get()
            cameraProvider = newCameraProvider
            val newImageCapture =
                ImageCapture.Builder().setTargetRotation(Surface.ROTATION_0).build()
            imageCapture = newImageCapture
            // Preview
            val surfacePreview = Preview.Builder()
                .setTargetRotation(previewView.display.rotation)
                .build()
                .also {
                    it.surfaceProvider = previewView.surfaceProvider
                }
            // Select back camera as a default
            val cameraSelector = when(cameraType) {
                "front" -> CameraSelector.DEFAULT_FRONT_CAMERA
                else -> CameraSelector.DEFAULT_BACK_CAMERA
            }
            try {
                // Unbind use cases before rebinding
                newCameraProvider.unbindAll()
                // Bind use cases to camera
                newCameraProvider.bindToLifecycle(
                    activity,
                    cameraSelector,
                    surfacePreview,
                    imageCapture
                )
            } catch (exc: Exception) {
                // Do nothing on exception
            }
        }, ContextCompat.getMainExecutor(context))
    }

    private fun takePhoto(result: MethodChannel.Result) {
        val imageCapture = imageCapture ?: return;

        imageCapture.takePicture(ContextCompat.getMainExecutor(activity),
            object : ImageCapture.OnImageCapturedCallback() {
                override fun onCaptureSuccess(imageProxy: ImageProxy) {
                    try {
                        // ... (Xoay Bitmap và close imageProxy)
                        // Sử dụng rotatedBitmap
                        var bitmap = imageProxy.toBitmap() ?: return // <-- Bitmap gốc
                        val rotation = imageProxy.imageInfo.rotationDegrees

                        // Xoay đúng hướng
                        val matrix = Matrix()
                        matrix.postRotate(rotation.toFloat())

                        // ✅ Tạo bản sao an toàn, không phụ thuộc buffer camera
                        val safeBitmap = bitmap.copy(Bitmap.Config.ARGB_8888, true)

                        // ✨ Dòng tạo ra rotatedBitmap:
                        val rotatedBitmap = Bitmap.createBitmap(
                            safeBitmap, 0, 0, bitmap.width, bitmap.height, matrix, true
                        )
                        bitmap.recycle() // Giải phóng bitmap gốc
                        imageProxy.close()

                        // ✨ Lưu file ảnh gốc sau khi xoay
                        val originalFile = File(activity.cacheDir, "original_${System.currentTimeMillis()}.jpg")
                        FileOutputStream(originalFile).use { out ->
                            rotatedBitmap.compress(Bitmap.CompressFormat.JPEG, 90, out)
                        }

                        if (captureRect != null && previewWidth > 0 && previewHeight > 0) {
                            val rect = captureRect!!

                            val finalBitmapWidth = rotatedBitmap.width.toFloat()
                            val finalBitmapHeight = rotatedBitmap.height.toFloat()

                            // 1. Xác định tỷ lệ Scaling Đồng nhất (Sử dụng chiều dọc vì FILL_CENTER)
                            val uniformScale = finalBitmapHeight / previewHeight

                            // 2. Tính toán Offset X (Phần bị cắt ở hai bên)
                            val displayedWidth = finalBitmapWidth / uniformScale
                            // Offset là phần chiều rộng ảnh (sau khi scale) bị cắt khỏi View
                            val offset = (displayedWidth - previewWidth) / 2

                            // 3. Áp dụng Bù trừ cho tọa độ X của Flutter Rect
                            // Tọa độ crop thực tế = (Tọa độ Flutter + Offset) * Scale

                            val adjustedX = rect.left + offset.coerceAtLeast(0f)

                            // Tính toán vùng crop trong không gian pixel của ảnh chụp
                            val cropX = (adjustedX * uniformScale).toInt().coerceAtLeast(0)
                            val cropY = (rect.top * uniformScale).toInt().coerceAtLeast(0)

                            // Chiều rộng và chiều cao cũng nhân với uniformScale
                            val cropW = (rect.width() * uniformScale).toInt()
                            val cropH = (rect.height() * uniformScale).toInt()

                            // 4. Điều chỉnh kích thước crop để không vượt quá ranh giới ảnh
                            val finalCropW = cropW.coerceAtMost(finalBitmapWidth.toInt() - cropX)
                            val finalCropH = cropH.coerceAtMost(finalBitmapHeight.toInt() - cropY)

                            val cropped = Bitmap.createBitmap(rotatedBitmap, cropX, cropY, finalCropW, finalCropH)
                            rotatedBitmap.recycle()
                            // ... (Lưu file và trả kết quả)
                            val croppedFile = File(activity.cacheDir, "cropped_${System.currentTimeMillis()}.jpg")
                            FileOutputStream(croppedFile).use { out ->
                                cropped.compress(Bitmap.CompressFormat.JPEG, 90, out)
                            }


                            cropped.recycle()

                            val resultMap = hashMapOf<String, String>(
                                "original" to originalFile.absolutePath,
                                "cropped" to croppedFile.absolutePath
                            )
                            result.success(resultMap)

                        } else {
                            // ... (xử lý lỗi)
                        }
                    } catch (e: Exception) {
                        // ... (xử lý lỗi)
                        Log.e(e.toString(), "onCaptureSuccess: ${e.message}")
                    } finally {
                        // ...
                    }
                }
                // ... (onError)
            })
    }

    override fun getView(): View = previewView
    override fun dispose() {
        cameraExecutor.shutdown()
        cameraProvider?.unbindAll()
    }
}
