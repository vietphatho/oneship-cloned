import Flutter
import UIKit
import AVFoundation
import UserNotifications


@main
@objc class AppDelegate: FlutterAppDelegate {
  
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Register view
        let controller = window?.rootViewController as! FlutterViewController
        
        let registrar = controller.registrar(forPlugin: "CameraPreview")
        let factory = CameraPreviewFactory(messenger: registrar!.messenger())
        registrar?.register(factory, withId: AppChannel.cameraPreviewChannel)
        
        let qrRegistrar = controller.registrar(forPlugin: "CameraQRScan")
        let cameraQrFactory = CameraPreviewQRFactory(messenger: qrRegistrar!.messenger())
        qrRegistrar?.register(cameraQrFactory, withId: AppChannel.qrCameraPreviewChannel)
        //
        
        GeneratedPluginRegistrant.register(with: self)
        UNUserNotificationCenter.current().delegate = self
        
        // Camera channel
        let channel = FlutterMethodChannel(name: "channelCamera", binaryMessenger: controller.binaryMessenger)
        channel.setMethodCallHandler { [weak factory] call, result in
            guard let factory = factory else { return }
            switch call.method {
            case AppChannel.takePhoto:
                let args = call.arguments as? [String: Any]
                factory.takePhoto(args: args, result: result)
            case AppChannel.disposeCamera:
                factory.disposeView()
                cameraQrFactory.disposeView()
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
        
        // App channel
        let ocrChannel = FlutterMethodChannel(name: "channelApp", binaryMessenger: controller.binaryMessenger)
        ocrChannel.setMethodCallHandler { [weak factory] call, result in
            guard let factory = factory else { return }
            switch call.method {
            case AppChannel.textRecognizer:
                guard let args = call.arguments as? [String: Any],
                      let imagePath = args["path"] as? String else {
                  result(FlutterError(code: "INVALID_ARGS", message: "Missing image path", details: nil))
                  return
                }

                let ocrManager: OCRManager = OCRManager();
                ocrManager.recognizeText(from: imagePath, result: result)
                
            case AppChannel.faceDetector:
                guard let args = call.arguments as? [String: Any],
                      let imagePath = args["path"] as? String else {
                  result(FlutterError(code: "INVALID_ARGS", message: "Missing image path", details: nil))
                  return
                }

                let faceReg: FaceRecognization = FaceRecognization()
                faceReg.detectFace(from: imagePath, result: result)
            case AppChannel.scanNationalIDQR:
                guard
                    let args = call.arguments as? [String: Any],
                    let imagePath = args["imgPath"] as? String,
                    let image = UIImage(contentsOfFile: imagePath)
                else {
                    result(FlutterError(
                        code: "INVALID_ARGS",
                        message: "Invalid image path or cannot load image",
                        details: nil
                    ))
                    return
                }

                let qrDecoded = ScanQRImage.processNationalIdCard(image: image)
                result(qrDecoded)

                
            case AppChannel.openDialer:
                if let args = call.arguments as? [String: Any],
                    let phoneNumber = args["number"] as? String {
                    Utils.openDialer(phoneNumber: phoneNumber)
                    result(nil)
                } else {
                    result(FlutterError(code: "INVALID_ARGUMENT", message: "Số điện thoại không hợp lệ", details: nil))
                }
                
            case AppChannel.playSound:
                guard
                  let args = call.arguments as? [String: Any],
                  let filePath = args["path"] as? String
                else {
                  result(FlutterError(
                    code: "INVALID_ARGS",
                    message: "Missing file name or file extension",
                    details: nil
                  ))
                  return
                }

                SoundEffect.playSound(path: filePath)
                result(nil)
                
            case AppChannel.getAppVersion:
                let version = Utils.getAppVersion()
                result(version ?? "")
            default:
                result(FlutterMethodNotImplemented)
            }
        }
        

        
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    // Khi notification đến trong foreground
    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
            @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .sound, .badge])
        } else {
            // Fallback on earlier versions
        }
    }
}
