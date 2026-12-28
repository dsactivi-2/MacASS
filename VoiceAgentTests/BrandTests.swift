import LiveKit
import SwiftUI
import Testing

@testable import VoiceAgent

// MARK: – AgentState?.label

@Suite("AgentState label per state")
struct AgentStateLabelTests {
    @Test func listeningLabel() {
        let state: AgentState? = .listening
        #expect(state.label == "Hört zu")
    }

    @Test func thinkingLabel() {
        let state: AgentState? = .thinking
        #expect(state.label == "Denkt nach...")
    }

    @Test func initializingLabel() {
        let state: AgentState? = .initializing
        #expect(state.label == "Startet...")
    }

    @Test func speakingLabel() {
        let state: AgentState? = .speaking
        #expect(state.label == "Spricht")
    }

    @Test func idleLabel() {
        let state: AgentState? = .idle
        #expect(state.label == "Bereit")
    }

    @Test func noneLabel() {
        let state: AgentState? = nil
        #expect(state.label == "Verbinde...")
    }
}

// MARK: – AgentState?.color

@Suite("AgentState color per state")
struct AgentStateColorTests {
    @Test func listeningColor() {
        let state: AgentState? = .listening
        #expect(state.color == Color("fgAccent", bundle: .main))
    }

    @Test func thinkingColor() {
        let state: AgentState? = .thinking
        #expect(state.color == Color("fgModerate", bundle: .main))
    }

    @Test func initializingColor() {
        let state: AgentState? = .initializing
        #expect(state.color == Color("fgModerate", bundle: .main))
    }

    @Test func speakingColor() {
        let state: AgentState? = .speaking
        #expect(state.color == Color("fgSuccess", bundle: .main))
    }

    @Test func idleColor() {
        let state: AgentState? = .idle
        #expect(state.color == Color("fg3", bundle: .main))
    }

    @Test func noneColor() {
        let state: AgentState? = nil
        #expect(state.color == Color("fg3", bundle: .main))
    }
}

// MARK: – Visualizer path: AgentState?(value).color

@Suite("Visualizer baseColor path")
struct VisualizerBaseColorTests {
    @Test func optionalInitListening() {
        let nonOptional: AgentState = .listening
        let viaInit = AgentState?(nonOptional).color
        let viaSome = AgentState?.some(nonOptional).color
        #expect(viaInit == viaSome)
    }

    @Test func optionalInitSpeaking() {
        let nonOptional: AgentState = .speaking
        let viaInit = AgentState?(nonOptional).color
        let viaSome = AgentState?.some(nonOptional).color
        #expect(viaInit == viaSome)
    }

    @Test func optionalInitThinking() {
        let nonOptional: AgentState = .thinking
        let viaInit = AgentState?(nonOptional).color
        let viaSome = AgentState?.some(nonOptional).color
        #expect(viaInit == viaSome)
    }

    @Test func eachStateGetsDifferentColor() {
        let listening = AgentState?(.listening).color
        let speaking = AgentState?(.speaking).color
        let thinking = AgentState?(.thinking).color
        #expect(listening != speaking)
        #expect(listening != thinking)
        #expect(speaking != thinking)
    }
}
