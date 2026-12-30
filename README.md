# MacASS & I-ASS

MacASS (macOS) und I-ASS (iPhone/iPad) sind SwiftUI-Apps für Sprach-, Text- und Videointeraktion mit LiveKit-Voice-Agenten. Die App ist aus LiveKits `agent-starter-swift` entstanden und wird unter dem Activi-AI-Design weiterentwickelt.

- **Aktueller Stand:** Version `1.3.0` (Build `1`)
- **Plattformen:** macOS 15+, iOS/iPadOS 18+ (visionOS wird nicht mehr unterstützt)
- **Bundle-ID:** `ai.activi.ass`, Broadcast-Erweiterung `ai.activi.ass.broadcast`
- **App Group:** `group.ai.activi.ass`
- **Swift:** App-Target Swift 6 mit `MainActor` als Standard-Isolation; Broadcast-Erweiterung Swift 5.0

## Funktionen

- Sprach-, Text- und Videointeraktion mit LiveKit-Agenten über das LiveKit-Swift-SDK
- Agenten in der App anlegen, bearbeiten und auswählen (Name, Token-Server-ID, Dispatch-Name)
- Agentenzustand mit Text und Farbe, drei Audio-Visualizer (Bars, Radial, Aura; Standard: Aura)
- Avatar-Video, lokale Kameravorschau und Bildschirmfreigabe
- Audiosteuerung inklusive Geräteauswahl (macOS), Audio-Optionen und Stummschaltung
- Chatverlauf und Texteingabe
- Hell/Dunkel-Umschaltung; die App startet immer hell, die Wahl gilt bis zum Beenden
- iOS-Bildschirmfreigabe über die ReplayKit-Erweiterung `BroadcastExtension`

## Voraussetzungen

- macOS mit Xcode 27 (CI nutzt `xcode-27`; lokal geprüft mit Xcode 27.3)
- Für die Geräteinstallation: angeschlossenes iPhone/iPad mit aktiviertem Entwicklermodus und vertrauenswürdiger Entwickler-App
- SwiftPM-Abhängigkeiten (in `Package.resolved` gepinnt): LiveKit `2.21.0`, LiveKitComponents `0.1.7` sowie die transitiven LiveKit-Pakete

## Schnellstart

Projekt in Xcode öffnen:

```sh
open VoiceAgent.xcodeproj
```

Oder über die Kommandozeile bauen:

```sh
# macOS
xcodebuild build -project VoiceAgent.xcodeproj -scheme VoiceAgent \
  -destination 'platform=macOS' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGNING_IDENTITY=

# iOS-Simulator
xcodebuild build -project VoiceAgent.xcodeproj -scheme VoiceAgent \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGNING_IDENTITY=
```

Stilprüfung:

```sh
swiftlint lint --strict --reporter github-actions-logging VoiceAgent VoiceAgentTests BroadcastExtension
swiftformat VoiceAgent VoiceAgentTests BroadcastExtension --lint --reporter github-actions-log
```

Im sauberen CI-Checkout laufen `swiftlint lint --strict` und `swiftformat --lint .` ohne Pfadangabe, weil dort kein lokales `build/` liegt.

## Agent einrichten

Die App hat keinen fest verdrahteten Demo-Agenten. Beim ersten Start erscheint der Einrichtungsbildschirm:

1. **Agent-Name:** frei wählbar, z. B. `Mein Sales Agent`
2. **Token Server ID:** in LiveKit Cloud unter *Projekt → Settings → Development Token Server* kopieren
3. **Agent Dispatch Name:** `agent_name` aus dem Agent-Code oder die Spalte *Dispatch Name* aus `lk agent list`

Die Einstellungen werden lokal in `UserDefaults` gespeichert (`savedAgents`, `selectedAgentID`). Die App verwendet derzeit `DevelopmentTokenSource`; für den Produktiveinsatz muss der Tokenfluss durch einen eigenen Token-Server bzw. `EndpointTokenSource` ersetzt werden.

## Tests und CI

Die Unit-Tests liegen in `VoiceAgentTests/` und nutzen Swift Testing. `BrandTests.swift` prüft mit 16 Tests die AgentState-Labels, die Markenfarben und den Visualizer-Pfad. Lokal laufen sie unter macOS:

```sh
xcodebuild test -project VoiceAgent.xcodeproj -scheme VoiceAgent \
  -destination 'platform=macOS' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGNING_IDENTITY=
```

`.github/workflows/ci.yaml` baut auf `xcode-27` für macOS und den iOS-Simulator (iPhone 18 Pro, OS 27.2), führt SwiftLint sowie SwiftFormat aus und startet die Tests unter macOS im Job `Test`. iOS-Simulator-Tests sind noch nicht eingerichtet.

## Installation und Verteilung

### iPhone/iPad

Die App wird mit dem kostenlosen Personal Team signiert und über Kabel mit Xcode bzw. `devicectl` installiert. Dafür muss auf dem Gerät der Entwicklermodus aktiviert und die Entwickler-App einmal unter *Einstellungen → Allgemein → VPN & Geräteverwaltung* vertraut werden. Freie Provisioning-Profile sind etwa 7 Tage gültig; danach ist eine Neuinstallation nötig.

### macOS

Das lokal erzeugte DMG ist derzeit **nur für Apple Silicon (arm64)** gedacht und mit **Apple Development** signiert, nicht mit Developer ID und nicht notarisiert. Auf anderen Macs blockiert Gatekeeper den ersten Start; er muss über *Rechtsklick → Öffnen* bzw. *Systemeinstellungen → Datenschutz & Sicherheit → Trotzdem öffnen* freigegeben werden. Für eine warnungsfreie Verteilung sind ein Developer-ID-Application-Zertifikat und Notarisierung erforderlich.

Die im Repo liegende `MacASS-1.1.0.dmg` ist ein älterer Stand und nicht der aktuelle Build.

Details zu Architektur, Signierung und Verteilung stehen in [`docs/architektur.md`](docs/architektur.md).

## Dokumentation

| Datei | Inhalt |
|---|---|
| [`docs/architektur.md`](docs/architektur.md) | Architektur, Datenfluss, Plattformunterschiede, Build und Verteilung |
| [`docs/adr/README.md`](docs/adr/README.md) | Verzeichnis der Architecture Decision Records |
| [`AGENTS.md`](AGENTS.md) | Arbeitsregeln, Befehle und Projektstruktur für Agenten |
| [`CLAUDE.md`](CLAUDE.md) | Verweis auf die gemeinsame Projektanleitung |

## Herkunft und Lizenz

Das Projekt basiert auf LiveKits `agent-starter-swift`. Die Lizenz liegt in [`LICENSE`](LICENSE) (MIT, LiveKit, Inc.). Die mitgelieferten Markenschriften stehen unter ihren jeweiligen Lizenzen in `VoiceAgent/Brand/Fonts/`.
