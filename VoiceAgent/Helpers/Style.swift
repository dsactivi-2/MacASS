import SwiftUI

extension CGFloat {
    /// The grid spacing used as a design unit.
    static let grid: Self = 4

    #if os(visionOS)
        /// The corner radius for the platform-specific UI elements.
        static let cornerRadiusPerPlatform: Self = 11.5 * grid
    #else
        /// The corner radius for the platform-specific UI elements.
        static let cornerRadiusPerPlatform: Self = 3 * grid
    #endif

    /// The corner radius for the small UI elements.
    static let cornerRadiusSmall: Self = 3 * grid

    /// The corner radius for the large UI elements.
    static let cornerRadiusLarge: Self = 4 * grid

    #if os(iOS)
        /// The smallest side of anything that can be tapped or clicked.
        static let minTarget: Self = 11 * grid
    #else
        /// The smallest side of anything that can be tapped or clicked.
        static let minTarget: Self = 8 * grid
    #endif
}

struct ProminentButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.brand(.text, 16, weight: 600))
            .foregroundStyle(.onAction)
            .background(.action.opacity(configuration.isPressed ? 0.75 : 1))
            .clipShape(RoundedRectangle(cornerRadius: .cornerRadiusSmall))
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.brand(.text, 14, weight: 600))
            .foregroundStyle(.fgAccent)
            .padding(.horizontal, 4 * .grid)
            .frame(minHeight: .minTarget)
            .background(configuration.isPressed ? .bg3 : .bg1, in: RoundedRectangle(cornerRadius: .cornerRadiusSmall))
            .overlay(RoundedRectangle(cornerRadius: .cornerRadiusSmall).strokeBorder(.separator1, lineWidth: 1))
            .contentShape(Rectangle())
    }
}

struct RoundButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(isEnabled ? .onAction : .fg3)
            .background(isEnabled ? .action.opacity(configuration.isPressed ? 0.75 : 1) : .bg3)
            .clipShape(Circle())
    }
}

struct ControlBarButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled

    var isToggled: Bool = false
    let foregroundColor: Color
    let backgroundColor: Color
    let borderColor: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(isEnabled ? foregroundColor.opacity(configuration.isPressed ? 0.75 : 1) : borderColor)
            .background(
                RoundedRectangle(cornerRadius: .cornerRadiusPerPlatform)
                    .fill(isToggled ? backgroundColor : .clear)
            )
    }
}

struct BlurredTop: ViewModifier {
    func body(content: Content) -> some View {
        content.mask(
            LinearGradient(
                gradient: Gradient(colors: [.clear, .black, .black]),
                startPoint: .top,
                endPoint: .init(x: 0.5, y: 0.2)
            )
        )
    }
}

struct Shimmering: ViewModifier {
    @State private var isShimmering = false

    func body(content: Content) -> some View {
        content
            .mask(
                LinearGradient(
                    colors: [
                        .black.opacity(0.4),
                        .black,
                        .black,
                        .black.opacity(0.4),
                    ],
                    startPoint: isShimmering ? UnitPoint(x: 1, y: 0) : UnitPoint(x: -1, y: 0),
                    endPoint: isShimmering ? UnitPoint(x: 2, y: 0) : UnitPoint(x: 0, y: 0)
                )
                .animation(.linear(duration: 2).repeatForever(autoreverses: false), value: isShimmering)
            )
            .onAppear {
                isShimmering = true
            }
    }
}

extension View {
    func blurredTop() -> some View {
        modifier(BlurredTop())
    }

    func shimmering() -> some View {
        modifier(Shimmering())
    }

    /// Brand surfaces for settings lists and forms instead of the gray and black of the system.
    func brandForm() -> some View {
        formStyle(.grouped)
            .scrollContentBackground(.hidden)
        #if os(macOS)
            .background(.bg1)
        #else
            .background(.bg2)
        #endif
    }
}
