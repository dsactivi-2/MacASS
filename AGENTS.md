# AGENTS.md – MacASS

MacASS ist die macOS-App für Gespräche mit LiveKit-Voice-Agenten; auf iPhone und iPad heißt dieselbe App I-ASS. SwiftUI, App-Target Swift 6 mit `MainActor` als Standard-Isolation, BroadcastExtension Swift 5.0. macOS 15+, iOS/iPadOS 18+. Die App ist aus LiveKits `agent-starter-swift` entstanden. Aktuelle Version: 1.3.0 (Build 1).

## Dokumentation

| Datei | Inhalt |
|---|---|
| `README.md` | Überblick, Funktionen, Schnellstart, Tests, Installation |
| `docs/architektur.md` | Architektur, Datenfluss, Zustand, Plattformunterschiede, CI und Verteilung |
| `docs/adr/` | Architecture Decision Records mit Index in `docs/adr/README.md` |
| `AGENTS.md` | Diese Arbeitsanleitung |
| `CLAUDE.md` | Verweist per `@AGENTS.md` auf dieselbe Anleitung |

Dokumentation auf Deutsch halten. Bei Änderungen an Struktur, Build, Signierung oder Verhalten die passende Doku bzw. ADR mit aktualisieren.

## Befehle

```sh
# Bauen wie die CI, ohne Signatur (macOS)
xcodebuild build -project VoiceAgent.xcodeproj -scheme VoiceAgent \
  -destination 'platform=macOS' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGNING_IDENTITY=

# iOS-Simulator (lokal; die CI nutzt iPhone 18 Pro, OS 27.2)
xcodebuild build -project VoiceAgent.xcodeproj -scheme VoiceAgent \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGNING_IDENTITY=

# iOS auf angeschlossenem Gerät bauen und installieren (<UDID> ersetzen)
xcodebuild build -project VoiceAgent.xcodeproj -scheme VoiceAgent \
  -configuration Debug -destination 'platform=iOS,id=<UDID>' \
  -derivedDataPath build -allowProvisioningUpdates
xcrun devicectl device install app --device <UDID> \
  build/Build/Products/Debug-iphoneos/VoiceAgent.app

# Tests (macOS; die CI führt sie ebenfalls aus)
xcodebuild test -project VoiceAgent.xcodeproj -scheme VoiceAgent \
  -destination 'platform=macOS' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGNING_IDENTITY=

# Stilprüfung (wie die CI, aber nur Projektordner; sonst lintet sie build/SourcePackages mit)
swiftlint lint --strict --reporter github-actions-logging VoiceAgent VoiceAgentTests BroadcastExtension
swiftformat VoiceAgent VoiceAgentTests BroadcastExtension --lint --reporter github-actions-log
```

Im sauberen CI-Checkout laufen `swiftlint lint --strict` und `swiftformat --lint .` ohne Pfadangabe, weil es dort kein `build/` gibt.

- `.github/workflows/ci.yaml` baut auf `xcode-27` für macOS und den iOS-Simulator, lintet und führt die Tests unter macOS aus.
- `VoiceAgentTests` ist in der Scheme `VoiceAgent` eingetragen und nutzt Swift Testing. Die CI führt die Tests im Job `Test` unter macOS aus; iOS-Simulator-Tests sind noch nicht eingerichtet.
- `build/` ist lokales Bauverzeichnis (auch Revyl) und wird nicht committet.
- Die im Repo liegende `MacASS-1.1.0.dmg` ist ein altes Artefakt; aktuelle DMGs werden lokal gebaut und nicht versioniert.

## Aufbau

| Pfad | Aufgabe |
|---|---|
| `VoiceAgent/VoiceAgentApp.swift` | Einstieg, `AgentStore.shared`, `SessionManager`; ohne Agent `SetupRequiredView`, sonst `AppView` |
| `VoiceAgent/App/` | Bildschirme `StartView`, `SetupRequiredView`, `AppView`, `ErrorView`, Status `AgentStateView` |
| `VoiceAgent/Interactions/` | Verbundene Ansicht: `VoiceInteractionView`, `TextInteractionView` (dazu alter `VisionInteractionView`) |
| `VoiceAgent/Media/` | `AgentView` (Avatar-Video oder Visualizer), `AuraAudioVisualizer`, `RadialAudioVisualizer`, Bildschirm- und Eigenvideo |
| `VoiceAgent/ControlBar/` | Steuerleiste unten, Auswahl von Mikrofon, Kamera und Lautsprecher; schmale iOS-Leiste bis 320 pt |
| `VoiceAgent/Chat/` | Chatverlauf und Eingabe |
| `VoiceAgent/AudioOptions/` | Audio-Optionen und Sprachverarbeitung (`automatic`, `platform`, `software`; Standard `software`) |
| `VoiceAgent/Settings/` | `AgentConfiguration` und `AgentStore` (`UserDefaults`: `savedAgents`, `selectedAgentID`), Einstellungen |
| `VoiceAgent/Brand/Brand.swift` | Markenschriften, Logo, Kopfzeile, Labels und Farben der Agent-Zustände |
| `VoiceAgent/Helpers/Style.swift` | 4-pt-Raster (`.grid`), Radien, Knopfstile |
| `VoiceAgent/Assets.xcassets/` | App-Icon, Logo, Farben (`fg*`, `bg*`, `action`, `onAction`, `separator*`, `wash`) |
| `BroadcastExtension/` | iOS-Bildschirmfreigabe (ReplayKit über `LKSampleHandler`), nur iOS, App Group `group.ai.activi.ass` |
| `VoiceAgentTests/` | Unit-Tests (Swift Testing) für AgentState-Labels, Markenfarben und Visualizer-Pfad |
| `VoiceAgent.xcodeproj` | Targets `VoiceAgent`, `BroadcastExtension` und `VoiceAgentTests`; Schemes; gepinnte SwiftPM-Pakete |
| `.revyl/config.yaml` | Revyl-Vorschau-Build für den iOS-Simulator, Ausgabe in `build/` |
| `docs/architektur.md`, `docs/adr/` | Architekturunterlage und Architekturentscheidungen |

