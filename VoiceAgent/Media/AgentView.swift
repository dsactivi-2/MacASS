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
                                   barColor: .fgAccent,
                                   barCount: 1,
                                   barMinOpacity: 0.1)
                    .frame(maxWidth: 10.5 * .grid, maxHeight: 48 * .grid)
                    .transition(.opacity)
            }

            if session.agent.avatarVideoTrack == nil, session.agent.audioTrack != nil || session.isConnected {
                // Next to the chat the view is too narrow for the switch, so it is left out there.
                ViewThatFits(in: .horizontal) {
                    styleSwitch()
                    Color.clear.frame(width: 0)
                }
                .frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
        .animation(.snappy, value: session.agent.audioTrack?.id)
        .animation(.easeInOut(duration: 0.3), value: visualizerStyle)
        .matchedGeometryEffect(id: "agent", in: namespace!)
    }

    private func styleSwitch() -> some View {
        HStack(spacing: .grid) {
            ForEach(VisualizerStyle.allCases, id: \.self) { style in
                Button {
                    visualizerStyle = style
                } label: {
                    Text(style.rawValue)
                        .font(.brand(.text, 13, weight: visualizerStyle == style ? 600 : 400))
                        .foregroundStyle(visualizerStyle == style ? .fg1 : .fg3)
                        .lineLimit(1)
                        .padding(.horizontal, 3 * .grid)
                        .frame(minHeight: .minTarget)
                        .background(visualizerStyle == style ? .bg3 : .clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.grid)
        .background(.bg1, in: Capsule())
        .overlay(Capsule().strokeBorder(.separator1, lineWidth: 1))
        .padding(.bottom, 2 * .grid)
    }

    @ViewBuilder
    private func visualizer(audioTrack: AudioTrack, agentState: AgentState) -> some View {
        switch visualizerStyle {
        case .bars:
            BarAudioVisualizer(audioTrack: audioTrack,
                               agentState: agentState,
                               barColor: .fgAccent,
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
