import SwiftUI

// MARK: – Ergebnisansicht

struct ResultsView: View {
    let result: AnalysisResult
    @ObservedObject var viewModel: PlantCheckViewModel

    var body: some View {
        VStack(spacing: 16) {

            SuitabilityHeaderView(result: result)

            BegruendungCard(text: result.begruendung)

            if !result.pflegeHinweise.isEmpty {
                PflegeHinweiseView(hinweise: result.pflegeHinweise)
            }

            if result.suitability == .nicht_empfohlen,
               !result.alternativPflanzen.isEmpty {
                AlternativPflanzenView(
                    pflanzen: result.alternativPflanzen,
                    viewModel: viewModel
                )
            }

            // Neue Pflanze prüfen
            Button {
                withAnimation {
                    viewModel.resetAnalysis()
                    viewModel.plantInput = ""
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Neue Pflanze prüfen")
                        .fontWeight(.medium)
                }
                .foregroundStyle(AppColors.primary)
                .padding(.vertical, 13)
                .frame(maxWidth: .infinity)
                .background(AppColors.accent.opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: 13))
                .overlay(RoundedRectangle(cornerRadius: 13)
                    .stroke(AppColors.accent.opacity(0.5), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: – Eignungs-Header

struct SuitabilityHeaderView: View {
    let result: AnalysisResult

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(result.suitability.color.opacity(0.14))
                    .frame(width: 68, height: 68)
                Image(systemName: result.suitability.icon)
                    .font(.system(size: 32))
                    .foregroundStyle(result.suitability.color)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(result.pflanzeName)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppColors.text)

                Text(result.pflanzeLatein)
                    .font(.subheadline)
                    .italic()
                    .foregroundStyle(AppColors.textSecondary)

                HStack(spacing: 6) {
                    Circle()
                        .fill(result.suitability.color)
                        .frame(width: 8, height: 8)
                    Text(result.suitability.displayName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(result.suitability.color)
                }
            }

            Spacer()
        }
        .padding(18)
        .background(result.suitability.color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18)
            .stroke(result.suitability.color.opacity(0.28), lineWidth: 1.5))
    }
}

// MARK: – Begründungskarte

struct BegruendungCard: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "text.bubble.fill")
                    .foregroundStyle(AppColors.accent)
                Text("Begründung")
                    .font(.headline)
                    .foregroundStyle(AppColors.text)
                Spacer()
            }

            Text(text)
                .font(.body)
                .foregroundStyle(AppColors.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: AppColors.primary.opacity(0.06), radius: 10, y: 3)
    }
}

// MARK: – Pflegehinweise

struct PflegeHinweiseView: View {
    let hinweise: [PflegeHinweis]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "list.clipboard.fill")
                    .foregroundStyle(AppColors.accent)
                Text("Pflegehinweise")
                    .font(.headline)
                    .foregroundStyle(AppColors.text)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)

            VStack(spacing: 6) {
                ForEach(hinweise, id: \.kategorie) { hinweis in
                    PflegeHinweisRow(hinweis: hinweis)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 14)
        }
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: AppColors.primary.opacity(0.06), radius: 10, y: 3)
    }
}

struct PflegeHinweisRow: View {
    let hinweis: PflegeHinweis
    @State private var expanded = false

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                expanded.toggle()
            }
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(iconColor.opacity(0.15))
                            .frame(width: 38, height: 38)
                        Image(systemName: iconName)
                            .font(.system(size: 16))
                            .foregroundStyle(iconColor)
                    }

                    Text(hinweis.kategorie)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.text)

                    Spacer()

                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                }
                .padding(12)

                if expanded {
                    Text(hinweis.tipp)
                        .font(.subheadline)
                        .foregroundStyle(AppColors.text)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 14)
                        .padding(.bottom, 14)
                        .padding(.top, 2)
                }
            }
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private var iconName: String {
        let k = hinweis.kategorie.lowercased()
        if k.contains("bewässerung") || k.contains("wasser") { return "drop.fill" }
        if k.contains("sonne")  || k.contains("licht")       { return "sun.max.fill" }
        if k.contains("boden")  || k.contains("erde")        { return "mountain.2.fill" }
        if k.contains("winter") || k.contains("frost")       { return "snowflake" }
        if k.contains("dünger") || k.contains("nährstoff")   { return "leaf.arrow.circlepath" }
        if k.contains("schnitt")|| k.contains("pflege")      { return "scissors" }
        return "sparkles"
    }

    private var iconColor: Color {
        let k = hinweis.kategorie.lowercased()
        if k.contains("bewässerung") || k.contains("wasser") { return .blue }
        if k.contains("sonne")  || k.contains("licht")       { return .orange }
        if k.contains("boden")  || k.contains("erde")        { return Color(hex: "#8B5E3C") }
        if k.contains("winter") || k.contains("frost")       { return .cyan }
        return AppColors.accent
    }
}

// MARK: – Alternativpflanzen

struct AlternativPflanzenView: View {
    let pflanzen: [AlternativPflanze]
    @ObservedObject var viewModel: PlantCheckViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "arrow.triangle.branch")
                    .foregroundStyle(AppColors.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Empfohlene Alternativen")
                        .font(.headline)
                        .foregroundStyle(AppColors.text)
                    Text("Diese Pflanzen eignen sich besser für Ihren Standort:")
                        .font(.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }
                Spacer()
            }

            VStack(spacing: 8) {
                ForEach(pflanzen) { pflanze in
                    AlternativPflanzeChip(pflanze: pflanze) {
                        viewModel.selectAlternativPlant(pflanze)
                    }
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: AppColors.primary.opacity(0.06), radius: 10, y: 3)
    }
}

struct AlternativPflanzeChip: View {
    let pflanze: AlternativPflanze
    let onTap: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: "leaf.circle.fill")
                    .font(.title3)
                    .foregroundStyle(AppColors.primary)

                VStack(alignment: .leading, spacing: 2) {
                    Text(pflanze.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.primary)
                    Text(pflanze.latein)
                        .font(.caption)
                        .italic()
                        .foregroundStyle(AppColors.textSecondary)
                }

                Spacer()

                HStack(spacing: 4) {
                    Text("Prüfen")
                        .font(.caption.weight(.medium))
                    Image(systemName: "arrow.right")
                        .font(.caption)
                }
                .foregroundStyle(AppColors.accent)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(AppColors.accent.opacity(isPressed ? 0.25 : 0.12))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(AppColors.accent.opacity(0.45), lineWidth: 1))
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.easeInOut(duration: 0.1)) { isPressed = true } }
                .onEnded   { _ in withAnimation(.easeInOut(duration: 0.15)) { isPressed = false } }
        )
    }
}
