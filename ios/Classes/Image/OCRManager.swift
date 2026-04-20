//
//  OCRManager.swift
//  Runner
//
//  Created by vietphatho on 13/11/25.
//

import UIKit
import Flutter
import MLKitVision
import MLKitTextRecognition

class OCRManager: NSObject {    
    func recognizeText(from imagePath: String, result: @escaping FlutterResult) {
        let imageURL = URL(fileURLWithPath: imagePath)
        guard let uiImage = UIImage(contentsOfFile: imageURL.path) else {
          result(FlutterError(code: "FILE_ERROR", message: "Cannot load image", details: nil))
          return
        }

        let visionImage = VisionImage(image: uiImage)
        visionImage.orientation = uiImage.imageOrientation

        let latinOptions = TextRecognizerOptions()
        let textRecognizer = TextRecognizer.textRecognizer(options: latinOptions)

        textRecognizer.process(visionImage) { visionText, error in
          if let error = error {
            result(FlutterError(code: "OCR_ERROR", message: error.localizedDescription, details: nil))
            return
          }

          guard let visionText = visionText else {
            result("")
            return
          }

          result(visionText.text)
        }
      }
}
