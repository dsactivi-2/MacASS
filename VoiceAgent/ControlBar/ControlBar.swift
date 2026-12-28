import LiveKit
import LiveKitComponents

struct ControlBar: View {
    @EnvironmentObject private var session: Session
    @EnvironmentObject private var localMedia: LocalMedia
    @EnvironmentObject private var agentStore: AgentStore

    @Binding var chat: Bool
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.voiceEnabled) private var voiceEnabled
    @Environment(\.videoEnabled) private var videoEnabled
    @Environment(\.textEnabled) private var textEnabled

    @State private var audioOptionsPresented = false
    @State private var settingsPresented = false
    @State private var isNarrow = false

    private enum Constants {
        #if os(iOS)
            /// Narrow enough for every button to stay on the screen of an iPhone.
            static let buttonWidth: CGFloat = 11 * .grid
            /// Room for every button plus the state dot on an iPhone. Below that, as with
            /// Display Zoom (320 points), the dot is left out so that every button fits.
            static let fullWidth: CGFloat = 90 * .grid
        #else
            static let buttonWidth: CGFloat = 16 * .grid
        #endif
        static let buttonHeight: CGFloat = 11 * .grid
    }

    var body: some View {
        #if os(iOS)
            // The frame follows the available width even if the bar itself is wider.
            // One bar for both widths keeps an open sheet or popover alive on rotation.
            bar()
                .frame(minWidth: 0, maxWidth: .infinity)
                .onGeometryChange(for: Bool.self) { $0.size.width < Constants.fullWidth } action: { isNarrow = $0 }
        #else
            // The bar sets the minimum width of the window.
            bar()
        #endif
    }

    private func bar() -> some View {
        HStack(spacing: .zero) {
            biggerSpacer()
            if !isNarrow {
                agentStateDot()
                flexibleSpacer()
            }
            if voiceEnabled {
                audioControls()
                flexibleSpacer()
            }
            if videoEnabled {
                videoControls()
                flexibleSpacer()
                screenShareButton()
                flexibleSpacer()
            }
            if textEnabled {
                textInputButton()
                flexibleSpacer()
            }
            settingsButton()
            flexibleSpacer()
            disconnectButton()
            biggerSpacer()
        }
        .buttonStyle(
            ControlBarButtonStyle(
                foregroundColor: .fg1,
                backgroundColor: .bg3,
                borderColor: .separator1
            )
        )
        .font(.system(size: 17, weight: .medium))
        .frame(height: 15 * .grid)
        #if !os(visionOS)
            .overlay(
                RoundedRectangle(cornerRadius: 7.5 * .grid)
                    .strokeBorder(.separator1, lineWidth: 1)
            )
            .background(
                RoundedRectangle(cornerRadius: 7.5 * .grid)
                    .fill(.bg2)
                    .shadow(color: .fgAccent.opacity(0.1), radius: 10, y: 4)
            )
            .safeAreaPadding(.bottom, 8 * .grid)
            .safeAreaPadding(.horizontal, horizontalSizeClass == .regular ? 16 * .grid : isNarrow ? .grid : 3 * .grid)
        #endif
    }

    private func flexibleSpacer() -> some View {
        Spacer(minLength: 0)
            .frame(maxWidth: horizontalSizeClass == .regular ? 8 * .grid : 2 * .grid)
    }

    private func biggerSpacer() -> some View {
        Spacer(minLength: 0)
            .frame(maxWidth: horizontalSizeClass == .regular ? 8 * .grid : .infinity)
    }

    private func separator() -> some View {
        Rectangle()
            .fill(.separator1)
            .frame(width: 1, height: 3 * .grid)
    }

    private func audioControls() -> some View {
        HStack(spacing: .zero) {
            AsyncButton(action: localMedia.toggleMicrophone) {
                HStack(spacing: .grid) {
                    Image(systemName: localMedia.isMicrophoneEnabled ? "microphone.fill" : "microphone.slash.fill")
                        .transition(.symbolEffect)
                    BarAudioVisualizer(
                        audioTrack: localMedia.microphoneTrack,
                        barColor: .fg1,
                        barCount: 3,
                        barSpacingFactor: 0.1
                    )
                    .frame(width: 2 * .grid, height: 0.5 * Constants.buttonHeight)
                    .frame(maxHeight: .infinity)
                    .id(localMedia.microphoneTrack?.id)
                }
                .frame(height: Constants.buttonHeight)
                .padding(.horizontal, 2 * .grid)
                .contentShape(Rectangle())
            }
            .contextMenu {
                Button("audio.title") { audioOptionsPresented = true }
            }
            #if os(macOS)
                separator()
                AudioDeviceSelector()
                    .frame(height: Constants.buttonHeight)
            #else
                // The context menu above is not discoverable on touch platforms,
                // show an explicit affordance for the audio options.
                separator()
                Button {
                    audioOptionsPresented = true
                } label: {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 12, weight: .semibold))
                        .frame(width: Constants.buttonWidth, height: Constants.buttonHeight)
                        .contentShape(Rectangle())
                }
            #endif
        }
        .fixedSize(horizontal: true, vertical: false)
        .popover(isPresented: $audioOptionsPresented) {
            AudioOptionsSheet()
        }
    }

    private func videoControls() -> some View {
        HStack(spacing: .zero) {
            Spacer()
            AsyncButton {
                await localMedia.toggleCamera(disableScreenShare: true)
            } label: {
                Image(systemName: localMedia.isCameraEnabled ? "video.fill" : "video.slash.fill")
                    .transition(.symbolEffect)
                    .frame(height: Constants.buttonHeight)
                    .padding(.horizontal, 2 * .grid)
                    .contentShape(Rectangle())
            }
            #if os(macOS)
                separator()
                VideoDeviceSelector()
                    .frame(height: Constants.buttonHeight)
            #endif
            Spacer()
        }
        .frame(width: Constants.buttonWidth)
        .disabled(!session.agent.isConnected)
    }

    private func screenShareButton() -> some View {
        AsyncButton {
            await localMedia.toggleScreenShare(disableCamera: true)
        } label: {
            Image(systemName: "arrow.up.square.fill")
                .frame(width: Constants.buttonWidth, height: Constants.buttonHeight)
                .contentShape(Rectangle())
        }
        .buttonStyle(
            ControlBarButtonStyle(
                isToggled: localMedia.isScreenShareEnabled,
                foregroundColor: .fg1,
                backgroundColor: .bg3,
                borderColor: .separator1
            )
        )
        .disabled(!session.agent.isConnected)
    }

    private func textInputButton() -> some View {
        Button {
            chat.toggle()
        } label: {
            Image(systemName: "ellipsis.message.fill")
                .frame(width: Constants.buttonWidth, height: Constants.buttonHeight)
                .contentShape(Rectangle())
        }
        .buttonStyle(
            ControlBarButtonStyle(
                isToggled: chat,
                foregroundColor: .fg1,
                backgroundColor: .bg3,
                borderColor: .separator1
            )
        )
        .disabled(!session.agent.isConnected)
    }

    private func agentStateDot() -> some View {
        let state = session.agent.isConnected ? session.agent.agentState : nil
        return Circle()
            .fill(state.color)
            .frame(width: 2 * .grid, height: 2 * .grid)
            .animation(.easeInOut(duration: 0.3), value: state)
            .padding(.horizontal, 2 * .grid)
            .help(state.label)
            .accessibilityLabel(state.label)
    }

    private func settingsButton() -> some View {
        Button {
            settingsPresented = true
        } label: {
            Image(systemName: "gearshape.fill")
                .frame(width: Constants.buttonWidth, height: Constants.buttonHeight)
                .contentShape(Rectangle())
        }
        .sheet(isPresented: $settingsPresented) {
            SettingsView(store: agentStore)
        }
    }

    private func disconnectButton() -> some View {
        AsyncButton {
            await session.end()
            session.restoreMessageHistory([])
        } label: {
            Image(systemName: "phone.down.fill")
                .frame(width: Constants.buttonWidth, height: Constants.buttonHeight)
                .contentShape(Rectangle())
        }
        .buttonStyle(
            ControlBarButtonStyle(
                foregroundColor: .fgSerious,
                backgroundColor: .bgSerious,
                borderColor: .separatorSerious
            )
        )
        .disabled(!session.isConnected)
    }
}
