//
//  CameraPreviewQRFactory.swift
//  Runner
//
//  Created by dev01.oneship.app on 14/11/25.
//


class CameraPreviewQRFactory: NSObject, FlutterPlatformViewFactory {
    private var cameraView: CameraPreviewQRView?
    private let messenger: FlutterBinaryMessenger

    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }

    func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        let camera = (args as? [String: Any])?["camera"] as? String ?? "back"
        cameraView = CameraPreviewQRView(frame: frame, camera: camera, messenger: messenger)
        return cameraView!
    }

    func disposeView() {
        cameraView?.disposeCamera()
        cameraView = nil
    }
    
    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}
