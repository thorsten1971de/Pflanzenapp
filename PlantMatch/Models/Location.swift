import Foundation

struct LocationData: Identifiable, Codable, Equatable {
    let id: UUID
    let address: String
    let latitude: Double
    let longitude: Double
    let city: String
    let region: String
    let country: String
    let countryCode: String
    let climateZone: String
    let usdaHardnessZone: String
    let averageAnnualTemperatureCelsius: Double
    let averageAnnualRainfallMM: Int
    let lastSpringFrostApprox: String
    let firstAutumnFrostApprox: String

    var locationDescription: String {
        var parts: [String] = []
        if !city.isEmpty   { parts.append(city) }
        if !region.isEmpty, region != city { parts.append(region) }
        if !country.isEmpty { parts.append(country) }
        return parts.joined(separator: ", ")
    }

    var coordinatesFormatted: String {
        let latDir = latitude  >= 0 ? "N" : "S"
        let lonDir = longitude >= 0 ? "E" : "W"
        return String(format: "%.4f°%@, %.4f°%@",
                      abs(latitude), latDir, abs(longitude), lonDir)
    }
}
