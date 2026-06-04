import Foundation
import Combine

@MainActor
final class PlantCheckViewModel: ObservableObject {

    // MARK: – Published

    @Published var addressInput: String  = ""
    @Published var plantInput: String    = ""
    @Published var locationData: LocationData?
    @Published var analysisResult: AnalysisResult?
    @Published var isGeocodingAddress: Bool = false
    @Published var isAnalyzing: Bool        = false
    @Published var errorMessage: String?

    // MARK: – Services

    private let geocodingService = GeocodingService()
    private let claudeService    = ClaudeAPIService()

    // MARK: – Computed

    var canAnalyze: Bool {
        locationData != nil && !plantInput.trimmingCharacters(in: .whitespaces).isEmpty
    }

    // MARK: – Actions

    func resolveAddress() async {
        let trimmed = addressInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Bitte geben Sie eine Adresse ein."
            return
        }

        isGeocodingAddress = true
        errorMessage       = nil

        do {
            locationData   = try await geocodingService.geocode(address: trimmed)
            // Vorherige Analyse zurücksetzen wenn neue Adresse
            analysisResult = nil
        } catch {
            errorMessage = error.localizedDescription
        }

        isGeocodingAddress = false
    }

    func analyzePlant() async {
        guard let location = locationData else {
            errorMessage = "Bitte ermitteln Sie zuerst einen Standort."
            return
        }

        let trimmed = plantInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Bitte geben Sie einen Pflanzennamen ein."
            return
        }

        isAnalyzing    = true
        analysisResult = nil
        errorMessage   = nil

        do {
            analysisResult = try await claudeService.analyzePlant(
                plantName: trimmed,
                location:  location
            )
        } catch {
            errorMessage = error.localizedDescription
        }

        isAnalyzing = false
    }

    func selectAlternativPlant(_ plant: AlternativPflanze) {
        plantInput     = plant.name
        analysisResult = nil
        Task {
            await analyzePlant()
        }
    }

    func resetAnalysis() {
        analysisResult = nil
        errorMessage   = nil
    }

    func resetAll() {
        addressInput   = ""
        plantInput     = ""
        locationData   = nil
        analysisResult = nil
        errorMessage   = nil
    }
}
