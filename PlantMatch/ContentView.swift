import SwiftUI

// MARK: – Root View

struct ContentView: View {
    @StateObject private var viewModel = PlantCheckViewModel()

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            BotanicalBackground().ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    AppHeaderView()
                        .padding(.top, 64)
                        .padding(.bottom, 28)

                    VStack(spacing: 18) {
                        AddressInputView(viewModel: viewModel)

                        if viewModel.locationData != nil {
                            PlantInputView(viewModel: viewModel)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .bottom).combined(with: .opacity),
                                    removal:   .opacity
                                ))
                        }

                        if viewModel.isAnalyzing {
                            AnalysisLoadingView()
                                .transition(.opacity)
                        }

                        if let result = viewModel.analysisResult {
                            ResultsView(result: result, viewModel: viewModel)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .bottom).combined(with: .opacity),
                                    removal:   .opacity
                                ))
                        }

                        if let error = viewModel.errorMessage {
                            ErrorBannerView(message: error) {
                                viewModel.errorMessage = nil
                            }
                            .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 48)
                }
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.82), value: viewModel.locationData != nil)
        .animation(.spring(response: 0.5, dampingFraction: 0.82), value: viewModel.analysisResult != nil)
        .animation(.easeInOut(duration: 0.3),                      value: viewModel.isAnalyzing)
        .animation(.easeInOut(duration: 0.25),                     value: viewModel.errorMessage != nil)
    }
}

// MARK: – App Header

struct AppHeaderView: View {
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.12))
                    .frame(width: 88, height: 88)
                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(AppColors.primary)
                    .shadow(color: AppColors.primary.opacity(0.25), radius: 10, y: 5)
            }

            Text("PlantMatch")
                .font(.system(size: 34, weight: .bold, design: .serif))
                .foregroundStyle(AppColors.primary)

            Text("Finde die perfekte Pflanze für deinen Standort")
                .font(.subheadline)
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: – Botanischer Hintergrund

struct BotanicalBackground: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Circle()
                    .fill(AppColors.accent.opacity(0.13))
                    .frame(width: 220, height: 220)
                    .offset(x: geo.size.width - 70, y: -50)
                    .blur(radius: 40)

                Circle()
                    .fill(AppColors.primary.opacity(0.07))
                    .frame(width: 260, height: 260)
                    .offset(x: -90, y: geo.size.height - 110)
                    .blur(radius: 50)

                ForEach(leafPositions(in: geo.size), id: \.0) { item in
                    Image(systemName: "leaf.fill")
                        .font(.system(size: item.2))
                        .foregroundStyle(AppColors.accent.opacity(0.13))
                        .rotationEffect(.degrees(item.3))
                        .position(x: item.0, y: item.1)
                }
            }
        }
    }

    private func leafPositions(in size: CGSize)
        -> [(CGFloat, CGFloat, CGFloat, Double)]
    {
        [
            (size.width * 0.85, size.height * 0.12, 36, 20),
            (size.width * 0.08, size.height * 0.28, 22, -30),
            (size.width * 0.92, size.height * 0.55, 30, 45),
            (size.width * 0.05, size.height * 0.72, 26, -15),
            (size.width * 0.78, size.height * 0.88, 28, 35),
        ]
    }
}

// MARK: – Geteilte Komponenten

struct SectionHeaderView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AppColors.primary)
                .frame(width: 36, height: 36)
                .background(AppColors.accent.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 9))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppColors.text)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }

            Spacer()
        }
    }
}

// MARK: – Fehler-Banner

struct ErrorBannerView: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .font(.title3)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppColors.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(AppColors.textSecondary)
                    .font(.title3)
            }
        }
        .padding(16)
        .background(Color.orange.opacity(0.11))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14)
            .stroke(Color.orange.opacity(0.35), lineWidth: 1))
    }
}

// MARK: – Lade-Ansicht

struct AnalysisLoadingView: View {
    @State private var angle: Double = 0

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .stroke(AppColors.accent.opacity(0.3), lineWidth: 3)
                    .frame(width: 54, height: 54)

                Circle()
                    .trim(from: 0, to: 0.72)
                    .stroke(AppColors.primary,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 54, height: 54)
                    .rotationEffect(.degrees(angle))
                    .onAppear {
                        withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) {
                            angle = 360
                        }
                    }

                Image(systemName: "leaf.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(AppColors.accent)
            }

            VStack(spacing: 4) {
                Text("Pflanze wird analysiert …")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.text)

                Text("PlantMatch fragt die KI nach der Pflanzeneignung")
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: AppColors.primary.opacity(0.08), radius: 14, y: 4)
    }
}
