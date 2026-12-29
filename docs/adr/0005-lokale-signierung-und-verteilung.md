# ADR 0005 – Lokale Signierung und Verteilung

- **Status:** Angenommen (Übergangslösung)
- **Datum:** 2026-12-29

## Kontext

Die App soll auf eigenen iPhones/iPads und Macs installiert und getestet werden, ohne dafür einen kostenpflichtigen Apple-Developer-Account einzurichten. Gleichzeitig soll die spätere Verteilung an andere Macs möglich sein.

## Entscheidung

- Das Projekt nutzt Automatische Signierung mit dem kostenlosen **Personal Team** (Team-ID `6S2JTFA22L`, in `project.pbxproj` hinterlegt) und dem Zertifikat „Apple Development“.
- **iOS:** Installation per Kabel mit Xcode bzw. `xcrun devicectl device install app`. Der Entwicklermodus muss auf dem Gerät aktiviert und die Entwickler-App unter *Einstellungen → Allgemein → VPN & Geräteverwaltung* vertraut werden. Provisioning-Profile werden für ca. 7 Tage ausgestellt.
- **macOS:** Release-Build für arm64 mit Apple Development; manuelle Verpackung als `MacASS.app` in einem UDZO-DMG mit `Applications`-Verlinkung und Volume-Icon. Das DMG ist nicht notarisiert und nicht mit Developer ID signiert.
- Die im Repo liegende `MacASS-1.1.0.dmg` bleibt als älteres Artefakt erhalten; aktuelle Builds werden lokal erzeugt.

## Folgen

- iOS-Installationen laufen nach Ablauf des freien Profils nicht mehr und müssen neu installiert werden.
- Das macOS-DMG ist nur für Apple Silicon (arm64) gebaut und wird auf anderen Macs von Gatekeeper blockiert, bis der Nutzer die App explizit freigibt.
- Für eine warnungsfreie Verteilung an andere Macs sind ein Developer-ID-Application-Zertifikat, Notarisierung (`notarytool`) und ein reproduzierbarer Release-/DMG-Prozess erforderlich; beides ist derzeit nicht eingerichtet.
- Sobald ein Developer-Account verfügbar ist, sollte diese ADR durch eine neue Verteilungs-ADR mit Developer ID, Notarisierung und optional Universal-Binary abgelöst werden.

## Quellen

- `VoiceAgent.xcodeproj/project.pbxproj` (`DEVELOPMENT_TEAM`, `CODE_SIGN_STYLE`, `MARKETING_VERSION`)
- `VoiceAgent/VoiceAgent.entitlements`, `BroadcastExtension/BroadcastExtension.entitlements`
- Lokale Build- und Geräteprüfungen am 2026-12-28/29 (macOS-DMG, iOS-Installation per `devicectl`)
