import LiveKit
import LiveKitComponents
import SwiftUI

struct HomepageTokenSource: EndpointTokenSource {
    let url = URL(string: "https://livekit.com/api/homepage-agent/token")!
}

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
                .environment(\.videoEnabled, !agentStore.selectedAgent.isHomepageAgent)
                .environment(\.textEnabled, true)
                .onChange(of: agentStore.selectedAgentID) {
                    sessionManager.rebuildSession(for: agentStore.selectedAgent)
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
        let s = Self.makeSession(for: AgentStore.shared.selectedAgent)
        let lm = LocalMedia(session: s)
        session = s
        localMedia = lm
        audioOptions = AudioOptions(localMedia: lm)
    }

    func rebuildSession(for agent: AgentConfiguration) {
        let s = Self.makeSession(for: agent)
        let lm = LocalMedia(session: s)
        session = s
        localMedia = lm
        audioOptions = AudioOptions(localMedia: lm)
    }

    private static func makeSession(for agent: AgentConfiguration) -> Session {
        if agent.isHomepageAgent {
            return Session(
                tokenSource: HomepageTokenSource(),
                options: SessionOptions(room: Room(roomOptions: roomOptions))
            )
        } else {
            let tokenSource = DevelopmentTokenSource(id: agent.tokenServerID)
            return Session.withAgent(
                agent.dispatchName,
                tokenSource: tokenSource,
                options: SessionOptions(room: Room(roomOptions: roomOptions))
            )
        }
    }
}
