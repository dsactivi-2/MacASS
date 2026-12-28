import LiveKit
import SwiftUI

struct AgentStateView: View {
    let agentState: AgentState?
    let isAgentConnected: Bool

    var body: some View {
        HStack(spacing: 3 * .grid) {
            stateIcon()
                .frame(width: 8 * .grid, height: 8 * .grid)
            Text(stateLabel)
                .font(.brand(.text, 14, weight: 500))
                .foregroundStyle(.fg1)
        }
        .padding(.horizontal, 4 * .grid)
        .padding(.vertical, 2 * .grid)
        .background(
            Capsule()
                .fill(stateBackgroundColor.opacity(0.15))
                .overlay(Capsule().stroke(stateBackgroundColor.opacity(0.3), lineWidth: 1))
        )
        .animation(.easeInOut(duration: 0.3), value: agentState)
        .animation(.easeInOut(duration: 0.3), value: isAgentConnected)
    }

    private var stateLabel: String {
        (isAgentConnected ? agentState : nil).label
    }

    private var stateBackgroundColor: Color {
        (isAgentConnected ? agentState : nil).color
    }

    @ViewBuilder
    private func stateIcon() -> some View {
        if !isAgentConnected || agentState == nil {
            ConnectingIndicator()
        } else {
            switch agentState {
            case .initializing:
                ConnectingIndicator()
            case .listening:
                ListeningIndicator()
            case .thinking:
                ThinkingIndicator()
            case .speaking:
                SpeakingIndicator()
            case .idle:
                Image(systemName: "circle.fill")
                    .font(.system(size: 6))
                    .foregroundStyle(.fg3)
            default:
                Image(systemName: "circle.fill")
                    .font(.system(size: 6))
                    .foregroundStyle(.fg3)
            }
        }
    }
}

private struct ConnectingIndicator: View {
    @State private var rotating = false

    var body: some View {
        Circle()
            .trim(from: 0, to: 0.7)
            .stroke(.fg3, lineWidth: 2)
            .rotationEffect(.degrees(rotating ? 360 : 0))
            .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: rotating)
            .onAppear { rotating = true }
    }
}

private struct ListeningIndicator: View {
    @State private var pulsing = false

    var body: some View {
        ZStack {
            Circle()
                .fill(.fgAccent.opacity(0.3))
                .scaleEffect(pulsing ? 1.3 : 0.8)
            Circle()
                .fill(.fgAccent)
                .frame(width: 4 * .grid, height: 4 * .grid)
        }
        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulsing)
        .onAppear { pulsing = true }
    }
}

private struct ThinkingIndicator: View {
    @State private var animating = false

    var body: some View {
        HStack(spacing: .grid) {
            ForEach(0 ..< 3, id: \.self) { index in
                Circle()
                    .fill(.fgModerate)
                    .frame(width: 1.5 * .grid, height: 1.5 * .grid)
                    .offset(y: animating ? -2 * .grid : 0)
                    .animation(
                        .easeInOut(duration: 0.4)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.15),
                        value: animating
                    )
            }
        }
        .onAppear { animating = true }
    }
}

private struct SpeakingIndicator: View {
    @State private var animating = false

    var body: some View {
        HStack(spacing: .grid) {
            ForEach(0 ..< 4, id: \.self) { index in
                RoundedRectangle(cornerRadius: .grid)
                    .fill(.fgSuccess)
                    .frame(width: .grid, height: animating ? CGFloat([3, 5, 4, 3][index]) * .grid : .grid)
                    .animation(
                        .easeInOut(duration: 0.3 + Double(index) * 0.1)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.08),
                        value: animating
                    )
            }
        }
        .onAppear { animating = true }
    }
}
