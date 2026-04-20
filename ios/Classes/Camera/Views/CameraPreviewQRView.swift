//
//  CameraPreviewQRView.swift
//  Runner
//
//  Created by dev01.oneship.app on 14/11/25.
//

import AVFoundation

class CameraPreviewQRView: NSObject, FlutterPlatformView {
    private let previewView: CameraPreviewQRUIView
    private let cameraManager: CameraQRManager

    init(frame: CGRect, camera: String, messenger: FlutterBinaryMessenger) {
        previewView = CameraPreviewQRUIView(frame: frame)
        let position: AVCaptureDevice.Position = (camera == "front") ? .front : .back
        
        let channel = FlutterMethodChannel(name: "channelCameraQR", binaryMessenger: messenger)
        
        cameraManager = CameraQRManager(previewView: previewView, camera: position, onQRCodeScanned: { qr in
            NSLog("Scan QR: \(qr)")
            channel.invokeMethod("onQRCodeScanned", arguments: qr)
        })
        super.init()
    }

    func view() -> UIView { return previewView }

    deinit {
        cameraManager.stopCamera()
    }

    func disposeCamera() {
        cameraManager.stopCamera()
    }
}
