//
//  CameraPreviewView.swift
//  Runner
//
//  Created by vietphatho on 11/11/25.
//

import AVFoundation

class CameraPreviewView: NSObject, FlutterPlatformView {
    private let previewView: CameraPreviewUIView
    private let cameraManager: CameraPhotoManager

    init(frame: CGRect, camera: String) {
        previewView = CameraPreviewUIView(frame: frame)
        let position: AVCaptureDevice.Position = (camera == "front") ? .front : .back
        cameraManager = CameraPhotoManager(previewView: previewView, camera: position)
        super.init()
    }

    func view() -> UIView { return previewView }

    deinit {
        cameraManager.stopCamera()
    }

    func takePhoto(args: [String: Any]?, result: @escaping FlutterResult) {
        cameraManager.takePhoto(args: args, result: result)
    }

    func disposeCamera() {
        cameraManager.stopCamera()
    }
}
