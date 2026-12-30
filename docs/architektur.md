# Architektur – MacASS & I-ASS

Stand: 2026-12-30, Version 1.3.0

## 1. Zweck und Rahmen

MacASS (macOS) und I-ASS (iPhone/iPad) sind Client-Apps für LiveKit-Voice-Agenten. Sie verbinden sich mit einem LiveKit-Raum, holen sich das Token über einen Development-Token-Server und sprechen den gewünschten Agenten über dessen Dispatch-Namen an. Die App unterstützt Sprache, Text, Kamera, Bildschirmfreigabe und optionale Avatar-Videos des Agenten.

Die Codebasis ist ein einziger Xcode-Workspace mit drei Targets:

| Target | Produkt | Plattformen | Aufgabe |
|---|---|---|---|
| `VoiceAgent` | `VoiceAgent.app` (Anzeigename **MacASS** bzw. **I-ASS**) | macOS 15+, iOS/iPadOS 18+ | Haupt-App |
| `BroadcastExtension` | `BroadcastExtension.appex` | iOS/iPadOS 18+ | ReplayKit-Bildschirmfreigabe |
| `VoiceAgentTests` | `VoiceAgentTests.xctest` | macOS 15+, iOS/iPadOS 18+ | Unit-Tests (Swift Testing) für Markenlogik |

Nicht mehr unterstützte Plattformen: visionOS. Einige `#if os(visionOS)`-Zweige und `VisionInteractionView` sind noch im Code, werden aber nicht gebaut.

## 2. Systemüberblick

```mermaid
flowchart TD
    App[VoiceAgentApp] --> Store[AgentStore / UserDefaults]
    App --> Manager[SessionManager]
    Store -->|selectedAgent| Manager
    Manager -->|Session.withAgent + DevelopmentTokenSource| LK[LiveKit Session]
    Manager --> Media[LocalMedia]
    Manager --> Audio[AudioOptions]
    App -->|EnvironmentObjects| Views[SwiftUI Views]
    Views --> AppView[AppView / StartView / SetupRequiredView]
    AppView --> Interactions[Voice- / Text-InteractionView]
    Interactions --> AgentView[AgentView + Visualizer]
    AppView --> ControlBar[ControlBar]
    ControlBar --> Media
    ControlBar --> Audio
    AppView --> Chat[ChatView / ChatInputView]
    App -->|BroadcastExtension| Replay[ReplayKit LKSampleHandler]
    Replay -.->|App Group group.ai.activi.ass| LK
```

## 3. Komponenten

### Einstieg und Lebenszyklus

- `VoiceAgent/VoiceAgentApp.swift`
  - `@main struct VoiceAgentApp` hält `AgentStore.shared`, einen `SessionManager` und den lokalen Schalter `darkMode`.
  - Ohne konfigurierten Agenten zeigt sie `SetupRequiredView`, sonst `AppView`.
  - Injiziert `Session`, `LocalMedia`, `AudioOptions` und `AgentStore` als `EnvironmentObject`; `voiceEnabled`, `videoEnabled`, `textEnabled` sind standardmäßig aktiv.
  - Wechselt `selectedAgentID`, baut `SessionManager` die Session neu auf.
- `SessionManager` (`@MainActor`)
  - Baut pro Agent eine `Session` mit `Session.withAgent(dispatchName, tokenSource: DevelopmentTokenSource(id: tokenServerID), options: SessionOptions(room: Room(roomOptions: ...)))`.
  - Setzt `defaultScreenShareCaptureOptions.useBroadcastExtension = true`.
  - Erzeugt bei jedem Wechsel ein neues `LocalMedia` und `AudioOptions`.

### Agentenkonfiguration und Zustand

