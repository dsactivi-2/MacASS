# ADR 0001 – LiveKit-Starter als Basis

- **Status:** Angenommen
- **Datum:** 2026-12-26

## Kontext

Für Gespräche mit LiveKit-Voice-Agenten wurde ein eigener Client für macOS und iPhone/iPad benötigt. Die Interaktion mit LiveKit (Session, lokale Medien, Tracks, Chat, Agentenzustand) ist umfangreich und sollte nicht neu implementiert werden.

## Entscheidung

Die App basiert auf LiveKits `agent-starter-swift` und nutzt das LiveKit-Swift-SDK sowie LiveKitComponents über SwiftPM. Session, `LocalMedia`, Track-Verwaltung, Chat-Bausteine und der Agentenzustand kommen aus dem SDK; eigene Logik konzentriert sich auf Oberfläche, Branding, Agentenkonfiguration und Audiooptionen.

Die Abhängigkeiten sind in `Package.resolved` gepinnt: LiveKit `2.21.0`, LiveKitComponents `0.1.7`, LiveKitFFI `0.13.4` und LiveKitWebRTC `150.7871.10`.

## Folgen

- Die App erbt die Architektur des Starters (`Session`, `LocalMedia`, `Agent`, EnvironmentObjects) und Teile seiner Vorlagendateien.
- SDK-Funktionen für Sprache, Video, Bildschirmfreigabe und Chat stehen ohne eigene Implementierung zur Verfügung.
- Vorlagenreste (alte `VoiceAgent.xcconfig`, `taskfile.yaml`, visionOS-Zweige, englische Lokalisierungsschlüssel) müssen bei Gelegenheit bereinigt werden.
- Updates der LiveKit-Pakete werden über SwiftPM bzw. Renovate gepflegt.

## Quellen

- Commit `5ab06be` (Initial commit)
- `VoiceAgent.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`
- `VoiceAgent/VoiceAgentApp.swift`
