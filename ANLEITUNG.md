# PlantMatch – Schritt-für-Schritt Installationsanleitung

> Für Einsteiger ohne Xcode-Erfahrung

---

## Was Sie benötigen

- Einen **Mac** (MacBook, iMac, Mac mini) mit macOS 14 Sonoma oder neuer
- Ca. **10 GB freier Speicherplatz** (für Xcode)
- Einen **Anthropic API-Schlüssel** (kostenlos registrierbar)
- Eine stabile Internetverbindung

> ⚠️ iOS-Apps können **nur auf einem Mac** entwickelt und gebaut werden.
> Auf Windows oder Linux ist dies ohne Umwege nicht möglich.

---

## Schritt 1 – Xcode installieren

1. Öffnen Sie den **App Store** auf Ihrem Mac
2. Suchen Sie nach **„Xcode"**
3. Klicken Sie auf **„Laden"** (der Download ist kostenlos, aber ca. 8 GB groß)
4. Warten Sie, bis der Download abgeschlossen ist – das kann 20–60 Minuten dauern
5. Öffnen Sie Xcode nach der Installation einmalig, damit es die Zusatzkomponenten
   installiert. Bestätigen Sie alle Dialoge mit **„Install"**

---

## Schritt 2 – Projektdateien herunterladen

