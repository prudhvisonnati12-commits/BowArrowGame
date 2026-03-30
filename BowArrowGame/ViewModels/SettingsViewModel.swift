import Foundation
import SwiftUI

@MainActor
final class SettingsViewModel: ObservableObject {
    @AppStorage("isMuted") var isMuted: Bool = false
    @AppStorage("volumeLevel") var volumeLevel: Double = 0.7
    @AppStorage("languageCode") var languageCode: String = "en"
    @AppStorage("player1AvatarId") var player1AvatarId: String = "default"
    @AppStorage("player2AvatarId") var player2AvatarId: String = "man"
    @AppStorage("player1Name") var player1Name: String = ""
    @AppStorage("player2Name") var player2Name: String = ""

    var volumePercentText: String {
        let percent = Int((isMuted ? 0 : volumeLevel) * 100)
        return "\(percent)%"
    }
}
