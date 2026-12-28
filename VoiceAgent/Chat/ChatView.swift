import LiveKitComponents
import SwiftUI

struct ChatView: View {
    @EnvironmentObject private var session: Session

    var body: some View {
        ChatScrollView(messageBuilder: message)
            .padding(.horizontal)
            .animation(.default, value: session.messages)
    }

    private func message(_ message: ReceivedMessage) -> some View {
        ZStack {
            switch message.content {
            case let .userTranscript(text), let .userInput(text):
                userTranscript(text)
            case let .agentTranscript(text):
                agentTranscript(text)
            }
        }
    }

    private func userTranscript(_ text: String) -> some View {
        HStack {
            Spacer(minLength: 4 * .grid)
            Text(text.trimmingCharacters(in: .whitespacesAndNewlines))
                .foregroundStyle(.onAction)
                .modifier(Bubble(color: .action, bottomTrailing: .grid))
        }
    }

    private func agentTranscript(_ text: String) -> some View {
        HStack {
            Text(text.trimmingCharacters(in: .whitespacesAndNewlines))
                .foregroundStyle(.fg1)
                .modifier(Bubble(color: .wash, bottomLeading: .grid))
            Spacer(minLength: 4 * .grid)
        }
    }
}

/// A chat bubble. The small corner points to the side of whoever is speaking.
private struct Bubble: ViewModifier {
    let color: Color
    var bottomLeading: CGFloat = .cornerRadiusLarge
    var bottomTrailing: CGFloat = .cornerRadiusLarge

    func body(content: Content) -> some View {
        content
            .font(.brand(.text, 16))
            .padding(.horizontal, 4 * .grid)
            .padding(.vertical, 3 * .grid)
            .background(color, in: UnevenRoundedRectangle(
                topLeadingRadius: .cornerRadiusLarge,
                bottomLeadingRadius: bottomLeading,
                bottomTrailingRadius: bottomTrailing,
                topTrailingRadius: .cornerRadiusLarge
            ))
    }
}
