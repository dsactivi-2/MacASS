# ADR 0003 – Agentenkonfiguration und Tokenfluss

- **Status:** Angenommen
- **Datum:** 2026-12-27

## Kontext

Der Starter war fest mit einem LiveKit-Demo-Agenten verbunden. Für den eigenen Einsatz sollen mehrere Agenten in der App hinterlegt und ohne Neubau gewechselt werden können. Zugangsdaten dürfen nicht fest im Code oder im Repo landen.

## Entscheidung

- `AgentConfiguration` speichert `id`, `name`, `tokenServerID` und `dispatchName`.
- `AgentStore` ist ein `@MainActor`-Singleton und persistiert die Agenten als JSON unter `UserDefaults`-Schlüssel `savedAgents` sowie die Auswahl unter `selectedAgentID`.
- Alte Einträge namens `LiveKit Demo` werden beim Laden entfernt; ohne Agent zeigt die App `SetupRequiredView` statt einer Fehlermeldung.
- `SessionManager` baut bei Auswahl oder Bearbeitung eine neue `Session` mit `Session.withAgent(dispatchName, tokenSource: DevelopmentTokenSource(id: tokenServerID))`.
- Die App speichert nur die Token-Server-ID, keine Tokens oder Secrets.

## Folgen

- Agenten können in den Einstellungen angelegt, bearbeitet, gelöscht und gewechselt werden; ein Wechsel baut Session, `LocalMedia` und `AudioOptions` neu auf.
- Die App benötigt einen LiveKit-Cloud-Projektzugang mit aktiviertem Development Token Server.
- `DevelopmentTokenSource` ist ausschließlich für Entwicklung und Tests gedacht. Für den Produktiveinsatz muss ein eigener Token-Server bzw. `EndpointTokenSource` ergänzt werden.
- Beim Löschen des aktiven Agenten fällt die Auswahl auf den ersten verbleibenden Agenten zurück; ohne Agenten erscheint wieder die Einrichtung.

## Quellen

- Commits `95dfef2`, `fec35be`, `db980ed`
- `VoiceAgent/Settings/AgentConfiguration.swift`
- `VoiceAgent/VoiceAgentApp.swift`
- `VoiceAgent/App/SetupRequiredView.swift`
- `VoiceAgent/Settings/SettingsView.swift`
