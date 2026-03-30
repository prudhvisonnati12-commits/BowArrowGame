import Foundation
import AVFoundation
import SwiftUI

@MainActor
final class AudioManager {
    static let shared = AudioManager()

    private var hitPlayer: AVAudioPlayer?
    private let isMutedKey = "isMuted"
    private let volumeKey = "volumeLevel"

    private init() {
        prepareHitSound()
    }

    private func prepareHitSound() {
        guard let url = Bundle.main.url(forResource: "Burst_audio", withExtension: "mp3") else { return }
        do {
            hitPlayer = try AVAudioPlayer(contentsOf: url)
            hitPlayer?.prepareToPlay()
        } catch {
            hitPlayer = nil
        }
    }

    func playHit() {
        let isMuted = UserDefaults.standard.bool(forKey: isMutedKey)
        let volume = UserDefaults.standard.double(forKey: volumeKey)
        if isMuted { return }

        if hitPlayer == nil {
            prepareHitSound()
        }
        hitPlayer?.currentTime = 0
        hitPlayer?.volume = Float(volume == 0 ? 0.7 : volume)
        hitPlayer?.play()
    }
}
