import Foundation
import CoreLocation

// MARK: – Fehler

enum GeocodingError: LocalizedError {
    case noResults
    case geocodingFailed(String)

    var errorDescription: String? {
        switch self {
        case .noResults:
            return "Für diese Adresse wurden keine Ergebnisse gefunden. Bitte überprüfen Sie Ihre Eingabe."
        case .geocodingFailed(let msg):
            return "Adresse konnte nicht aufgelöst werden: \(msg)"
        }
    }
}

// MARK: – Service

final class GeocodingService {

    private let geocoder = CLGeocoder()

    func geocode(address: String) async throws -> LocationData {
        let placemarks: [CLPlacemark]
        do {
            placemarks = try await geocoder.geocodeAddressString(address)
        } catch {
            throw GeocodingError.geocodingFailed(error.localizedDescription)
        }

        guard let pm = placemarks.first, let loc = pm.location else {
            throw GeocodingError.noResults
        }

        let lat  = loc.coordinate.latitude
        let lon  = loc.coordinate.longitude

        let city        = pm.locality ?? pm.subLocality ?? pm.administrativeArea ?? "Unbekannt"
        let region      = pm.administrativeArea ?? ""
        let country     = pm.country ?? "Unbekannt"
        let countryCode = pm.isoCountryCode?.uppercased() ?? ""

        let climate = estimateClimate(latitude: lat, longitude: lon)

        return LocationData(
            id:                             UUID(),
            address:                        address,
            latitude:                       lat,
            longitude:                      lon,
            city:                           city,
            region:                         region,
            country:                        country,
            countryCode:                    countryCode,
            climateZone:                    climate.zone,
            usdaHardnessZone:               climate.usdaZone,
            averageAnnualTemperatureCelsius: climate.avgTemp,
            averageAnnualRainfallMM:        climate.rainfall,
            lastSpringFrostApprox:          climate.lastFrost,
            firstAutumnFrostApprox:         climate.firstFrost
        )
    }

    // MARK: – Klimaschätzung (Annäherung nach Breitengrad)

    private func estimateClimate(latitude: Double, longitude: Double)
        -> (zone: String, usdaZone: String, avgTemp: Double,
            rainfall: Int, lastFrost: String, firstFrost: String)
    {
        let absLat  = abs(latitude)
        let isNorth = latitude >= 0

        // Kontinentalitäts-Korrekturfaktor für Niederschlag
        let isOceanic = isOceanicLongitude(latitude: latitude, longitude: longitude)
        let rainfallFactor: Double = isOceanic ? 1.2 : 0.85

        switch absLat {
        case 0..<10:
            return ("Af – Tropisch immerfeuchtes Klima", "11b–12a",
                    27.0, Int(2200 * rainfallFactor),
                    "Kein Frost", "Kein Frost")

        case 10..<20:
            return ("Aw – Tropisch wechselfeuchtes Klima (Savanne)", "10b–11a",
                    24.0, Int(1100 * rainfallFactor),
                    isNorth ? "Dez–Jan" : "Jul–Aug",
                    isNorth ? "Dez–Jan" : "Jul–Aug")

        case 20..<30:
            return ("BSh/Csa – Subtropisch-semiarides Klima", "9a–10a",
                    19.0, Int(480 * rainfallFactor),
                    isNorth ? "Feb–Mär" : "Aug–Sep",
                    isNorth ? "Nov–Dez" : "Mai–Jun")

        case 30..<38:
            return ("Csa/Cfa – Mediterran-/Feucht-Subtropisches Klima", "8a–9b",
                    15.0, Int(680 * rainfallFactor),
                    isNorth ? "Feb–Mär" : "Aug–Sep",
                    isNorth ? "Nov–Dez" : "Mai–Jun")

        case 38..<48:
            return ("Cfb/Dfa – Ozeanisch-/Feucht-Kontinentales Klima", "6a–8a",
                    10.0, Int(680 * rainfallFactor),
                    isNorth ? "Mär–Apr" : "Sep–Okt",
                    isNorth ? "Okt–Nov" : "Apr–Mai")

        case 48..<58:
            return ("Dfb/Cfb – Gemäßigt-Kontinentales/Ozeanisches Klima", "4b–6b",
                    6.0, Int(640 * rainfallFactor),
                    isNorth ? "Apr–Mai" : "Okt–Nov",
                    isNorth ? "Okt"     : "Apr")

        case 58..<65:
            return ("Dfc – Subarktisches Klima", "3a–4b",
                    0.0, Int(460 * rainfallFactor),
                    isNorth ? "Mai–Jun" : "Nov–Dez",
                    isNorth ? "Sep"     : "Mär")

        default:
            return ("ET/EF – Tundra- / Eisklima", "1a–2b",
                    -8.0, Int(230 * rainfallFactor),
                    isNorth ? "Jun" : "Dez",
                    isNorth ? "Aug" : "Feb")
        }
    }

    private func isOceanicLongitude(latitude: Double, longitude: Double) -> Bool {
        // Westeuropa, Britische Inseln, Westküste Nordamerika, Neuseeland/Australien Südost
        if latitude > 35, latitude < 70, longitude > -15, longitude < 30 { return true }
        if latitude > 30, latitude < 60, longitude < -110, longitude > -140 { return true }
        return false
    }
}
