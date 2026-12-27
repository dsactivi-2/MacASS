import LiveKit
import LiveKitComponents
import SwiftUI

struct AuraAudioVisualizer: View {
    private let agentState: AgentState
    @StateObject private var audioProcessor: AudioProcessor
    @State private var breathPhase: Double = 0

    init(audioTrack: AudioTrack?, agentState: AgentState = .speaking) {
        self.agentState = agentState
        _audioProcessor = StateObject(wrappedValue: AudioProcessor(track: audioTrack, bandCount: 8, isCentered: false))
    }

    private var baseColor: Color {
        switch agentState {
        case .listening: .blue
        case .thinking: .orange
        case .speaking: .green
        case .initializing: .yellow
        case .idle: .gray
        @unknown default: .gray
        }
    }

    private var breathSpeed: Double {
        switch agentState {
        case .listening: 1.5
        case .thinking: 3.0
        case .speaking: 2.0
        case .initializing: 1.0
        case .idle: 0.8
        @unknown default: 1.0
        }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let bands = audioProcessor.bands
            let avgLevel = CGFloat(bands.reduce(0, +) / max(Float(bands.count), 1))
            let breath = CGFloat(sin(time * breathSpeed) * 0.5 + 0.5)

            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let maxRadius = min(size.width, size.height) * 0.42

                for layer in stride(from: 5, through: 0, by: -1) {
                    let layerFraction = CGFloat(layer) / 5.0
                    let audioExpand = avgLevel * maxRadius * 0.4 * (1.0 - layerFraction * 0.5)
                    let breathExpand = breath * maxRadius * 0.08 * (1.0 + layerFraction * 0.3)
                    let radius = maxRadius * (0.3 + layerFraction * 0.7) + audioExpand + breathExpand

                    let wobbleX = CGFloat(sin(time * 1.3 + Double(layer) * 1.1)) * maxRadius * 0.02
                    let wobbleY = CGFloat(cos(time * 0.9 + Double(layer) * 0.7)) * maxRadius * 0.02
                    let c = CGPoint(x: center.x + wobbleX, y: center.y + wobbleY)

                    let opacity = (1.0 - layerFraction * 0.6) * (0.15 + Double(avgLevel) * 0.3)

                    let rect = CGRect(x: c.x - radius, y: c.y - radius, width: radius * 2, height: radius * 2)
                    let circle = Path(ellipseIn: rect)

                    context.addFilter(.blur(radius: maxRadius * 0.08 * (1.0 + layerFraction)))
                    context.opacity = opacity
                    context.fill(circle, with: .color(baseColor))
                }

                let coreRadius = maxRadius * 0.22 + avgLevel * maxRadius * 0.08
                let corePulse = breath * maxRadius * 0.03
                let r = coreRadius + corePulse
                let coreRect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                let core = Path(ellipseIn: coreRect)
                context.opacity = 0.9
                context.addFilter(.blur(radius: 2))
                context.fill(core, with: .color(baseColor))

                let dotR = maxRadius * 0.06
                let dotRect = CGRect(x: center.x - dotR, y: center.y - dotR, width: dotR * 2, height: dotR * 2)
                let dot = Path(ellipseIn: dotRect)
                context.opacity = 1.0
                context.fill(dot, with: .color(.white))
            }
        }
        .animation(.easeInOut(duration: 0.5), value: agentState)
    }
}
