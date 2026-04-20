//
//  CameraManager.swift
//  Runner
//
//  Created by vietphatho on 11/11/25.
//

import AVFoundation
import UIKit
import Flutter

class CameraPhotoManager: NSObject {
    var captureSession: AVCaptureSession?
    var photoOutput: AVCapturePhotoOutput?
    weak var previewView: CameraPreviewUIView?
    var photoProcessors: [PhotoCaptureProcessor] = []

    var currentCamera: AVCaptureDevice.Position = .back

    init(previewView: CameraPreviewUIView, camera: AVCaptureDevice.Position = .back) {
        super.init()
        self.previewView = previewView
        self.currentCamera = camera
        self.startCamera()
    }

    func startCamera() {
        guard let previewView = self.previewView else {
            NSLog("Native: no preview set")
            return
        }
        setupCamera(previewView: previewView, camera: currentCamera)
    }

    private func setupCamera(previewView: CameraPreviewUIView, camera: AVCaptureDevice.Position) {
        
        if let session = captureSession, session.isRunning {
            session.stopRunning()
        }
        captureSession = nil
        photoOutput = nil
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
            self.photoOutput = output

            let previewLayer = AVCaptureVideoPreviewLayer(session: session)
            previewLayer.videoGravity = .resizeAspect
            previewLayer.frame = previewView.bounds

            DispatchQueue.main.async {
                previewView.layer.sublayers?.removeAll(where: { $0 is AVCaptureVideoPreviewLayer })
                previewView.layer.addSublayer(previewLayer)
                previewView.previewLayer = previewLayer

                DispatchQueue.global(qos: .userInitiated).async {
                    session.startRunning()
                }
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
        photoOutput = nil
    }

    // Take photo
    func takePhoto(args: [String: Any]?, result: @escaping FlutterResult) {
        guard let session = captureSession, let output = photoOutput else {
            result(FlutterError(code: "NO_OUTPUT", message: "Camera not ready", details: nil))
            return
        }

        if !session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                session.startRunning()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    self.takePhoto(args: args, result: result)
                }
            }
            return
        }

        let settings = AVCapturePhotoSettings()
        let processor = PhotoCaptureProcessor(result: result, cropArgs: args)
        photoProcessors.append(processor)
        processor.onFinish = { [weak self] in
            if let index = self?.photoProcessors.firstIndex(where: { $0 === processor }) {
                self?.photoProcessors.remove(at: index)
            }
        }

        output.capturePhoto(with: settings, delegate: processor)
    }
}
