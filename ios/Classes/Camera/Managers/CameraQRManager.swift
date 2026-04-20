//
//  CameraManager.swift
//  Runner
//
//  Created by vietphatho on 11/11/25.
//

import AVFoundation
import UIKit
import Flutter

class CameraQRManager: NSObject {
    var captureSession: AVCaptureSession?
    weak var previewView: CameraPreviewQRUIView?
    var currentCamera: AVCaptureDevice.Position = .back
    var onQRCodeScanned: ((String) -> Void)?
    
    private var metadataOutput: AVCaptureMetadataOutput?
    private var lastScannedCode: String?

    private var lastScanTime: TimeInterval = 0
    private let scanDelay: TimeInterval = 0.4

    init(previewView: CameraPreviewQRUIView, camera: AVCaptureDevice.Position = .back, onQRCodeScanned: ((String) -> Void)?) {
        super.init()
        self.previewView = previewView
        self.currentCamera = camera
        self.onQRCodeScanned = onQRCodeScanned
        self.startCamera()
    }

    func startCamera() {
        guard let previewView = self.previewView else {
            NSLog("Native: no preview set")
            return
        }
        setupCamera(previewView: previewView, camera: currentCamera)
    }

    private func setupCamera(previewView: CameraPreviewQRUIView, camera: AVCaptureDevice.Position) {
        
        if let session = captureSession, session.isRunning {
            session.stopRunning()
        }
        captureSession = nil
        previewView.previewLayer?.removeFromSuperlayer()
        previewView.previewLayer = nil

        currentCamera = camera

        let session = AVCaptureSession()
        session.sessionPreset = .photo
        captureSession = session

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: camera) else { return }

        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) { session.addInput(input) }

            let output = AVCapturePhotoOutput()
            if session.canAddOutput(output) { session.addOutput(output) }

            let previewLayer = AVCaptureVideoPreviewLayer(session: session)
            previewLayer.videoGravity = .resizeAspectFill
            previewLayer.frame = previewView.bounds

            DispatchQueue.main.async {
                previewView.layer.sublayers?.removeAll(where: { $0 is AVCaptureVideoPreviewLayer })
                previewView.layer.addSublayer(previewLayer)
                previewView.previewLayer = previewLayer

                DispatchQueue.global(qos: .userInitiated).async {
                    session.startRunning()
                }
            }
            
            let metadataOutput = AVCaptureMetadataOutput()
            if session.canAddOutput(metadataOutput) {
                session.addOutput(metadataOutput)
                metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                metadataOutput.metadataObjectTypes = [.qr]
                self.metadataOutput = metadataOutput
            }
            
        } catch {
            print("Error setting up camera: \(error)")
        }
    }

    // Stop camera
    func stopCamera() {
        guard let session = captureSession, session.isRunning else { return }
        session.stopRunning()
        previewView?.previewLayer?.removeFromSuperlayer()
        previewView?.previewLayer = nil
        captureSession = nil
    }
}


extension CameraQRManager: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput,
                        didOutput metadataObjects: [AVMetadataObject],
                        from connection: AVCaptureConnection) {
        let now = CACurrentMediaTime()

        guard now - lastScanTime >= scanDelay else { return }
        
        guard let qrObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let code = qrObject.stringValue else { return }
        
        
        if lastScannedCode == code { return }
        lastScannedCode = code
        lastScanTime = now
        
        NSLog("QR Code: \(code)")
        onQRCodeScanned?(code)
    }
}

