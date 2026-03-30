import SwiftUI

struct HomeView: View {
    let onStart: () -> Void
    let onOpenSettings: () -> Void
    let onOpenAvatars: () -> Void

    var body: some View {
        ZStack {
            StartBackgroundView()

            VStack(spacing: 18) {
                HStack {
                    Spacer()
                    Button(action: onOpenAvatars) {
                        Image(systemName: "person.crop.circle")
                            .font(.title2)
                            .padding(10)
                            .background(.white.opacity(0.9))
                            .foregroundStyle(.black)
                            .clipShape(Circle())
                    }
                    .accessibilityIdentifier("AvatarSelectButton")
                }

                Text("game_title")
                    .font(.system(size: 34, weight: .bold, design: .serif))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)

                Text("start_prompt")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.9))

                HStack(spacing: 14) {
                    Button(action: onStart) {
                        Text("start_game")
                            .font(.headline)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 12)
                            .background(.white)
                            .foregroundStyle(.black)
                            .clipShape(Capsule())
                    }
                    .accessibilityIdentifier("StartButton")
                    .accessibilityHint(Text("start_game_hint"))

                    Button(action: onOpenSettings) {
                        Label("settings", systemImage: "gearshape")
                            .font(.headline)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(.white.opacity(0.9))
                            .foregroundStyle(.black)
                            .clipShape(Capsule())
                    }
                    .accessibilityIdentifier("SettingsButton")
                    .accessibilityHint(Text("settings_hint"))
                }
            }
            .padding(26)
            .background(.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(.white.opacity(0.15), lineWidth: 1)
            )
            .padding(.horizontal, 24)
        }
    }
}
