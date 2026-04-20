//
//  CameraPreviewQRUIView.swift
//  Runner
//
//  Created by dev01.oneship.app on 14/11/25.
//

import Flutter
import UIKit
import AVFoundation

class CameraPreviewQRUIView: UIView {
    var previewLayer: AVCaptureVideoPreviewLayer?

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = self.bounds
    }
}
