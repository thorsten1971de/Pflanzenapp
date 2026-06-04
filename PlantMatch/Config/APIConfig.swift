import Foundation

enum APIConfig {
    // MARK: – Anthropic API
    // Tragen Sie hier Ihren API-Schlüssel ein (siehe README.md)
    static let anthropicAPIKey = "DEIN_API_KEY_HIER"

    static let model             = "claude-sonnet-4-20250514"
    static let apiBaseURL        = "https://api.anthropic.com/v1/messages"
    static let anthropicVersion  = "2023-06-01"
    static let maxTokens         = 2048
}
