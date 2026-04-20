package com.onexway.oneship_driver.modules.MethodHandler

import android.content.Context
import android.net.Uri
import android.util.Log
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetectorOptions
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.plugin.common.MethodChannel
import java.io.File

class RecognizedHandler {
    fun textRecognized(context: Context, filePath: String, result: MethodChannel.Result){
        val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        val image = InputImage.fromFilePath(context, Uri.fromFile(File(filePath)))

        recognizer.process(image)
            .addOnSuccessListener { visionText ->
                result.success(visionText.text)
            }
            .addOnFailureListener { e ->
                result.error("OCR_FAILED", e.message, null)
            }
    }

    fun faceDetector(context: Context, filePath: String, result: MethodChannel.Result) {
        try {
            val file = File(filePath)
            val image = InputImage.fromFilePath(context, Uri.fromFile(file))

            val options = FaceDetectorOptions.Builder()
                .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
                .setLandmarkMode(FaceDetectorOptions.LANDMARK_MODE_NONE)
                .setClassificationMode(FaceDetectorOptions.CLASSIFICATION_MODE_NONE)
                .build()

            val detector = FaceDetection.getClient(options)

            detector.process(image)
                .addOnSuccessListener { faces ->
                    Log.d("FaceDetection", "Detected faces: ${faces.size}")

                    when {
                        faces.size == 1 -> {
                            result.success(true)
                        }
                        faces.isEmpty() -> {
                            result.error("FACE_NOT_FOUND", "Expected 1 face, found 0", false)
                        }
                        else -> {
                            result.error("MULTIPLE_FACES", "Expected 1 face, found ${faces.size}", false)
                        }
                    }
                }
                .addOnFailureListener { e ->
                    Log.e("FaceDetection", "Error: ${e.message}", e)
                    result.error("FACE_ERROR", e.message, false)
                }
        } catch (e: Exception) {
            Log.e("FaceDetection", "Exception: ${e.message}", e)
            result.error("FACE_EXCEPTION", e.message, false)
        }
    }

}
