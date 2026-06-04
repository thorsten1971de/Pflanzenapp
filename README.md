# PlantMatch – iOS App

PlantMatch ist eine native iOS-App, die mithilfe der Anthropic Claude API analysiert,
ob eine bestimmte Pflanze für einen gegebenen Standort geeignet ist.

---

## Voraussetzungen

| Anforderung | Version |
|---|---|
| Xcode | 15.0 oder neuer |
| iOS Deployment Target | 17.0+ |
| Swift | 5.9+ |
| Anthropic API-Schlüssel | [console.anthropic.com](https://console.anthropic.com) |

---

## Einrichtung

### 1. Xcode-Projekt erstellen

Da dieses Repository nur die Swift-Quelldateien enthält, erstellen Sie zunächst ein Xcode-Projekt:

1. Öffnen Sie Xcode → **File → New → Project**
2. Wählen Sie **iOS → App**
3. Konfigurieren Sie:
   - **Product Name:** `PlantMatch`
   - **Bundle Identifier:** z. B. `com.meinname.PlantMatch`
   - **Interface:** SwiftUI
   - **Language:** Swift
   - **Minimum Deployments:** iOS 17.0
4. Speichern Sie das Projekt **in** diesem Verzeichnis (neben den vorhandenen Ordnern)

### 2. Quelldateien hinzufügen

Ziehen Sie alle Ordner aus `PlantMatch/` in den Xcode-Projektnavigator:

```
PlantMatch/
├── Config/          → APIConfig.swift
├── Models/          → Plant.swift, Location.swift, AnalysisResult.swift
├── ViewModels/      → PlantCheckViewModel.swift
├── Views/           → AppColors.swift, AddressInputView.swift,
│                       PlantInputView.swift, ResultsView.swift
├── Services/        → ClaudeAPIService.swift, GeocodingService.swift
├── PlantMatchApp.swift
└── ContentView.swift
```

Beim Hinzufügen: ✅ **Copy items if needed** aktivieren,
Target Membership: ✅ **PlantMatch** augewählt lassen.

### 3. API-Schlüssel konfigurieren

Öffnen Sie `PlantMatch/Config/APIConfig.swift` und ersetzen Sie den Platzhalter:

```swift
static let anthropicAPIKey = "sk-ant-api03-..."   // Ihren echten Schlüssel eintragen
```

> ⚠️ **Sicherheitshinweis:** Fügen Sie niemals echte API-Schlüssel in ein
> öffentliches Repository ein. Tragen Sie `PlantMatch/Config/APIConfig.swift`
> in die `.gitignore` ein, sobald Sie einen echten Schlüssel verwendet haben.

### 4. Info.plist – Standortberechtigung

Prüfen Sie, ob folgender Eintrag in der `Info.plist` Ihres Xcode-Projekts vorhanden ist
(Xcode → Projekt → Info-Tab → Custom iOS Target Properties):

| Key | Value |
|---|---|
| `NSLocationWhenInUseUsageDescription` | PlantMatch verwendet Ihren Standort, um Klimadaten für die Pflanzeneignungsprüfung zu ermitteln. |

### 5. Ausführen

Wählen Sie einen Simulator (z. B. iPhone 16) oder ein verbundenes iPhone und drücken Sie **⌘R**.

---

## Funktionen

### Standortanalyse
- Vollständige Adresseingabe (Straße, Ort, Land)
- Automatische Geocodierung via Apple Maps / CoreLocation
- Schätzung von Klimazone, USDA-Härtezone, Durchschnittstemperatur,
  Niederschlag und Frostdaten

### Pflanzeneingabe
- Unterstützt **deutsche Namen** (z. B. „Lavendel", „Sommerflieder")
- Unterstützt **lateinische Botanikbezeichnungen** (z. B. „Lavandula angustifolia")
- Schnellauswahl per vordefinierter Beispiel-Chips

### KI-Analyse (Claude)
- Modell: `claude-sonnet-4-20250514`
- Strukturierte JSON-Antwort mit:
  - Eignung: **ideal** / **bedingt geeignet** / **nicht empfohlen**
  - Deutschem und lateinischem Pflanzennamen
  - Ausführlicher Begründung
  - Pflegehinweisen nach Kategorie (Bewässerung, Sonnenlicht, Boden, Winterschutz …)
  - 3 Alternativpflanzen bei „nicht empfohlen"

### Ergebnisansicht
- Farbiger Eignungsindikator (grün / gelb / rot)
- Klappbare Pflegehinweise mit Kategorieicons
- Antippbare Alternativpflanzen-Chips → direkte Folgeanalyse

---

## Projektstruktur

```
PlantMatch/
├── PlantMatchApp.swift              App-Einstiegspunkt (@main)
├── ContentView.swift                Hauptansicht + geteilte UI-Komponenten
│
├── Config/
│   └── APIConfig.swift              API-Schlüssel & Konfiguration
│
├── Models/
│   ├── Plant.swift                  Pflanzen-Datenmodell
│   ├── Location.swift               Standort- & Klimadaten-Modell
│   └── AnalysisResult.swift         Analyseergebnis + Claude-API-Typen
│
├── ViewModels/
│   └── PlantCheckViewModel.swift    Haupt-ViewModel (MVVM, @MainActor)
│
├── Views/
│   ├── AppColors.swift              Farbpalette & Hex-Erweiterung
│   ├── AddressInputView.swift       Adresseingabe-Screen
│   ├── PlantInputView.swift         Pflanzeneingabe-Screen
│   └── ResultsView.swift            Ergebnisdarstellung
│
└── Services/
    ├── ClaudeAPIService.swift       Anthropic API-Integration (async/await)
    └── GeocodingService.swift       CoreLocation-Geocodierung + Klimaschätzung
```

---

## Design

| Element | Wert |
|---|---|
| Primärfarbe | `#1A3C34` – Tiefes Waldgrün |
| Hintergrundfarbe | `#F5F0E8` – Warmes Creme |
| Akzentfarbe | `#8FAF88` – Sanftes Salbeigrün |
| Icons | SF Symbols |
| Schrift | System (Design: Serif für Überschriften) |

---

## API-Kosten

Pro Anfrage werden ca. 1.000–2.000 Tokens verbraucht.
Aktuelle Preise: [anthropic.com/pricing](https://anthropic.com/pricing)

---

## Sicherheitshinweise

- Den API-Schlüssel **niemals** in ein öffentliches Git-Repository committen
- Für Produktionsdeployments: Xcode-Build-Konfiguration oder serverseitigen Proxy verwenden
- `PlantMatch/Config/APIConfig.swift` in `.gitignore` eintragen, sobald ein echter Schlüssel gesetzt wird

---

## Lizenz

MIT License – freie Nutzung und Anpassung erwünscht.
