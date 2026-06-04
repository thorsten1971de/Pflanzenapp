import SwiftUI

struct PlantInputView: View {
    @ObservedObject var viewModel: PlantCheckViewModel
    @FocusState private var focused: Bool

    private let examplePlants = [
        "Lavendel", "Tomate", "Rose", "Oleander", "Bambus",
        "Buddleja davidii", "Hydrangea macrophylla", "Lavandula angustifolia",
        "Hibiscus", "Strahlenanemone"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            SectionHeaderView(
                icon:     "leaf.fill",
                title:    "Pflanze",
                subtitle: "Deutschen oder lateinischen Namen eingeben"
            )

            // Eingabefeld
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppColors.textSecondary)

                TextField("z. B. Lavendel oder Lavandula angustifolia",
                          text: $viewModel.plantInput)
                    .focused($focused)
                    .font(.body)
                    .foregroundStyle(AppColors.text)
                    .submitLabel(.done)
                    .autocorrectionDisabled()
                    .onSubmit { submitAnalysis() }

                if !viewModel.plantInput.isEmpty {
                    Button {
                        viewModel.plantInput = ""
                        viewModel.analysisResult = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 13))
            .overlay(
                RoundedRectangle(cornerRadius: 13)
                    .stroke(focused ? AppColors.primary : AppColors.accent.opacity(0.45),
                            lineWidth: 1.5)
            )
            .animation(.easeInOut(duration: 0.2), value: focused)

            // Beispiel-Chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(examplePlants, id: \.self) { plant in
                        Button {
                            viewModel.plantInput = plant
                            focused = false
                        } label: {
                            Text(plant)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(AppColors.primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(AppColors.accent.opacity(0.18))
                                .clipShape(Capsule())
                                .overlay(Capsule()
                                    .stroke(AppColors.accent.opacity(0.45), lineWidth: 1))
                        }
                    }
                }
                .padding(.horizontal, 2)
            }

            // Analyse-Button
            Button(action: submitAnalysis) {
                HStack(spacing: 8) {
                    if viewModel.isAnalyzing {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                            .scaleEffect(0.82)
                    } else {
                        Image(systemName: "wand.and.stars")
                    }
                    Text(viewModel.isAnalyzing ? "Analysiere …" : "Standort prüfen")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(analyseButtonBg)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 13))
            }
            .disabled(!viewModel.canAnalyze || viewModel.isAnalyzing)
        }
        .padding(20)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: AppColors.primary.opacity(0.08), radius: 14, y: 4)
    }

    private var analyseButtonBg: Color {
        (!viewModel.canAnalyze || viewModel.isAnalyzing)
            ? AppColors.primary.opacity(0.42)
            : AppColors.primary
    }

    private func submitAnalysis() {
        focused = false
        Task { await viewModel.analyzePlant() }
    }
}
