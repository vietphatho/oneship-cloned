//
//  CameraPreviewFactory.swift
//  Runner
//
//  Created by vietphatho on 11/11/25.
//

class CameraPreviewFactory: NSObject, FlutterPlatformViewFactory {
    private var cameraView: CameraPreviewView?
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
        cameraView = CameraPreviewView(frame: frame, camera: camera)
        return cameraView!
    }

    func takePhoto(args: [String: Any]?, result: @escaping FlutterResult) {
        cameraView?.takePhoto(args: args, result: result)
    }

    func disposeView() {
        cameraView?.disposeCamera()
        cameraView = nil
    }
    
    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}
