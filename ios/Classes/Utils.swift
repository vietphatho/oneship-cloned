//
//  Utils.swift
//  Runner
//
//  Created by dev01.oneship.app on 19/11/25.
//

class Utils {
    static func openDialer(phoneNumber: String) {
        if let url = URL(string: "tel://\(phoneNumber)"),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    static func getAppVersion() -> String? {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        return version
    }
}
