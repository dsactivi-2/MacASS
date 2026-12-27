import LiveKit
import LiveKitComponents

enum VisualizerStyle: String, CaseIterable {
    case bars = "Bars"
    case radial = "Radial"
    case aura = "Aura"
}

struct AgentView: View {
    @EnvironmentObject private var session: Session

    @Environment(\.namespace) private var namespace
    @SceneStorage("videoTransition") private var videoTransition = false
    @AppStorage("visualizerStyle") private var visualizerStyle: VisualizerStyle = .aura

    var body: some View {
        ZStack {
            if let avatarVideoTrack = session.agent.avatarVideoTrack {
                SwiftUIVideoView(avatarVideoTrack)
                    .clipShape(RoundedRectangle(cornerRadius: .cornerRadiusPerPlatform))
                    .aspectRatio(avatarVideoTrack.aspectRatio, contentMode: .fit)
                    .padding(.horizontal, session.agent.avatarVideoTrack?.aspectRatio == 1 ? 4 * .grid : .zero)
                    .shadow(radius: 20, y: 10)
                    .mask(
                        GeometryReader { proxy in
                            let targetSize = max(proxy.size.width, proxy.size.height)
                            Circle()
                                .frame(width: videoTransition ? targetSize : 6 * .grid)
                                .position(x: 0.5 * proxy.size.width, y: 0.5 * proxy.size.height)
                                .scaleEffect(2)
                                .animation(.smooth(duration: 1.5), value: videoTransition)
                        }
                    )
                    .onAppear {
                        videoTransition = true
                    }
            } else if let audioTrack = session.agent.audioTrack {
                visualizer(audioTrack: audioTrack, agentState: session.agent.agentState ?? .listening)
                    .frame(maxWidth: 75 * .grid, maxHeight: 48 * .grid)
                    .transition(.opacity)
            } else if session.isConnected {
                BarAudioVisualizer(audioTrack: nil,
                                   agentState: .listening,
                                   barCount: 1,
                                   barMinOpacity: 0.1)
                    .frame(maxWidth: 10.5 * .grid, maxHeight: 48 * .grid)
                    .transition(.opacity)
            }

            if session.agent.audioTrack != nil || session.isConnected {
                VStack {
                    Spacer()
                    HStack(spacing: 2 * .grid) {
                        ForEach(VisualizerStyle.allCases, id: \.self) { style in
                            Button {
                                visualizerStyle = style
                            } label: {
                                Text(style.rawValue)
                                    .font(.system(size: 11, weight: visualizerStyle == style ? .semibold : .regular))
                                    .foregroundStyle(visualizerStyle == style ? .white : .white.opacity(0.5))
                                    .padding(.horizontal, 3 * .grid)
                                    .padding(.vertical, 1.5 * .grid)
                                    .background(
                                        Capsule()
                                            .fill(visualizerStyle == style ? .white.opacity(0.2) : .clear)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 3 * .grid)
                    .padding(.vertical, 1.5 * .grid)
                    .background(
                        Capsule()
                            .fill(.black.opacity(0.4))
                            .overlay(Capsule().stroke(.white.opacity(0.1), lineWidth: 0.5))
                    )
                    .padding(.bottom, 2 * .grid)
                }
            }
        }
        .animation(.snappy, value: session.agent.audioTrack?.id)
        .animation(.easeInOut(duration: 0.3), value: visualizerStyle)
        .matchedGeometryEffect(id: "agent", in: namespace!)
    }

    @ViewBuilder
    private func visualizer(audioTrack: AudioTrack, agentState: AgentState) -> some View {
        switch visualizerStyle {
        case .bars:
            BarAudioVisualizer(audioTrack: audioTrack,
                               agentState: agentState,
                               barCount: 5,
                               barSpacingFactor: 0.05,
                               barMinOpacity: 0.1)
        case .radial:
            RadialAudioVisualizer(audioTrack: audioTrack, agentState: agentState)
        case .aura:
            AuraAudioVisualizer(audioTrack: audioTrack, agentState: agentState)
        }
    }
}
