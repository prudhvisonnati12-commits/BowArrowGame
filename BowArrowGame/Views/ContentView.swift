import SwiftUI

struct ContentView: View {
    @StateObject private var gameViewModel = GameViewModel()
    @StateObject private var settingsViewModel = SettingsViewModel()
    @State private var isInGame = false
    @State private var isSettingsPresented = false
    @State private var isLeaderboardPresented = false
    @State private var isAvatarPresented = false
    @State private var showNameAlert = false

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let topInset = proxy.safeAreaInsets.top
            let bottomInset = proxy.safeAreaInsets.bottom

            ZStack {
                if isInGame {
                    GameView(
                        viewModel: gameViewModel,
                        size: size,
                        topInset: topInset,
                        bottomInset: bottomInset,
                        onOpenSettings: { isSettingsPresented = true },
                        onShowLeaderboard: { isLeaderboardPresented = true }
                    )
                } else {
                    HomeView(
                        onStart: {
                            let p1 = settingsViewModel.player1Name.trimmingCharacters(in: .whitespacesAndNewlines)
                            let p2 = settingsViewModel.player2Name.trimmingCharacters(in: .whitespacesAndNewlines)
                            if p1.isEmpty || p2.isEmpty {
                                showNameAlert = true
                                isAvatarPresented = true
                                return
                            }
                            isInGame = true
                            gameViewModel.start()
                        },
                        onOpenSettings: { isSettingsPresented = true },
                        onOpenAvatars: {
                            showNameAlert = false
                            isAvatarPresented = true
                        }
                    )
                }
            }
            .sheet(isPresented: $isSettingsPresented) {
                SettingsView(viewModel: settingsViewModel)
            }
            .sheet(isPresented: $isAvatarPresented) {
                AvatarSelectionView(settingsViewModel: settingsViewModel, showNameAlert: $showNameAlert)
            }
            .fullScreenCover(isPresented: $isLeaderboardPresented) {
                LeaderboardView(
                    player1Score: gameViewModel.player1Score,
                    player2Score: gameViewModel.player2Score,
                    player1AvatarId: settingsViewModel.player1AvatarId,
                    player2AvatarId: settingsViewModel.player2AvatarId,
                    player1Name: settingsViewModel.player1Name,
                    player2Name: settingsViewModel.player2Name,
                    onBackToHome: {
                        gameViewModel.stop()
                        isInGame = false
                        isLeaderboardPresented = false
                    },
                    onPlayAgain: {
                        gameViewModel.start()
                        isInGame = true
                        isLeaderboardPresented = false
                    }
                )
            }
            .environment(\.locale, Locale(identifier: settingsViewModel.languageCode))
            .onAppear {
                gameViewModel.setSize(size)
            }
            .onChange(of: size) { newSize in
                gameViewModel.setSize(newSize)
            }
            .onChange(of: gameViewModel.isGameOver) { isGameOver in
                if isGameOver {
                    isLeaderboardPresented = true
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