- `VoiceAgent/Settings/AgentConfiguration.swift`
  - `AgentConfiguration`: `Codable`, `Identifiable`, `Hashable` mit `id`, `name`, `tokenServerID`, `dispatchName`.
  - `AgentStore` (`@MainActor`, Singleton): verwaltet `agents` und `selectedAgentID`; speichert JSON unter `savedAgents` und die Auswahl unter `selectedAgentID` in `UserDefaults`.
  - Beim Laden werden alte Einträge mit dem Namen `LiveKit Demo` entfernt.
  - Operationen: `addAgent`, `updateAgent`, `deleteAgent`; beim Löschen des aktiven Agenten wird der erste verbleibende Agent gewählt, sonst eine neue leere UUID.
- `VoiceAgent/Settings/SettingsView.swift`
  - Liste der Agenten, Auswahl, Löschen per Swipe, Bearbeiten und Hinzufügen über `AgentEditView`; enthält die Anleitung zum Finden von Token-Server-ID und Dispatch-Name.

### Oberfläche und Abläufe

- `VoiceAgent/App/AppView.swift`
  - Zeigt je nach `session.isConnected` die Interaktionsansicht oder `StartView`.
  - Zeigt Fehler aus Session, Agent und Medien als `ErrorView`.
  - Blendet Kopfzeile (`HeaderView`), Steuerleiste (`ControlBar`) und den Agentenzustand ein.
- `StartView` / `SetupRequiredView`
  - Start mit Logo, Agentenauswahl, Verbinden-Knopf, Audio-Optionen und Tipp; Einrichtungsbildschirm ohne Agent.
- `VoiceAgent/Interactions/`
  - `VoiceInteractionView`: `regular` (breit) zeigt Agent, Bildschirmfreigabe und lokale Kamera nebeneinander; `compact` (schmal) überlagert die Vorschauen unten.
  - `TextInteractionView`: Chatverlauf, Texteingabe und verkleinerte Vorschauen.
  - `VisionInteractionView`: alter visionOS-Zweig, derzeit inaktiv.
- `VoiceAgent/Media/`
  - `AgentView`: zeigt zuerst das Avatar-Video (`session.agent.avatarVideoTrack`), sonst den Audio-Visualizer. Die Auswahl `Bars`, `Radial`, `Aura` wird in `@AppStorage("visualizerStyle")` gespeichert (Standard: `aura`) und ist in schmalen Ansichten ausgeblendet.
  - `BarAudioVisualizer` stammt aus LiveKitComponents; `RadialAudioVisualizer` und `AuraAudioVisualizer` zeichnen eigene Canvas-Animationen auf Basis eines `AudioProcessor` mit 12 bzw. 8 Bändern.
  - `LocalParticipantView` und `ScreenShareView` zeigen lokale Kameravorschau (inkl. Kamerawechsel, falls verfügbar) und Bildschirmfreigabe.
- `VoiceAgent/ControlBar/ControlBar.swift`
  - Steuerleiste für Mikrofon (inkl. Pegelanzeige und Audio-Optionen), Kamera, Bildschirmfreigabe, Chat, Einstellungen und Trennen.
  - Auf macOS zusätzlich Geräteauswahl für Audio und Video (`AudioDeviceSelector`, `VideoDeviceSelector`).
  - Auf iOS passt sich die Leiste der verfügbaren Breite an (`isNarrow`, Schwellwert `90 * grid`); unterhalb des Schwellwerts entfällt der Zustandspunkt, damit alle Knöpfe auch bei 320 pt Breite hineinpassen.
- `VoiceAgent/Chat/`
  - `ChatView` nutzt `ChatScrollView` aus LiveKitComponents und stellt Nutzer- und Agenten-Transkripte als Blasen dar.
  - `ChatInputView` sendet Text über `session.send(text:)`; der Verlauf wird beim Trennen über `session.restoreMessageHistory([])` geleert.

### Audio

- `VoiceAgent/AudioOptions/AudioOptions.swift`
  - `VoiceProcessingMode`: `automatic`, `platform`, `software`; Standard ist `software`.
  - `AudioOptions` beobachtet `localMedia.$microphoneTrack` und wendet die gewählte Verarbeitung auf die `LocalAudioTrack` an (`setAudioProcessingOptions`).
  - Eine Auswahl vor dem Verbinden wird beim nächsten Mikrofontrack angewendet; während eines Gesprächs wird der laufende Track aktualisiert. Die Auswahl ist nicht über App-Neustarts hinweg gespeichert.
