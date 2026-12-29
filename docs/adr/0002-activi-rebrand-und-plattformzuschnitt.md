# ADR 0002 – Activi-Rebrand und Plattformzuschnitt

- **Status:** Angenommen
- **Datum:** 2026-12-26

## Kontext

Der LiveKit-Starter trug noch Demo-Namen, Demo-Bundle-IDs und unterstützte zusätzlich visionOS. Das Produkt sollte als Activi-AI-Anwendung unter eigenem Namen und mit eigener Bundle-ID auftreten.

## Entscheidung

- Die App heißt auf macOS **MacASS** und auf iPhone/iPad **I-ASS**; beide Namen werden über `INFOPLIST_KEY_CFBundleDisplayName` je SDK gesetzt.
- Bundle-ID der App: `ai.activi.ass`; Broadcast-Erweiterung: `ai.activi.ass.broadcast`.
- visionOS wird aus den unterstützten Plattformen entfernt (`iphoneos iphonesimulator macosx`). Vorhandene `#if os(visionOS)`-Zweige bleiben vorerst als toter Code bestehen.
- Die iOS-Bildschirmfreigabe läuft über eine eigene ReplayKit-Erweiterung (`BroadcastExtension`) mit der App Group `group.ai.activi.ass`.
- Revyl wird für iOS-Simulator-Vorschauen konfiguriert (`.revyl/config.yaml`).

## Folgen

- macOS 15+ und iOS/iPadOS 18+ sind die Zielplattformen; visionOS wird nicht mehr gebaut oder getestet.
- Die Bundle-ID ist an das Personal Team gebunden; Signierung und Provisioning-Profile müssen zu `ai.activi.ass` passen.
- Die Erweiterung ist ausschließlich iOS und wird nur dort eingebettet.
- Die alte `VoiceAgent.xcconfig` enthält weiterhin LiveKit-Vorlagenwerte, wird aber von den Target-Einstellungen überschrieben.

## Quellen

- Commit `818ec6e` (Rebrand)
- Commit `95dfef2` (Entitlements aktualisiert)
- `VoiceAgent.xcodeproj/project.pbxproj`
- `BroadcastExtension/Info.plist`, `BroadcastExtension/BroadcastExtension.entitlements`
- `.revyl/config.yaml`
