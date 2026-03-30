import XCTest
import SnapshotTesting
import SwiftUI
@testable import BowArrowGame

final class LeaderboardSnapshotTests: XCTestCase {
    func testLeaderboardSnapshot() {
        let view = LeaderboardView(
            player1Score: 80,
            player2Score: 55,
            player1AvatarId: "man1",
            player2AvatarId: "man3",
            player1Name: "Aarav",
            player2Name: "Maya",
            onBackToHome: {},
            onPlayAgain: {}
        )

        let hosting = UIHostingController(rootView: view)
        hosting.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)

        assertSnapshot(matching: hosting, as: .image(on: .iPhone13))
    }

    func testHomeSnapshot() {
        let view = HomeView(onStart: {}, onOpenSettings: {}, onOpenAvatars: {})
        let hosting = UIHostingController(rootView: view)
        hosting.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)

        assertSnapshot(matching: hosting, as: .image(on: .iPhone13))
    }

    func testSettingsSnapshot() {
        let viewModel = SettingsViewModel()
        let view = SettingsView(viewModel: viewModel)
        let hosting = UIHostingController(rootView: view)
        hosting.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)

        assertSnapshot(matching: hosting, as: .image(on: .iPhone13))
    }
}
