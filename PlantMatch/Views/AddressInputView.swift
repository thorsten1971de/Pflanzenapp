import SwiftUI

struct AddressInputView: View {
    @ObservedObject var viewModel: PlantCheckViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            SectionHeaderView(
                icon:     "mappin.circle.fill",
                title:    "Standort",
                subtitle: "Wo soll die Pflanze wachsen?"
            )

            // Eingabefeld
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppColors.textSecondary)

                TextField("Straße, Ort, Land …", text: $viewModel.addressInput)
                    .focused($focused)
                    .font(.body)
                    .foregroundStyle(AppColors.text)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .onSubmit { submitAddress() }

                if !viewModel.addressInput.isEmpty {
                    Button {
                        viewModel.addressInput = ""
                        viewModel.locationData = nil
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
                    .stroke(focused ? AppColors.primary : AppColors.accent.opacity(0.45), lineWidth: 1.5)
            )
            .animation(.easeInOut(duration: 0.2), value: focused)

            // Button
            Button(action: submitAddress) {
                HStack(spacing: 8) {
                    if viewModel.isGeocodingAddress {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                            .scaleEffect(0.82)
                    } else {
                        Image(systemName: "location.magnifyingglass")
                    }
                    Text(viewModel.isGeocodingAddress
                         ? "Standort wird ermittelt …"
                         : "Standort ermitteln")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(buttonBackground)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 13))
            }
            .disabled(viewModel.addressInput.isEmpty || viewModel.isGeocodingAddress)

            // Ergebniskarte
            if let location = viewModel.locationData {
                LocationInfoCard(location: location)
                    .transition(.scale(scale: 0.97).combined(with: .opacity))
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.locationData != nil)
            }
        }
        .padding(20)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: AppColors.primary.opacity(0.08), radius: 14, y: 4)
    }

    private var buttonBackground: Color {
        (viewModel.addressInput.isEmpty || viewModel.isGeocodingAddress)
            ? AppColors.primary.opacity(0.45)
            : AppColors.primary
    }

    private func submitAddress() {
        focused = false
        Task { await viewModel.resolveAddress() }
    }
}

// MARK: – Standort-Infokarte

struct LocationInfoCard: View {
    let location: LocationData

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text("Standort gefunden")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.text)
                Spacer()
                Text(location.coordinatesFormatted)
                    .font(.caption2)
                    .foregroundStyle(AppColors.textSecondary)
            }

            Divider().background(AppColors.accent.opacity(0.35))

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 10
            ) {
                LocationDetailItem(icon: "mappin.and.ellipse",
                                   label: "Ort",
                                   value: location.locationDescription)
                LocationDetailItem(icon: "globe.europe.africa.fill",
                                   label: "Land",
                                   value: location.country)
                LocationDetailItem(icon: "thermometer.medium",
                                   label: "Ø Temperatur",
                                   value: String(format: "%.1f °C",
                                                 location.averageAnnualTemperatureCelsius))
                LocationDetailItem(icon: "cloud.rain.fill",
                                   label: "Niederschlag",
                                   value: "\(location.averageAnnualRainfallMM) mm/Jahr")
                LocationDetailItem(icon: "snowflake",
                                   label: "Letzter Frost",
                                   value: location.lastSpringFrostApprox)
                LocationDetailItem(icon: "sun.max.fill",
                                   label: "Erster Frost",
                                   value: location.firstAutumnFrostApprox)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Klimazone")
                    .font(.caption2)
                    .foregroundStyle(AppColors.textSecondary)
                Text(location.climateZone)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppColors.primary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.accent.opacity(0.16))
            .clipShape(RoundedRectangle(cornerRadius: 9))

            HStack(spacing: 6) {
                Image(systemName: "thermometer.snowflake")
                    .font(.caption)
                    .foregroundStyle(AppColors.accent)
                Text("USDA-Härtezone: \(location.usdaHardnessZone)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
        .padding(14)
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 13))
    }
}

// MARK: – Detail-Item

struct LocationDetailItem: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundStyle(AppColors.accent)
                .frame(width: 14)
                .padding(.top, 1)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(AppColors.textSecondary)
                Text(value)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppColors.text)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
