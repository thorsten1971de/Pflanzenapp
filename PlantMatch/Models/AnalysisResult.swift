import Foundation

// MARK: – Eignung

enum Suitability: String, Codable, Equatable {
    case ideal
    case moeglich
    case nicht_empfohlen

    var displayName: String {
        switch self {
        case .ideal:           return "Ideal geeignet"
        case .moeglich:        return "Bedingt geeignet"
        case .nicht_empfohlen: return "Nicht empfohlen"
        }
    }

    var icon: String {
        switch self {
        case .ideal:           return "checkmark.seal.fill"
        case .moeglich:        return "exclamationmark.triangle.fill"
        case .nicht_empfohlen: return "xmark.octagon.fill"
        }
    }
}

// MARK: – Pflege

struct PflegeHinweis: Codable, Equatable {
    let kategorie: String
    let tipp: String
}

// MARK: – Alternativpflanze

struct AlternativPflanze: Codable, Equatable {
    let id: UUID
    let name: String
    let latein: String

    private enum CodingKeys: String, CodingKey {
        case name, latein
    }

    init(id: UUID = UUID(), name: String, latein: String) {
        self.id     = id
        self.name   = name
        self.latein = latein
    }

    init(from decoder: Decoder) throws {
        let c   = try decoder.container(keyedBy: CodingKeys.self)
        self.id     = UUID()
        self.name   = try c.decode(String.self, forKey: .name)
        self.latein = try c.decode(String.self, forKey: .latein)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name,   forKey: .name)
        try c.encode(latein, forKey: .latein)
    }
}

// MARK: – Analyseergebnis

struct AnalysisResult: Codable, Equatable {
    let suitability: Suitability
    let pflanzeName: String
    let pflanzeLatein: String
    let begruendung: String
    let pflegeHinweise: [PflegeHinweis]
    let alternativPflanzen: [AlternativPflanze]
}

// MARK: – Claude API Response Typen

struct ClaudeAPIResponse: Codable {
    let content: [ClaudeContent]
    let model: String?
    let stopReason: String?

    enum CodingKeys: String, CodingKey {
        case content, model
        case stopReason = "stop_reason"
    }
}

struct ClaudeContent: Codable {
    let type: String
    let text: String
}

struct ClaudeErrorResponse: Codable {
    let type: String
    let error: Detail

    struct Detail: Codable {
        let type: String
        let message: String
    }
}
