import LiveKit
import LiveKitComponents
import SwiftUI

@main
struct VoiceAgentApp: App {
    @StateObject private var agentStore = AgentStore.shared
    @StateObject private var sessionManager = SessionManager()

    var body: some Scene {
        WindowGroup {
            AppView()
                .environmentObject(sessionManager.session)
                .environmentObject(sessionManager.localMedia)
                .environmentObject(sessionManager.audioOptions)
                .environmentObject(agentStore)
                .environment(\.voiceEnabled, true)
                .environment(\.videoEnabled, true)
                .environment(\.textEnabled, true)
                .onChange(of: agentStore.selectedAgentID) {
                    if let agent = agentStore.selectedAgent {
                        sessionManager.rebuildSession(for: agent)
                    }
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
    @Published var session: Session
    @Published var localMedia: LocalMedia
    @Published var audioOptions: AudioOptions

    private static let roomOptions = RoomOptions(
        defaultScreenShareCaptureOptions: ScreenShareCaptureOptions(useBroadcastExtension: true)
    )

    init() {
        if let agent = AgentStore.shared.selectedAgent {
            let s = Self.makeSession(for: agent)
            let lm = LocalMedia(session: s)
            session = s
            localMedia = lm
            audioOptions = AudioOptions(localMedia: lm)
        } else {
            let s = Session(
                tokenSource: DevelopmentTokenSource(id: "placeholder"),
                options: SessionOptions(room: Room(roomOptions: Self.roomOptions))
            )
            let lm = LocalMedia(session: s)
            session = s
            localMedia = lm
            audioOptions = AudioOptions(localMedia: lm)
        }
    }

    func rebuildSession(for agent: AgentConfiguration) {
        let s = Self.makeSession(for: agent)
        let lm = LocalMedia(session: s)
        session = s
        localMedia = lm
        audioOptions = AudioOptions(localMedia: lm)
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
