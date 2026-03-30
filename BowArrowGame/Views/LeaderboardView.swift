import SwiftUI

struct LeaderboardView: View {
    let player1Score: Int
    let player2Score: Int
    let player1AvatarId: String
    let player2AvatarId: String
    let player1Name: String
    let player2Name: String
    let onBackToHome: () -> Void
    let onPlayAgain: () -> Void

    private var entries: [LeaderboardEntry] {
        let p1Name = player1Name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? NSLocalizedString("player_name_1", comment: "")
            : player1Name
        let p2Name = player2Name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? NSLocalizedString("player_name_2", comment: "")
            : player2Name

        let players = [
            LeaderboardEntry(name: p1Name, score: player1Score, avatarId: player1AvatarId),
            LeaderboardEntry(name: p2Name, score: player2Score, avatarId: player2AvatarId)
        ]
        return players.sorted { $0.score > $1.score }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.black, Color(red: 0.1, green: 0.1, blue: 0.12)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer(minLength: 12)

                Image("leaderboardHeader")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 260)
                    .padding(.top, 8)
                    .accessibilityHidden(true)

                VStack(spacing: 8) {
                    Text("leaderboard_title")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                    Text("leaderboard_subtitle")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.8))
                }

                VStack(spacing: 12) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        LeaderboardRow(
                            rank: index + 1,
                            name: entry.name,
                            score: entry.score,
                            avatarId: entry.avatarId,
                            isWinner: index == 0 && entry.score > 0
                        )
                    }
                }
                .padding(.horizontal, 24)

                HStack(spacing: 14) {
                    Button(action: onPlayAgain) {
                        Text("play_again")
                            .font(.headline)
                            .padding(.horizontal, 26)
                            .padding(.vertical, 12)
                            .background(.white)
                            .foregroundStyle(.black)
                            .clipShape(Capsule())
                    }
                    .accessibilityIdentifier("LeaderboardPlayAgain")

                    Button(action: onBackToHome) {
                        Text("back_home")
                            .font(.headline)
                            .padding(.horizontal, 26)
                            .padding(.vertical, 12)
                            .background(.white.opacity(0.85))
                            .foregroundStyle(.black)
                            .clipShape(Capsule())
                    }
                    .accessibilityIdentifier("LeaderboardBackHome")
                }

                Spacer(minLength: 20)
            }
            .padding(.top, 50)
        }
    }
}

struct LeaderboardRow: View {
    let rank: Int
    let name: String
    let score: Int
    let avatarId: String
    let isWinner: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(avatarImageName(for: avatarId))
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.3), lineWidth: 1))

            Text(String(format: NSLocalizedString("leaderboard_rank_format", comment: ""), rank))
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 50, alignment: .leading)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(name)
                        .font(.headline)
                        .foregroundStyle(.white)
                    if isWinner {
                        Text("leaderboard_winner")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.yellow.opacity(0.9))
                            .foregroundStyle(.black)
                            .clipShape(Capsule())
                    }
                }
                Text(String(format: NSLocalizedString("leaderboard_score_format", comment: ""), score))
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
            }

            Spacer()
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

struct LeaderboardEntry: Identifiable {
    let id = UUID()
    let name: String
    let score: Int
    let avatarId: String
}

private func avatarImageName(for id: String) -> String {
    avatarOptions.first(where: { $0.id == id })?.imageName ?? "avatar_default"
}