1. Öffnen Sie die **Terminal**-App
   *(Spotlight: ⌘ + Leertaste → „Terminal" eingeben → Enter)*

2. Geben Sie folgenden Befehl ein und drücken Sie **Enter**:

```bash
cd ~/Desktop && git clone https://github.com/thorsten1971de/Pflanzenapp PlantMatch
```

3. Danach liegt der Ordner **PlantMatch** auf Ihrem Schreibtisch

---

## Schritt 3 – Neues Xcode-Projekt erstellen

1. Öffnen Sie **Xcode**
2. Klicken Sie auf **„Create New Project…"**
3. Wählen Sie oben **iOS** → dann die Vorlage **„App"** → **Next**

4. Füllen Sie das Formular aus:

   | Feld | Eingabe |
   |---|---|
   | Product Name | `PlantMatch` |
   | Team | None (oder Ihr Apple-Account, falls vorhanden) |
   | Organization Identifier | `com.meinname` (beliebig) |
   | Interface | **SwiftUI** |
   | Language | **Swift** |

5. Klicken Sie **Next** → Speichern Sie das Projekt **direkt in den PlantMatch-Ordner**
   auf dem Desktop (in denselben Ordner, in dem auch der `PlantMatch`-Unterordner liegt)

---

## Schritt 4 – Quelldateien hinzufügen

1. Im Xcode-Fenster sehen Sie links den **Projektnavigator** (Ordner-Symbol)
2. Klicken Sie den Ordner **PlantMatch** im Navigator **einmal** an
3. Gehen Sie im Menü zu **File → Add Files to "PlantMatch"…**
4. Navigieren Sie zum Desktop → Ordner `PlantMatch` → Unterordner `PlantMatch`
5. Wählen Sie diese 6 Ordner/Dateien **alle gleichzeitig** aus
   (Cmd-Klick für Mehrfachauswahl):
   - `Config`
   - `Models`
   - `ViewModels`
   - `Views`
   - `Services`
   - `PlantMatchApp.swift`
   - `ContentView.swift`

6. Wichtig: Haken Sie unten an:
   - ✅ **Copy items if needed**
   - ✅ Target: **PlantMatch**

7. Klicken Sie **Add**

8. **Jetzt die automatisch erstellten Dateien löschen:**
   Xcode hat beim Erstellen des Projekts eigene leere Dateien angelegt.
   Löschen Sie im Navigator diese Dateien (Rechtsklick → „Delete" → „Move to Trash"):
   - `ContentView.swift` (die alte, leere Version – falls zwei vorhanden sind)

   > Tipp: Wenn Xcode fragt „Replace?" beim Hinzufügen, wählen Sie **Replace**.

---

## Schritt 5 – API-Schlüssel eintragen

### API-Schlüssel bei Anthropic holen:

1. Gehen Sie auf [console.anthropic.com](https://console.anthropic.com)
2. Registrieren Sie sich kostenlos (E-Mail + Passwort)
3. Gehen Sie zu **„API Keys"** → **„Create Key"**
4. Kopieren Sie den Schlüssel (beginnt mit `sk-ant-...`)

### Schlüssel in die App eintragen:

1. Öffnen Sie in Xcode im Navigator:
   `PlantMatch → Config → APIConfig.swift`
2. Suchen Sie diese Zeile:
   ```swift
   static let anthropicAPIKey = "DEIN_API_KEY_HIER"
   ```
3. Ersetzen Sie `DEIN_API_KEY_HIER` mit Ihrem kopierten Schlüssel:
   ```swift
   static let anthropicAPIKey = "sk-ant-api03-..."
   ```

---

## Schritt 6 – Standortberechtigung hinzufügen

1. Klicken Sie ganz oben im Navigator auf das **blaue PlantMatch-Symbol**
   (das ist die Projekt-Einstellungen)
2. Wählen Sie das Target **PlantMatch** in der mittleren Spalte
3. Klicken Sie auf den Reiter **„Info"**
4. Klicken Sie unten in der Liste auf das **+**-Symbol
5. Tippen Sie: `NSLocationWhenInUseUsageDescription`
6. Als Wert tragen Sie ein:
   `PlantMatch verwendet Ihren Standort für die Pflanzenanalyse.`

---

## Schritt 7 – App starten

1. Oben links in Xcode sehen Sie ein **Dreieck (Play-Button)** ▶
2. Daneben können Sie ein **Gerät auswählen** – wählen Sie z. B.
   **„iPhone 16"** (das ist ein Simulator, kein echtes Gerät nötig)
3. Drücken Sie den **Play-Button ▶** oder **⌘R**
4. Xcode baut die App (dauert beim ersten Mal 1–3 Minuten)
5. Ein iPhone-Simulator öffnet sich und die PlantMatch-App startet

---

## App auf dem echten iPhone testen (optional)

1. Verbinden Sie Ihr iPhone per USB
2. Vertrauen Sie dem Mac auf dem iPhone (Dialog bestätigen)
3. Wählen Sie in Xcode oben Ihr iPhone als Zielgerät
4. Sie benötigen einen **kostenlosen Apple Developer Account**:
   - Xcode → Preferences → Accounts → „+" → Mit Apple-ID anmelden
   - In den Projekt-Einstellungen unter „Signing" Ihr Team auswählen
5. Drücken Sie ▶ – die App wird auf Ihr iPhone installiert

---

## Häufige Probleme

| Problem | Lösung |
|---|---|
| „No such module" Fehler | Alle 7 Dateien/Ordner wurden nicht korrekt hinzugefügt – Schritt 4 wiederholen |
| App startet, aber Geocodierung funktioniert nicht | Simulator hat keine Standortdaten – im Simulator: Features → Location → Custom Location (z. B. 48.1, 11.6 für München) |
| „API key missing" Fehlermeldung | APIConfig.swift prüfen, Schlüssel muss mit `sk-ant-` beginnen |
| Rotes Symbol beim Kompilieren | Doppelklick auf den Fehler in Xcode – meist eine gelöschte Datei oder falsches Target |
| Xcode fragt nach Passwort | macOS-Systempasswort eingeben (für Signierung) |

---

## Kosten

- **Xcode:** kostenlos
- **Anthropic API:** Es gibt ein kostenloses Startguthaben (~5 USD).
  Jede Pflanzenabfrage kostet ca. 0,001–0,003 USD (Bruchteile eines Cents).
- **Echtes iPhone (optional):** Ein kostenloser Apple Developer Account reicht zum Testen.
  Für die Veröffentlichung im App Store wäre ein kostenpflichtiges Programm (99 $/Jahr) nötig.
