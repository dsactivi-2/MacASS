# AGENTS.md – MacASS

MacASS ist die macOS-App für Gespräche mit LiveKit-Voice-Agenten; auf iPhone und iPad heißt dieselbe App I-ASS. SwiftUI, Swift 6 mit `MainActor` als Standard-Isolation, macOS 15+, iOS/iPadOS 18+. Die App ist aus LiveKits `agent-starter-swift` entstanden.

> `README.md` ist noch die englische LiveKit-Vorlage und beschreibt nicht den aktuellen MacASS-Stand.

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

# Stilprüfung (wie die CI, aber nur Projektordner; sonst lintet sie build/SourcePackages mit)
swiftlint lint --strict --reporter github-actions-logging VoiceAgent BroadcastExtension
swiftformat VoiceAgent BroadcastExtension --lint --reporter github-actions-log
```

Im sauberen CI-Checkout laufen `swiftlint lint --strict` und `swiftformat --lint .` ohne Pfadangabe, weil es dort kein `build/` gibt.

- `.github/workflows/ci.yaml` baut auf `xcode-27` für macOS und den iOS-Simulator und lintet. Es läuft kein Testlauf.
- In `main` gibt es derzeit kein `VoiceAgentTests`-Target; die Scheme nennt zwar eines, im Projekt fehlt es aber. Ein Testlauf ist dort nicht eingerichtet.
- `build/` ist lokales Bauverzeichnis (auch Revyl) und wird nicht committet.

## Aufbau

| Pfad | Aufgabe |
|---|---|
| `VoiceAgent/VoiceAgentApp.swift` | Einstieg, `AgentStore.shared`, `SessionManager`; ohne Agent `SetupRequiredView`, sonst `AppView` |
| `VoiceAgent/App/` | Bildschirme `StartView`, `SetupRequiredView`, `AppView`, `ErrorView`, Status `AgentStateView` |
| `VoiceAgent/Interactions/` | Verbundene Ansicht: `VoiceInteractionView`, `TextInteractionView` (dazu alter `VisionInteractionView`) |
| `VoiceAgent/Media/` | `AgentView` (Avatar-Video oder Visualizer), `AuraAudioVisualizer`, `RadialAudioVisualizer`, Bildschirm- und Eigenvideo |
| `VoiceAgent/ControlBar/` | Steuerleiste unten, Auswahl von Mikrofon, Kamera und Lautsprecher |
| `VoiceAgent/Chat/` | Chatverlauf und Eingabe |
| `VoiceAgent/AudioOptions/` | Audio-Optionen und Sprachverarbeitung |
| `VoiceAgent/Settings/` | `AgentConfiguration` und `AgentStore` (UserDefaults), Einstellungen |
| `VoiceAgent/Brand/Brand.swift` | Markenschriften, Logo, Kopfzeile, Labels und Farben der Agent-Zustände |
| `VoiceAgent/Helpers/Style.swift` | 4-pt-Raster (`.grid`), Radien, Knopfstile |
| `VoiceAgent/Assets.xcassets/` | App-Icon, Logo, Farben (`fg*`, `bg*`, `action`, `separator*`, `wash`) |
| `BroadcastExtension/` | iOS-Bildschirmfreigabe (ReplayKit über `LKSampleHandler`), nur iOS |
| `.revyl/config.yaml` | Revyl-Vorschau-Build für den iOS-Simulator, Ausgabe in `build/` |

Ein Agent wird in den Einstellungen angelegt (Name, Token-Server-ID, Dispatch-Name). Die App holt sein Token über `DevelopmentTokenSource` und verbindet sich mit `Session.withAgent(...)`. Die Konfiguration liegt in `UserDefaults` unter `savedAgents` und `selectedAgentID`. SwiftPM-Abhängigkeiten: LiveKit und LiveKitComponents, gepinnt in `Package.resolved`.

## Regeln

- **Design:** Markenfarben aus `Assets.xcassets/Colors`, Texte in den Markenschriften über `.brand(.title|.text|.technical, …)` (Outfit, Inter, JetBrains Mono; Systemschrift nur für Symbole wie in der Steuerleiste), Abstände als Vielfache von `.grid` (4 pt), Knöpfe mit den Stilen aus `Style.swift`. Keine eigenen Farben oder Systemschriften für Markenelemente einführen. Start ist hell; Dunkel schaltet `darkMode` zur Laufzeit.
- **Farbe nie allein:** Den Agent-Zustand immer mit `.label` und `.color` zeigen (`AgentState?` in `Brand.swift`).
- **Plattformen:** macOS und iPhone/iPad werden unterstützt. visionOS wurde entfernt; alte `#if os(visionOS)`-Zweige nicht weiter ausbauen. `BroadcastExtension` und Bildschirm-Teilen sind iOS-only.
- **Oberfläche:** Neue Texte auf Deutsch (wie in den Einstellungen). Ältere Texte der LiveKit-Vorlage stecken als Schlüssel in `Localizable.xcstrings` und sind dort nur auf Englisch hinterlegt (Start, Audio-Optionen, Fehlermeldungen); sie werden in der App auf Englisch angezeigt.
- **Abhängigkeiten:** Keine neue Abhängigkeit ohne Begründung. Versionen stehen in `Package.resolved`.
- **Git:** Auf einem Feature-Branch arbeiten und nur eigene Dateien stagen. Push auf `main`, Force-Push, Merge, Deployment und Löschen nur nach ausdrücklicher Freigabe. Fremde uncommittete Arbeit nicht überschreiben.
- **Sicherheit:** Keine Zugangsdaten, Tokens oder persönlichen Daten ins Repo, in Commits oder in Logs.
