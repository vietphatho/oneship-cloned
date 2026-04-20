//
//  PhotoCaptureProcessor.swift
//  Runner
//
//  Created by vietphatho on 11/11/25.
//

import AVFoundation
import UIKit
import Flutter

class PhotoCaptureProcessor: NSObject, AVCapturePhotoCaptureDelegate {
    let result: FlutterResult
    var onFinish: (() -> Void)?
    let cropArgs: [String: Any]?
    
    init(result: @escaping FlutterResult, cropArgs: [String: Any]?) {
        self.result = result
        self.cropArgs = cropArgs
    }

    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {
        defer { onFinish?() }
        
        if let error = error {
            result(FlutterError(code: "CAPTURE_FAILED", message: error.localizedDescription, details: nil))
            return
        }

        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {
            result(FlutterError(code: "PHOTO_ERROR", message: "Cannot decode photo data", details: nil))
            return
        }
        
        // --- Parse crop info ---
        let previewWidth = cropArgs?["previewWidth"] as? CGFloat ?? 400
        let previewHeight = cropArgs?["previewHeight"] as? CGFloat ?? 300
        let offsetX = cropArgs?["x"] as? CGFloat ?? 0
        let offsetY = cropArgs?["y"] as? CGFloat ?? 0
        let width = cropArgs?["width"] as? CGFloat ?? previewWidth
        let height = cropArgs?["height"] as? CGFloat ?? previewHeight
        
        var finalImage = image

        // --- Crop nếu có thông tin ---
//        if width > 0 && height > 0, let cgImage = image.cgImage {
//            guard let cgImage = image.cgImage else { return }
//            let imageWidth = CGFloat(cgImage.width)
//            let imageHeight = CGFloat(cgImage.height)
//
//            let scale = max(imageWidth / previewWidth, imageHeight / previewHeight)
//            let displayWidth = previewWidth * scale
//            let displayHeight = previewHeight * scale
//
//            // Offset do crop của resizeAspectFill
//            let offsetXInImage = (displayWidth - imageWidth) / 2
//            let offsetYInImage = (displayHeight - imageHeight) / 2
//
//            // Tọa độ crop trong ảnh gốc
//            let cropX = offsetX * scale - offsetXInImage
//            let cropY = offsetY * scale - offsetYInImage
//            let cropWidth = width * scale
//            let cropHeight = height * scale
//
//            var cropRect = CGRect(x: cropX, y: cropY, width: cropWidth, height: cropHeight)
//            cropRect = cropRect.intersection(CGRect(x: 0, y: 0, width: imageWidth, height: imageHeight))
//
//            if let croppedCG = cgImage.cropping(to: cropRect) {
//                finalImage = UIImage(cgImage: croppedCG, scale: image.scale, orientation: image.imageOrientation)
//            }
//        }
 
        let tempDir = NSTemporaryDirectory()
        let fileName = UUID().uuidString + ".jpg"
        let tempPath = (tempDir as NSString).appendingPathComponent(fileName)
        
        if let jpegData = finalImage.jpegData(compressionQuality: 0.9) {
            do {
                try jpegData.write(to: URL(fileURLWithPath: tempPath))
                result([
                    "cropped": tempPath,
                    "width": finalImage.size.width,
                    "height": finalImage.size.height
                ])
            } catch {
                result(FlutterError(code: "SAVE_FAILED", message: error.localizedDescription, details: nil))
            }
        } else {
            result(FlutterError(code: "JPEG_FAILED", message: "Cannot create JPEG data", details: nil))
        }

    }
}

