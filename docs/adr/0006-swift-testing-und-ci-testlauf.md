# ADR 0006 – Swift-Testing-Target und Testlauf in der CI

- **Status:** Angenommen
- **Datum:** 2026-12-30

## Kontext

Die Schemes `VoiceAgent` und `BroadcastExtension` verwiesen auf `VoiceAgentTests.xctest`, das Target fehlte aber im Projekt. Deshalb konnten weder lokal noch in der CI Tests laufen. Auf dem Branch `test/graphify-findings` lagen bereits 16 Tests für AgentState-Labels, Markenfarben und den Visualizer-Pfad.

## Entscheidung

- `VoiceAgentTests` wird als gehostetes Unit-Test-Target der App `VoiceAgent` ins Projekt aufgenommen (macOS 15+, iOS/iPadOS 18+) und nutzt Apples Testing-Framework (Swift Testing).
- Die vorhandenen Tests in `VoiceAgentTests/BrandTests.swift` werden übernommen; die Scheme-Referenzen zeigen damit auf ein reales Target.
- Die CI führt die Tests im Job `Test` unter macOS aus (`xcodebuild test` ohne Signierung). Der Build-Job prüft weiterhin macOS und den iOS-Simulator.

## Folgen

- Lokal laufen die Tests mit `xcodebuild test -project VoiceAgent.xcodeproj -scheme VoiceAgent -destination 'platform=macOS'`.
- Neue Tests für Marken- und Zustandslogik kommen in `VoiceAgentTests/`.
- Tests laufen in der CI nur unter macOS; iOS-Simulator-Tests sind noch nicht eingerichtet.

## Quellen

- Issue #11
- `VoiceAgentTests/BrandTests.swift`, `VoiceAgent.xcodeproj/project.pbxproj`
- `.github/workflows/ci.yaml`
