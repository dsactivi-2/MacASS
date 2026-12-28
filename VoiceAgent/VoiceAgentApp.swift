import LiveKit
import LiveKitComponents
import SwiftUI

@main
struct VoiceAgentApp: App {
    @StateObject private var agentStore = AgentStore.shared
    @StateObject private var sessionManager = SessionManager()
    @State private var darkMode = false

    var body: some Scene {
        WindowGroup {
            Group {
                if let session = sessionManager.session,
                   let localMedia = sessionManager.localMedia,
                   let audioOptions = sessionManager.audioOptions
                {
                    AppView()
                        .environmentObject(session)
                        .environmentObject(localMedia)
                        .environmentObject(audioOptions)
                        .environmentObject(agentStore)
                        .environment(\.voiceEnabled, true)
                        .environment(\.videoEnabled, true)
                        .environment(\.textEnabled, true)
                } else {
                    SetupRequiredView()
                        .environmentObject(agentStore)
                }
            }
            .environment(\.darkMode, $darkMode)
            .tint(.fgAccent)
            .preferredColorScheme(darkMode ? .dark : .light)
        }
        .onChange(of: agentStore.selectedAgentID) {
            if let agent = agentStore.selectedAgent {
                sessionManager.rebuildSession(for: agent)
            }
        }
        #if os(macOS)
        .defaultSize(width: 900, height: 900)
        #endif
        #if os(visionOS)
        .windowStyle(.plain)
        .windowResizability(.contentMinSize)
        .defaultSize(width: 1500, height: 500)
        #endif
    }
}

@MainActor
final class SessionManager: ObservableObject {
    @Published var session: Session?
    @Published var localMedia: LocalMedia?
    @Published var audioOptions: AudioOptions?

    private static let roomOptions = RoomOptions(
        defaultScreenShareCaptureOptions: ScreenShareCaptureOptions(useBroadcastExtension: true)
    )

    init() {
        if let agent = AgentStore.shared.selectedAgent {
            applySession(Self.makeSession(for: agent))
        }
    }

    func rebuildSession(for agent: AgentConfiguration) {
        applySession(Self.makeSession(for: agent))
    }

    private func applySession(_ newSession: Session) {
        let newLocalMedia = LocalMedia(session: newSession)
        session = newSession
        localMedia = newLocalMedia
        audioOptions = AudioOptions(localMedia: newLocalMedia)
    }

    private static func makeSession(for agent: AgentConfiguration) -> Session {
        let tokenSource = DevelopmentTokenSource(id: agent.tokenServerID)
        return Session.withAgent(
            agent.dispatchName,
            tokenSource: tokenSource,
            options: SessionOptions(room: Room(roomOptions: roomOptions))
        )
    }
}
