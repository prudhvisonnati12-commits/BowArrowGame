import SwiftUI

struct AvatarSelectionView: View {
    @ObservedObject var settingsViewModel: SettingsViewModel
    @Binding var showNameAlert: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("player_names")
                            .font(.headline)
                            .foregroundStyle(.white)

                        TextField(LocalizedStringKey("player_one_placeholder"), text: $settingsViewModel.player1Name)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(.white.opacity(0.9))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        TextField(LocalizedStringKey("player_two_placeholder"), text: $settingsViewModel.player2Name)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(.white.opacity(0.9))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    AvatarPicker(titleKey: "player_one_avatar", highlightLabelKey: "player_one_short", selection: $settingsViewModel.player1AvatarId)
                    AvatarPicker(titleKey: "player_two_avatar", highlightLabelKey: "player_two_short", selection: $settingsViewModel.player2AvatarId)
                }
                .padding(20)
            }
            .navigationTitle(Text("avatar_select"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("done") {
                        let p1 = settingsViewModel.player1Name.trimmingCharacters(in: .whitespacesAndNewlines)
                        let p2 = settingsViewModel.player2Name.trimmingCharacters(in: .whitespacesAndNewlines)
                        if p1.isEmpty || p2.isEmpty {
                            showNameAlert = true
                            return
                        }
                        dismiss()
                    }
                }
            }
            .alert("name_required_title", isPresented: $showNameAlert) {
                Button("ok", role: .cancel) { }
            } message: {
                Text("name_required_message")
            }
        }
    }
}
