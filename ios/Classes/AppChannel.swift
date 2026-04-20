//
//  Constants.swift
//  Runner
//
//  Created by dev01.oneship.app on 15/11/25.
//

class AppChannel {
    // View channel
    static let cameraPreviewChannel: String = "channelCameraPreview"
    static let qrCameraPreviewChannel: String = "qrCameraViewChannel"
    
    // Method channel
    static let takePhoto: String = "takePhoto"
    static let disposeCamera: String = "disposeCamera"
    static let textRecognizer: String = "methodTextRecognizer"
    static let faceDetector: String = "methodFaceDetector"
    static let qrScanning: String = "qrScanningChannel"
    static let onQRScanned: String = "onQRCodeScanned"
    static let openDialer: String = "methodOpenDialer"
    static let playSound: String = "playSound"
    static let getAppVersion: String = "getAppVersion"
    static let scanNationalIDQR: String = "scanNationalIDQR"
}