- `AudioOptionsSheet`: Popover mit segmentiertem Picker und Beschreibung; Änderungen werden erst mit „Anwenden“ übernommen.

### Designsystem und Hilfsbausteine

- `VoiceAgent/Brand/Brand.swift`
  - Markenschriften `Outfit` (Titel), `Inter` (Text), `JetBrains Mono` (technisch) werden als TTF aus dem Bundle per CoreText geladen; Fallback ist die Systemschrift.
  - `Font.brand(...)`, `BrandLogo`, `HeaderView` mit Hell/Dunkel-Knopf.
  - `AgentState?.label` und `.color` liefern Text und Farbe für Agentenzustände; Farbe steht nie allein.
- `VoiceAgent/Helpers/Style.swift`
  - 4-pt-Raster (`.grid`), Radien, Mindestgrößen (`minTarget`: 44 pt iOS, 32 pt macOS), Buttonstile, `brandForm()`, Shimmer- und Masken-Helfer.
- `VoiceAgent/Helpers/Environment.swift`
  - Environment-Werte für Feature-Schalter, `darkMode` und `namespace`.
- `Assets.xcassets`: App-Icon, Logo und Markenfarben (`fg*`, `bg*`, `action`, `onAction`, `separator*`, `wash`).

### iOS-Bildschirmfreigabe

- `BroadcastExtension/SampleHandler.swift` leitet von `LKSampleHandler` ab, aktiviert Logging und ist mit `@unchecked Sendable` markiert.
- `BroadcastExtension/Info.plist` registriert die Erweiterung als `com.apple.broadcast-services-upload` mit `RPBroadcastProcessModeSampleBuffer`.
- Haupt-App und Erweiterung teilen sich die App Group `group.ai.activi.ass` (`VoiceAgent/VoiceAgent.entitlements`, `BroadcastExtension/BroadcastExtension.entitlements`).
- Die Erweiterung wird nur in iOS-Builds eingebettet; die Target-Abhängigkeit ist plattformgefiltert.

## 4. Datenfluss

1. **App-Start:** `AgentStore` lädt gespeicherte Agenten und Auswahl. Ist ein Agent vorhanden, erzeugt `SessionManager` sofort `Session`, `LocalMedia` und `AudioOptions`; sonst erscheint `SetupRequiredView`.
2. **Agent hinzufügen/wechseln:** `SettingsView` ändert `AgentStore`; die Änderung an `selectedAgentID` löst `rebuildSession(for:)` aus. Die neue Session wird mit dem Dispatch-Namen des Agenten und der Token-Server-ID aufgebaut.
3. **Verbinden:** `StartView` ruft `session.start()` auf. Nach erfolgreicher Verbindung zeigt `AppView` die Interaktionsansicht; die Steuerleiste erscheint erst bei `session.isConnected`.
4. **Medien:** `LocalMedia` verwaltet Mikrofon, Kamera und Bildschirmfreigabe; die Steuerleiste und die Vorschauen beobachten die veröffentlichten Tracks. `AudioOptions` reagiert auf neue Mikrofontracks.
5. **Agentenzustand:** `session.agent.agentState` und `isConnected` steuern die Anzeige in `AgentStateView` und den Punkt in der Steuerleiste.
6. **Chat:** Eingehende Nachrichten liegen in `session.messages`; `ChatInputView` sendet ausgehende Texte an die Session.

## 5. Gespeicherter Zustand

