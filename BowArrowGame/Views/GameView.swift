import SwiftUI

struct GameView: View {
    @ObservedObject var viewModel: GameViewModel
    let size: CGSize
    let topInset: CGFloat
    let bottomInset: CGFloat
    let onOpenSettings: () -> Void
    let onShowLeaderboard: () -> Void

    var body: some View {
        ZStack {
            GameBackgroundView()

            ForEach(viewModel.targets) { target in
                TargetView(radius: target.radius)
                    .position(target.position)
            }

            ForEach(viewModel.hitEffects) { effect in
                HitBurstView()
                    .position(effect.position)
            }

            ForEach(viewModel.arrows) { arrow in
                ArrowView()
                    .frame(width: 36, height: 6)
                    .rotationEffect(Angle(radians: arrow.rotation))
                    .position(arrow.position)
            }

            BowView()
                .frame(width: 72, height: 132)
                .position(viewModel.bowPosition(in: size))
                .overlay(alignment: .center) {
                    if viewModel.isAiming {
                        AimLine(start: viewModel.bowPosition(in: size), end: viewModel.aimPoint)
                    }
                }
                .accessibilityHidden(true)

            VStack(spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 12) {
                            StatPill(label: "P1", value: viewModel.player1Score)
                            StatPill(label: "P2", value: viewModel.player2Score)
                        }
                        Text(String(format: NSLocalizedString("turn_format", comment: ""), viewModel.currentPlayer))
                        Text(String(format: NSLocalizedString("time_format", comment: ""), viewModel.timeRemaining))
                    }
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(.black.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .accessibilityElement(children: .combine)

                    Spacer()

                    VStack(spacing: 10) {
                        Button(viewModel.isGameOver ? "restart" : (viewModel.isPaused ? "resume" : "pause")) {
                            viewModel.togglePause()
                        }
                        .font(.headline)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.92))
                        .clipShape(Capsule())
                        .accessibilityIdentifier("PauseButton")

                        if viewModel.isPaused && !viewModel.isGameOver {
                            Button(action: onOpenSettings) {
                                Image(systemName: "gearshape")
                                    .font(.headline)
                                    .padding(10)
                                    .background(.white.opacity(0.92))
                                    .clipShape(Circle())
                            }
                            .accessibilityIdentifier("SettingsButtonInGame")
                            .accessibilityLabel(Text("settings"))
                        }
                    }
                }
                .padding(.top, max(8, topInset + 6))
                .padding(.horizontal, 12)

                Spacer()

                if viewModel.intermissionRemaining > 0 {
                    VStack(spacing: 10) {
                        Text("player_two_ready")
                            .font(.title2.bold())
                        Text(String(format: NSLocalizedString("intermission_format", comment: ""), viewModel.intermissionRemaining))
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .foregroundStyle(.white)
                    .padding(20)
                    .background(.black.opacity(0.75))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.bottom, max(24, bottomInset + 12))
                }

                if viewModel.isGameOver {
                    VStack(spacing: 12) {
                        Text("game_over")
                            .font(.largeTitle.bold())
                        Text("game_over_prompt")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.9))
                        HStack(spacing: 12) {
                            Button(action: {
                                viewModel.start()
                            }) {
                                Text("play_again")
                                    .font(.headline)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(.white)
                                    .foregroundStyle(.black)
                                    .clipShape(Capsule())
                            }
                            .accessibilityIdentifier("PlayAgainButton")

                            Button(action: onShowLeaderboard) {
                                Text("view_leaderboard")
                                    .font(.headline)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(.white.opacity(0.9))
                                    .foregroundStyle(.black)
                                    .clipShape(Capsule())
                            }
                            .accessibilityIdentifier("LeaderboardButton")
                        }
                    }
                    .foregroundStyle(.white)
                    .padding(20)
                    .background(.black.opacity(0.7))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.bottom, max(24, bottomInset + 12))
                }
            }
            .zIndex(2)
            .ignoresSafeArea(edges: .top)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    viewModel.updateAim(with: value.location, in: size)
                }
                .onEnded { _ in
                    viewModel.shoot(in: size)
                }
        )
        .onAppear {
            viewModel.setSize(size)
        }
    }

}
