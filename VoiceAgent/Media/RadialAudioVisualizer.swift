import LiveKit
import LiveKitComponents
import SwiftUI

struct RadialAudioVisualizer: View {
    private let agentState: AgentState
    @StateObject private var audioProcessor: AudioProcessor
    @State private var phase: Double = 0

    init(audioTrack: AudioTrack?, agentState: AgentState = .speaking) {
        self.agentState = agentState
        _audioProcessor = StateObject(wrappedValue: AudioProcessor(track: audioTrack, bandCount: 12, isCentered: false))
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

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let baseRadius = min(size.width, size.height) * 0.25
                let time = timeline.date.timeIntervalSinceReferenceDate
                let bands = audioProcessor.bands
                let avgLevel = CGFloat(bands.reduce(0, +) / max(Float(bands.count), 1))

                for ring in 0..<3 {
                    let ringOffset = CGFloat(ring) * baseRadius * 0.35
                    let radius = baseRadius + ringOffset + avgLevel * baseRadius * 0.6
                    let opacity = 1.0 - Double(ring) * 0.3
                    let segments = bands.count

                    var path = Path()
                    for i in 0...segments {
                        let idx = i % segments
                        let angle = (Double(i) / Double(segments)) * .pi * 2 - .pi / 2
                        let bandValue = CGFloat(bands[idx])
                        let wobble = sin(time * 2.0 + Double(i) * 0.5 + Double(ring)) * 0.03
                        let r = radius + bandValue * baseRadius * 0.8 + CGFloat(wobble) * baseRadius
                        let point = CGPoint(
                            x: center.x + r * cos(angle),
                            y: center.y + r * sin(angle)
                        )
                        if i == 0 {
                            path.move(to: point)
                        } else {
                            path.addLine(to: point)
                        }
                    }
                    path.closeSubpath()

                    context.opacity = opacity * (0.4 + Double(avgLevel) * 0.6)
                    context.fill(path, with: .color(baseColor.opacity(0.08 + Double(ring) * 0.04)))
                    context.stroke(path, with: .color(baseColor.opacity(0.6)), lineWidth: 1.5)
                }

                let innerRadius = baseRadius * 0.6 + avgLevel * baseRadius * 0.15
                let innerCircle = Path(ellipseIn: CGRect(
                    x: center.x - innerRadius,
                    y: center.y - innerRadius,
                    width: innerRadius * 2,
                    height: innerRadius * 2
                ))
                context.fill(innerCircle, with: .color(baseColor.opacity(0.2)))
                context.stroke(innerCircle, with: .color(baseColor.opacity(0.8)), lineWidth: 2)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: agentState)
    }
}
