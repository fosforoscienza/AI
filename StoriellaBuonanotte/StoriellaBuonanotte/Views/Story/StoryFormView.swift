import SwiftUI

struct StoryFormView: View {
    @Binding var request: StoryRequest
    let onGenerate: () -> Void

    @State private var hasAPIKey: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerView

                if !hasAPIKey {
                    apiKeyWarning
                }

                formFields

                generateButton
            }
            .padding()
        }
        .navigationTitle("Storiella della Buonanotte")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            hasAPIKey = (try? KeychainService.load()) != nil
        }
    }

    private var headerView: some View {
        VStack(spacing: 8) {
            Text("🌙")
                .font(.system(size: 60))
            Text("Crea la tua storia magica")
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .padding(.top, 8)
    }

    private var apiKeyWarning: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            Text("Inserisci la tua API key Anthropic nelle Impostazioni per generare storie.")
                .font(.subheadline)
                .foregroundColor(.orange)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }

    private var formFields: some View {
        VStack(spacing: 16) {
            InputField(
                title: "Protagonista",
                placeholder: "Es: Sofia, un draghetto timido…",
                systemImage: "person.fill",
                text: $request.protagonista
            )
            InputField(
                title: "Antagonista",
                placeholder: "Es: la strega del bosco…",
                systemImage: "theatermask.and.paintbrush.fill",
                text: $request.antagonista
            )
            InputField(
                title: "Luogo",
                placeholder: "Es: un castello tra le nuvole…",
                systemImage: "map.fill",
                text: $request.luogo
            )
            InputField(
                title: "Oggetto Magico",
                placeholder: "Es: uno zaino che parla…",
                systemImage: "sparkles",
                text: $request.oggettoMagico
            )
            StylePicker(selectedStyle: $request.stile)
        }
    }

    private var generateButton: some View {
        Button(action: onGenerate) {
            HStack {
                Image(systemName: "wand.and.stars")
                Text("Genera la storia")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(request.isValid && hasAPIKey ? Color.indigo : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(16)
        }
        .disabled(!request.isValid || !hasAPIKey)
        .padding(.bottom, 8)
    }
}

// MARK: - InputField

struct InputField: View {
    let title: String
    let placeholder: String
    let systemImage: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
            TextField(placeholder, text: $text)
                .padding(12)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(10)
        }
    }
}

// MARK: - StylePicker

struct StylePicker: View {
    @Binding var selectedStyle: StoryStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Stile della storia", systemImage: "paintbrush.pointed.fill")
                .font(.subheadline.weight(.semibold))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 10) {
                ForEach(StoryStyle.allCases) { style in
                    StyleButton(style: style, isSelected: selectedStyle == style) {
                        selectedStyle = style
                    }
                }
            }
        }
    }
}

struct StyleButton: View {
    let style: StoryStyle
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(style.emoji)
                    .font(.title2)
                Text(style.displayName)
                    .font(.caption.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? Color.indigo : Color(.secondarySystemBackground))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.indigo : Color.clear, lineWidth: 2)
            )
        }
    }
}
