import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("mute", isOn: $viewModel.isMuted)
                        .accessibilityIdentifier("MuteToggle")
                        .accessibilityHint(Text("mute_hint"))

                    HStack {
                        Text("volume")
                        Slider(value: $viewModel.volumeLevel, in: 0...1, step: 0.05)
                            .disabled(viewModel.isMuted)
                            .accessibilityIdentifier("VolumeSlider")
                            .accessibilityValue(Text(viewModel.volumePercentText))
                        Text(viewModel.volumePercentText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(width: 48, alignment: .trailing)
                    }
                }

                Section {
                    Picker("language", selection: $viewModel.languageCode) {
                        Text("language_english").tag("en")
                        Text("language_spanish").tag("es")
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("LanguagePicker")
                }

                Section {
                    NavigationLink {
                        HelpView()
                    } label: {
                        Label("help", systemImage: "questionmark.circle")
                    }
                    .accessibilityIdentifier("HelpButton")
                }
            }
            .navigationTitle(Text("settings"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct HelpView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("help_title")
                    .font(.title2.bold())

                Text("help_body")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
        }
        .navigationTitle(Text("help"))
    }
}
