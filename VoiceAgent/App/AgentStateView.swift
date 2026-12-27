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
                .font(.system(size: 13, weight: .medium))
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
        guard isAgentConnected else { return "Verbinde..." }
        switch agentState {
        case .initializing: return "Startet..."
        case .listening: return "Hört zu"
        case .thinking: return "Denkt nach..."
        case .speaking: return "Spricht"
        case .idle: return "Bereit"
        case .none: return "Verbinde..."
        @unknown default: return "Verbunden"
        }
    }

    private var stateBackgroundColor: Color {
        guard isAgentConnected else { return .gray }
        switch agentState {
        case .listening: return .blue
        case .thinking: return .orange
        case .speaking: return .green
        case .initializing: return .yellow
        case .idle: return .gray
        case .none: return .gray
        @unknown default: return .gray
        }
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
                    .foregroundStyle(.gray)
            default:
                Image(systemName: "circle.fill")
                    .font(.system(size: 6))
                    .foregroundStyle(.gray)
            }
        }
    }
}

private struct ConnectingIndicator: View {
    @State private var rotating = false

    var body: some View {
        Circle()
            .trim(from: 0, to: 0.7)
            .stroke(.gray, lineWidth: 2)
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
                .fill(.blue.opacity(0.3))
                .scaleEffect(pulsing ? 1.3 : 0.8)
            Circle()
                .fill(.blue)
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
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(.orange)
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
            ForEach(0..<4, id: \.self) { index in
                RoundedRectangle(cornerRadius: .grid)
                    .fill(.green)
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
