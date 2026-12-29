# ADR 0004 – Activi-Designsystem und Visualisierung

- **Status:** Angenommen
- **Datum:** 2026-12-28

## Kontext

Die App sollte ein eigenständiges Activi-AI-Erscheinungsbild mit heller und dunkler Darstellung erhalten. Gleichzeitig müssen Agentenzustände und Audioaktivität auch ohne Farbwahrnehmung verständlich bleiben.

## Entscheidung

- Farben liegen in `Assets.xcassets/Colors` (`fg*`, `bg*`, `action`, `onAction`, `separator*`, `wash`); neue Markenelemente verwenden ausschließlich diese Farben.
- Markenschriften sind `Outfit` (Titel), `Inter` (Text) und `JetBrains Mono` (technisch). Sie werden als TTF aus `VoiceAgent/Brand/Fonts` per CoreText geladen und über `.brand(...)` verwendet; die Systemschrift bleibt Symbolen und Ausnahmen vorbehalten.
- Abstände folgen dem 4-pt-Raster `.grid`; Knopfstile und Radien kommen aus `Style.swift`.
- Die App startet immer hell; der Hell/Dunkel-Schalter in `HeaderView` gilt bis zum Beenden der App.
- Der Agentenzustand wird immer als Text **und** Farbe dargestellt (`AgentState?.label` und `.color`).
- Der Agentenbereich zeigt Avatar-Video, falls vorhanden, sonst einen Audio-Visualizer. Verfügbar sind `Bars`, `Radial` und `Aura`; Standard ist `Aura`, gespeichert unter `@AppStorage("visualizerStyle")`.
- Die Standard-Audioverarbeitung ist `software` (WebRTC-Software-Verarbeitung); `automatic` und `platform` sind in den Audio-Optionen wählbar.

## Folgen

- Neue Ansichten müssen Markenfarben, Markenschriften und das 4-pt-Raster einhalten; eigene Farben oder Systemschriften für Markenelemente sind nicht zulässig.
- Schriften werden zur Laufzeit geladen und benötigen keine `Info.plist`-Einträge.
- `AudioOptions` gilt pro Session; die gewählte Audioverarbeitung wird nicht über App-Neustarts gespeichert.
- Die Visualizer-Auswahl bleibt über App-Neustarts erhalten.

## Quellen

- Commit `2d77e71` (v1.3.0: Activi-AI-Design)
- Commit `fec35be` (v1.1.0: Visualizer, Audio-Default Software)
- Commits `b73df6f`, `da12df7`, `da78e41`, `1e772ef` (Kontrast, 320-pt-Leiste, Rotation, Fensterbreite)
- `VoiceAgent/Brand/Brand.swift`, `VoiceAgent/Helpers/Style.swift`
- `VoiceAgent/Media/AgentView.swift`, `VoiceAgent/AudioOptions/AudioOptions.swift`