| Speicher | Schlüssel / Ort | Inhalt | Lebensdauer |
|---|---|---|---|
| `UserDefaults` | `savedAgents` | JSON-Liste der `AgentConfiguration` | dauerhaft |
| `UserDefaults` | `selectedAgentID` | UUID des aktiven Agenten | dauerhaft |
| `@AppStorage` | `visualizerStyle` | `Bars`, `Radial` oder `Aura` | dauerhaft |
| `@SceneStorage` | `videoTransition` | Animation des Avatar-Videos | Scene |
| `@State` in `VoiceAgentApp` | `darkMode` | Hell/Dunkel | bis App-Ende, Start immer hell |
| `AudioOptions` | Objektzustand | `voiceProcessingMode` | Session |
| App Group | `group.ai.activi.ass` | Austausch für ReplayKit-Bildschirmfreigabe | iOS, Laufzeit |

Tokens und Zugangsdaten werden nicht in der App gespeichert; die App speichert nur die Token-Server-ID und fragt das Token über `DevelopmentTokenSource` ab.

## 6. Nebenläufigkeit und Isolierung

- Das App-Target wird mit Swift 6, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` und `SWIFT_APPROACHABLE_CONCURRENCY = YES` gebaut. UI-Zustand und `ObservableObject`-Klassen (`AgentStore`, `SessionManager`, `AudioOptions`) liegen damit standardmäßig auf dem MainActor.
- LiveKit liefert Track- und Session-Änderungen über seine eigenen Publisher/Async-APIs; die Views beobachten sie über `@EnvironmentObject` und `@Published`.
- Die Broadcast-Erweiterung bleibt aus Kompatibilitätsgründen bei Swift 5.0 und kapselt den LiveKit-Handler mit `@unchecked Sendable`.

## 7. Plattformunterschiede und Berechtigungen

| Thema | macOS (MacASS) | iOS/iPadOS (I-ASS) |
|---|---|---|
| Anzeigename | `MacASS` | `I-ASS` |
| Deployment-Ziel | macOS 15.0 | iOS/iPadOS 18.0 |
| Geräteauswahl | Audio- und Video-Menüs in der Steuerleiste | nicht vorhanden |
| Bildschirmfreigabe | LiveKit-Bildschirmaufnahme | `BroadcastExtension` über ReplayKit |
| Layout | Mindestbreite durch Steuerleiste; `horizontalSizeClass` regular/compact | iPhone hochkant, iPad alle Ausrichtungen; schmale Leiste ab 320 pt |
| Mindestgröße für Bedienelemente | 32 pt | 44 pt |
| Berechtigungen | App Sandbox, Hardened Runtime, Audioeingang, Kamera, Netzwerk | Mikrofon-/Kamera-Beschreibungen, Audio-Hintergrundmodus |
| Signierung | Apple Development (lokal), nicht notarisiert | Apple Development, freies Personal Team |

Die App Group `group.ai.activi.ass` ist auf beiden Plattformen in den Entitlements hinterlegt; die Broadcast-Erweiterung ist ausschließlich iOS.

## 8. Build, CI und Verteilung

### Targets und Konfiguration

- `VoiceAgent.xcodeproj` mit den Targets `VoiceAgent`, `BroadcastExtension` und `VoiceAgentTests`; Produktname bleibt `VoiceAgent.app`, der Anzeigename wird über `INFOPLIST_KEY_CFBundleDisplayName` je SDK gesetzt.
- `MARKETING_VERSION = 1.3.0`, `CURRENT_PROJECT_VERSION = 1`.
- `DEVELOPMENT_TEAM = 6S2JTFA22L` (Personal Team) und `PRODUCT_BUNDLE_IDENTIFIER = ai.activi.ass` sind in den Target-Einstellungen gesetzt. Die Datei `VoiceAgent/VoiceAgent.xcconfig` enthält noch alte Vorlagenwerte (`com.livekit.example.VoiceAssistant`, Team `76TVFCUKK7`), die derzeit von den Target-Einstellungen überschrieben werden.
- `VoiceAgent/Info.plist` setzt `ITSAppUsesNonExemptEncryption = false` und `UIBackgroundModes = audio`.

### CI

- `.github/workflows/ci.yaml`: bei Push auf `main`, Pull Requests gegen `main` und manuell.
- Matrix: macOS und iOS-Simulator `iPhone 18 Pro, OS 27.2`; Runner `xcode-27`.
- Bauschritte ohne Signierung (`CODE_SIGNING_ALLOWED=NO`, `CODE_SIGNING_REQUIRED=NO`, `CODE_SIGNING_IDENTITY=`).
- Lint: `swiftlint lint --strict` und `swiftformat --lint .`.
- Tests: `xcodebuild test -project VoiceAgent.xcodeproj -scheme VoiceAgent -destination 'platform=macOS'` im Job `Test`, ohne Signierung. Die Tests liegen in `VoiceAgentTests/BrandTests.swift` (Swift Testing); iOS-Simulator-Tests sind noch nicht eingerichtet.
- `.revyl/config.yaml` beschreibt einen iOS-Simulator-Preview-Build (`build/`), der für Revyl-Vorschauen genutzt wird.

### Lokale Signierung und Verteilung

- **iOS:** Automatische Signierung mit dem Personal Team. Die App wird per Kabel mit Xcode oder `xcrun devicectl device install app` auf ein Gerät mit aktiviertem Entwicklermodus installiert. Auf dem Gerät muss die Entwickler-App unter *Einstellungen → Allgemein → VPN & Geräteverwaltung* vertraut werden. Freie Profile sind rund 7 Tage gültig.
- **macOS:** Der lokale Release-Build (`-configuration Release -destination 'platform=macOS,arch=arm64'`) wird mit Apple Development signiert und als `MacASS.app` in ein UDZO-DMG mit `Applications`-Verknüpfung und Volume-Icon gelegt. Es ist nicht notarisiert und derzeit arm64-only; auf anderen Macs erscheint die Gatekeeper-Warnung. Für warnungsfreie Verteilung sind ein Developer-ID-Application-Zertifikat und eine Notarisierung nötig.
- Im Repo liegt noch `MacASS-1.1.0.dmg` als älteres Artefakt; es gibt derzeit kein Skript für reproduzierbare DMG-Builds.

## 9. Bekannte Lücken und technische Schulden

- Tests laufen in der CI nur unter macOS; iOS-Simulator-Tests fehlen noch.
- Keine Notarisierung und kein Developer-ID-Zertifikat im aktuellen Signierungs-Setup; macOS-DMG und iOS-Installation sind auf lokale Entwicklung/Test beschränkt.
- `DevelopmentTokenSource` ist ein Entwicklungs-Tokenfluss, kein Produktions-Token-Server.
- Reste der LiveKit-Vorlage: alte `VoiceAgent.xcconfig`, `taskfile.yaml`, visionOS-Zweige und englische Lokalisierungsschlüssel in `Localizable.xcstrings`.
- Einige UI-Texte sind fest auf Deutsch im Code, andere laufen über `Localizable.xcstrings` mit englischen Vorlagentexten.
- `MacASS-1.1.0.dmg` ist als Binärdatei im Repo eingecheckt, obwohl aktuelle DMGs nicht versioniert werden.

## 10. Architecture Decision Records

Die Entscheidungen sind in [`docs/adr/`](adr/README.md) dokumentiert:

- [ADR 0001 – LiveKit-Starter als Basis](adr/0001-livekit-starter-als-basis.md)
- [ADR 0002 – Activi-Rebrand und Plattformzuschnitt](adr/0002-activi-rebrand-und-plattformzuschnitt.md)
- [ADR 0003 – Agentenkonfiguration und Tokenfluss](adr/0003-agentenkonfiguration-und-tokenfluss.md)
- [ADR 0004 – Activi-Designsystem und Visualisierung](adr/0004-activi-designsystem-und-visualisierung.md)
- [ADR 0005 – Lokale Signierung und Verteilung](adr/0005-lokale-signierung-und-verteilung.md)
- [ADR 0006 – Swift-Testing-Target und Testlauf in der CI](adr/0006-swift-testing-und-ci-testlauf.md)
