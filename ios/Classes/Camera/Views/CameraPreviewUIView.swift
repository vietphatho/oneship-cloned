//
//  CameraPreviewUIView.swift
//  Runner
//
//  Created by vietphatho on 11/11/25.
//

import Flutter
import UIKit
import AVFoundation

class CameraPreviewUIView: UIView {
    var previewLayer: AVCaptureVideoPreviewLayer?

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = self.bounds
    }
}
