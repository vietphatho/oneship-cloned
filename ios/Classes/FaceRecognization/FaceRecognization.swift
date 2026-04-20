//
//  FaceRecognization.swift
//  Runner
//
//  Created by vietphatho on 13/11/25.
//

import UIKit
import Flutter
import MLKitVision
import MLKitFaceDetection

class FaceRecognization: NSObject {
    func detectFace(from imagePath: String, result: @escaping FlutterResult) {
        let imageURL = URL(fileURLWithPath: imagePath)
        guard let uiImage = UIImage(contentsOfFile: imageURL.path) else {
          result(FlutterError(code: "FILE_ERROR", message: "Cannot load image", details: nil))
          return
        }

        let visionImage = VisionImage(image: uiImage)
        visionImage.orientation = uiImage.imageOrientation

        let options = FaceDetectorOptions()
        options.performanceMode = .fast
        options.landmarkMode = .none
        options.classificationMode = .none
        options.contourMode = .none

        let faceDetector = FaceDetector.faceDetector(options: options)

        faceDetector.process(visionImage) { faces, error in
          if let error = error {
            result(FlutterError(code: "FACE_DETECT_ERROR", message: error.localizedDescription, details: nil))
            return
          }

          let hasFace = (faces?.count ?? 0) == 1
          result(hasFace)
        }
      }
}
