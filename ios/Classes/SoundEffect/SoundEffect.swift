//
//  AudioManager.swift
//  Runner
//
//  Created by dev01.oneship.app on 13/12/25.
//

import AVFoundation

class SoundEffect: NSObject {
    static var player: AVAudioPlayer?
    
    static func playSound(path: String) {
        let url = URL(fileURLWithPath: path)
        player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        player?.play()
    }
}
