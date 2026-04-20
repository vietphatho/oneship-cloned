//
//  ScanQRImage.swift
//  Runner
//
//  Created by vietphat on 8/1/26.
//

class ScanQRImage {
    static private func cropTopRightQuarter(image: UIImage) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }
        
        let width = CGFloat(cgImage.width)
        let height = CGFloat(cgImage.height)
        
        let cropRect = CGRect(
            x: width * 0.5,
            y: 0,
            width: width * 0.5,
            height: height * 0.5
        )
        
        guard let croppedCG = cgImage.cropping(to: cropRect) else { return nil }
        return UIImage(cgImage: croppedCG)
    }
    
    static private func resizeImage(_ image: UIImage, scale: CGFloat) -> UIImage {
        let newSize = CGSize(
            width: image.size.width * scale,
            height: image.size.height * scale
        )
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resized = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return resized ?? image
    }
    
    
    static private func enhanceForQR(_ image: UIImage) -> CIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        
        let filters: [(String, [String: Any])] = [
            ("CIColorControls", [
                kCIInputContrastKey: 1.3,
                kCIInputBrightnessKey: 0.0,
                kCIInputSaturationKey: 0.0
            ]),
            ("CISharpenLuminance", [
                kCIInputSharpnessKey: 0.8
            ])
        ]
        
        var output = ciImage
        for (name, params) in filters {
            let filter = CIFilter(name: name)!
            filter.setValue(output, forKey: kCIInputImageKey)
            for (k, v) in params {
                filter.setValue(v, forKey: k)
            }
            output = filter.outputImage!
        }
        
        return output
    }
    
    static private func detectQRCode(from ciImage: CIImage) -> String? {
        let context = CIContext()
        let detector = CIDetector(
            ofType: CIDetectorTypeQRCode,
            context: context,
            options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]
        )
        
        let features = detector?.features(in: ciImage) ?? []
        
        for feature in features {
            if let qr = feature as? CIQRCodeFeature {
                return qr.messageString
            }
        }
        return nil
    }
    
    static func processNationalIdCard(image: UIImage) -> String? {
        guard
            let cropped = cropTopRightQuarter(image: image)
        else { return nil }
        
        let upscaled = resizeImage(cropped, scale: 2.5)
        
        guard
            let enhanced = enhanceForQR(upscaled),
            let result = detectQRCode(from: enhanced)
        else { return nil }
        
        return result
    }
}
