import Foundation

// MARK: – Fehler

enum ClaudeAPIError: LocalizedError {
    case apiKeyMissing
    case invalidURL
    case requestFailed(statusCode: Int, message: String)
    case invalidResponse
    case decodingFailed(String)

    var errorDescription: String? {
        switch self {
        case .apiKeyMissing:
            return "API-Schlüssel fehlt. Bitte konfigurieren Sie Ihren Anthropic API-Schlüssel in Config/APIConfig.swift."
        case .invalidURL:
            return "Ungültige API-URL. Bitte prüfen Sie die Konfiguration."
        case .requestFailed(let code, let msg):
            return "API-Anfrage fehlgeschlagen (Code \(code)): \(msg)"
        case .invalidResponse:
            return "Ungültige Antwort vom Server erhalten."
        case .decodingFailed(let detail):
            return "Antwort konnte nicht verarbeitet werden: \(detail)"
        }
    }
}

// MARK: – Service

final class ClaudeAPIService {

    private let systemPrompt = """
        Du bist ein Pflanzenexperte. Der Nutzer kann Pflanzennamen auf Deutsch oder als \
        lateinischen botanischen Namen eingeben. Erkenne beide Varianten zuverlässig und \
        analysiere die Pflanze entsprechend. Antworte ausschließlich mit validem JSON, \
        ohne Markdown, ohne Erklärungen außerhalb des JSON.

        Das JSON muss exakt folgende Struktur haben:
        {
          "suitability": "ideal" | "moeglich" | "nicht_empfohlen",
          "pflanzeName": "Deutscher Name der Pflanze",
          "pflanzeLatein": "Botanischer Lateinname",
          "begruendung": "Ausführliche Erklärung auf Deutsch, warum die Pflanze geeignet oder ungeeignet ist",
          "pflegeHinweise": [
            { "kategorie": "Bewässerung",  "tipp": "..." },
            { "kategorie": "Sonnenlicht",  "tipp": "..." },
            { "kategorie": "Boden",        "tipp": "..." },
            { "kategorie": "Winterschutz", "tipp": "..." }
          ],
          "alternativPflanzen": [
            { "name": "Deutscher Name 1", "latein": "Lateinischer Name 1" },
            { "name": "Deutscher Name 2", "latein": "Lateinischer Name 2" },
            { "name": "Deutscher Name 3", "latein": "Lateinischer Name 3" }
          ]
        }

        Verwende ausschließlich die genannten suitability-Werte (Kleinschreibung, mit Unterstrich).
        Fülle "alternativPflanzen" immer mit genau 3 gut geeigneten Alternativen für den Standort.
        """

    func analyzePlant(plantName: String, location: LocationData) async throws -> AnalysisResult {
        guard APIConfig.anthropicAPIKey != "DEIN_API_KEY_HIER",
              !APIConfig.anthropicAPIKey.isEmpty else {
            throw ClaudeAPIError.apiKeyMissing
        }

        guard let url = URL(string: APIConfig.apiBaseURL) else {
            throw ClaudeAPIError.invalidURL
        }

        let body: [String: Any] = [
            "model": APIConfig.model,
            "max_tokens": APIConfig.maxTokens,
            "system": systemPrompt,
            "messages": [
                ["role": "user", "content": buildUserPrompt(plantName: plantName, location: location)]
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json",        forHTTPHeaderField: "Content-Type")
        request.setValue(APIConfig.anthropicAPIKey, forHTTPHeaderField: "x-api-key")
        request.setValue(APIConfig.anthropicVersion, forHTTPHeaderField: "anthropic-version")
        request.httpBody       = try JSONSerialization.data(withJSONObject: body)
        request.timeoutInterval = 45

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw ClaudeAPIError.invalidResponse
        }

        guard http.statusCode == 200 else {
            let msg = parseErrorMessage(from: data) ?? "HTTP \(http.statusCode)"
            throw ClaudeAPIError.requestFailed(statusCode: http.statusCode, message: msg)
        }

        let claudeResponse = try JSONDecoder().decode(ClaudeAPIResponse.self, from: data)

        guard let rawText = claudeResponse.content.first(where: { $0.type == "text" })?.text else {
            throw ClaudeAPIError.invalidResponse
        }

        let jsonText = cleanJSON(rawText)

        guard let jsonData = jsonText.data(using: .utf8) else {
            throw ClaudeAPIError.decodingFailed("Antworttext konnte nicht kodiert werden.")
        }

        do {
            return try JSONDecoder().decode(AnalysisResult.self, from: jsonData)
        } catch {
            throw ClaudeAPIError.decodingFailed(error.localizedDescription)
        }
    }

    // MARK: – Private Helpers

    private func buildUserPrompt(plantName: String, location: LocationData) -> String {
        """
        Analysiere bitte, ob folgende Pflanze für den angegebenen Standort geeignet ist:

        **Pflanze:** \(plantName)

        **Standortdaten:**
        - Adresse: \(location.address)
        - Stadt/Region: \(location.locationDescription)
        - Land: \(location.country) (\(location.countryCode))
        - Koordinaten: \(String(format: "%.4f", location.latitude))°, \(String(format: "%.4f", location.longitude))°
        - Klimazone (geschätzt): \(location.climateZone)
        - USDA-Härtezone (geschätzt): \(location.usdaHardnessZone)
        - Ø Jahrestemperatur: \(String(format: "%.1f", location.averageAnnualTemperatureCelsius))°C
        - Ø Jahresniederschlag: \(location.averageAnnualRainfallMM) mm
        - Letzter Frost im Frühjahr (ca.): \(location.lastSpringFrostApprox)
        - Erster Frost im Herbst (ca.): \(location.firstAutumnFrostApprox)

        Bewerte die Eignung und gib standortspezifische Pflegehinweise.
        Antworte ausschließlich mit validem JSON gemäß der vorgegebenen Struktur.
        """
    }

    private func cleanJSON(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```",     with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func parseErrorMessage(from data: Data) -> String? {
        if let err = try? JSONDecoder().decode(ClaudeErrorResponse.self, from: data) {
            return err.error.message
        }
        return String(data: data, encoding: .utf8).map { String($0.prefix(300)) }
    }
}