Ein Agent wird in den Einstellungen angelegt (Name, Token-Server-ID, Dispatch-Name). Die App holt sein Token über `DevelopmentTokenSource` und verbindet sich mit `Session.withAgent(...)`. Die Konfiguration liegt in `UserDefaults` unter `savedAgents` und `selectedAgentID`. SwiftPM-Abhängigkeiten: LiveKit und LiveKitComponents, gepinnt in `Package.resolved`.

## Signierung und Verteilung

- Automatische Signierung mit dem kostenlosen Personal Team (`DEVELOPMENT_TEAM = 6S2JTFA22L` in den Target-Einstellungen). Bundle-ID: `ai.activi.ass`, Erweiterung: `ai.activi.ass.broadcast`.
- `VoiceAgent/VoiceAgent.xcconfig` enthält noch alte Vorlagenwerte und wird von den Target-Einstellungen überschrieben; maßgeblich ist `project.pbxproj`.
- iOS: Freie Provisioning-Profile gelten etwa 7 Tage. Das Gerät braucht aktivierten Entwicklermodus und einmaliges Vertrauen der Entwickler-App unter *Einstellungen → Allgemein → VPN & Geräteverwaltung*. Installation per Kabel über Xcode oder `devicectl`.
- macOS: Lokales Release-DMG ist arm64-only, mit Apple Development signiert und nicht notarisiert; auf anderen Macs blockiert Gatekeeper bis zur manuellen Freigabe. Für warnungsfreie Verteilung sind Developer-ID-Zertifikat und Notarisierung nötig (derzeit nicht eingerichtet).
- Details und Entscheidungen: `docs/architektur.md` und `docs/adr/0005-lokale-signierung-und-verteilung.md`.

## Regeln

- **Design:** Markenfarben aus `Assets.xcassets/Colors`, Texte in den Markenschriften über `.brand(.title|.text|.technical, …)` (Outfit, Inter, JetBrains Mono; Systemschrift nur für Symbole wie in der Steuerleiste), Abstände als Vielfache von `.grid` (4 pt), Knöpfe mit den Stilen aus `Style.swift`. Keine eigenen Farben oder Systemschriften für Markenelemente einführen. Start ist hell; Dunkel schaltet `darkMode` zur Laufzeit und gilt bis zum App-Ende.
- **Farbe nie allein:** Den Agent-Zustand immer mit `.label` und `.color` zeigen (`AgentState?` in `Brand.swift`).
- **Plattformen:** macOS und iPhone/iPad werden unterstützt. visionOS wurde entfernt; alte `#if os(visionOS)`-Zweige nicht weiter ausbauen. `BroadcastExtension` und Bildschirm-Teilen sind iOS-only.
- **Oberfläche:** Neue Texte auf Deutsch (wie in den Einstellungen). Ältere Texte der LiveKit-Vorlage stecken als Schlüssel in `Localizable.xcstrings` und sind dort nur auf Englisch hinterlegt (Start, Audio-Optionen, Fehlermeldungen); sie werden in der App auf Englisch angezeigt.
- **Abhängigkeiten:** Keine neue Abhängigkeit ohne Begründung. Versionen stehen in `Package.resolved`.
- **Dokumentation:** Neue Architekturentscheidungen als fortlaufend nummerierte ADR in `docs/adr/` mit Index in `docs/adr/README.md` festhalten. Bestehende ADRs nicht löschen; abgelöste Einträge als „Abgelöst“ markieren und auf die Nachfolgerin verweisen.
- **Git:** Auf einem Feature-Branch arbeiten und nur eigene Dateien stagen. Push auf `main`, Force-Push, Merge, Deployment und Löschen nur nach ausdrücklicher Freigabe. Fremde uncommittete Arbeit nicht überschreiben. Issue Tracker ist GitHub Issues im Repo `dsactivi-2/MacASS`; Pull Requests gehen gegen `main`.
- **Sicherheit:** Keine Zugangsdaten, Tokens oder persönlichen Daten ins Repo, in Commits oder in Logs. Die Token-Server-ID ist Konfiguration; Tokens und Secrets gehören nicht in die App oder ins Repo.
