import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @State private var showKey = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        if viewModel.hasStoredKey {
                            HStack {
                                Text(viewModel.maskedKey)
                                    .font(.system(.body, design: .monospaced))
                                    .foregroundColor(.secondary)
                                Spacer()
                                Button(role: .destructive) {
                                    viewModel.deleteAPIKey()
                                } label: {
                                    Image(systemName: "trash")
                                }
                            }
                            .padding(.vertical, 4)
                        }

                        HStack {
                            Group {
                                if showKey {
                                    TextField("sk-ant-...", text: $viewModel.apiKeyInput)
                                } else {
                                    SecureField("sk-ant-...", text: $viewModel.apiKeyInput)
                                }
                            }
                            .font(.system(.body, design: .monospaced))
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)

                            Button {
                                showKey.toggle()
                            } label: {
                                Image(systemName: showKey ? "eye.slash" : "eye")
                                    .foregroundColor(.secondary)
                            }
                        }

                        if let error = viewModel.errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                        }

                        if viewModel.isSaved {
                            Label("API key salvata con successo!", systemImage: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(.green)
                        }

                        Button(action: viewModel.saveAPIKey) {
                            Text("Salva API Key")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.apiKeyInput.isEmpty)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("API Key Anthropic")
                } footer: {
                    Text("Ottieni la tua API key su console.anthropic.com. La chiave viene salvata in modo sicuro nel Keychain del dispositivo.")
                }

                Section("Informazioni") {
                    LabeledContent("Modello", value: "claude-sonnet-4-5")
                    LabeledContent("Versione App", value: "1.0.0")
                }
            }
            .navigationTitle("Impostazioni")
        }
    }
}
