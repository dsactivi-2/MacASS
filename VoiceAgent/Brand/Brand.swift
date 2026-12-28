import CoreText
import LiveKit
import SwiftUI

/// The brand typefaces. Files in `Brand/Fonts` come from dsactivi-2/CI-Desings, converted from WOFF2 to TTF.
enum BrandTypeface: String, CaseIterable {
    case title = "outfit"
    case text = "inter"
    case technical = "jetbrains-mono"

    /// Loaded straight from the bundle, so no Info.plist entries are needed on either platform.
    fileprivate static let descriptors: [Self: CTFontDescriptor] = Dictionary(
        uniqueKeysWithValues: allCases.compactMap { typeface in
            guard let url = Bundle.main.url(forResource: typeface.rawValue, withExtension: "ttf"),
                  let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
                  let first = descriptors.first
            else { return nil }
            return (typeface, first)
        }
    )
}

extension Font {
    /// A brand font at a fixed size. Falls back to the system font if the file is missing.
    static func brand(_ typeface: BrandTypeface = .text, _ size: CGFloat, weight: CGFloat? = nil) -> Font {
        guard let descriptor = BrandTypeface.descriptors[typeface] else { return .system(size: size) }
        let weightAxis = 0x7767_6874 as CFNumber // "wght"
        let weight = weight ?? (typeface == .title ? 570 : 400)
        return Font(CTFontCreateWithFontDescriptor(
            CTFontDescriptorCreateCopyWithVariation(descriptor, weightAxis, weight), size, nil
        ))
    }
}

/// The brand mark on its white plate, with a quarter of its width left free on every side.
struct BrandLogo: View {
    /// The width of the mark itself. The brand rules ask for at least 40 points.
    var width: CGFloat = 10 * .grid

    var body: some View {
        Image("ActiViLogo")
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .padding(width / 4)
            .background(.white, in: RoundedRectangle(cornerRadius: width * 0.35))
            .accessibilityHidden(true)
    }
}

/// The top bar with the app name and the labeled switch between light and dark.
struct HeaderView: View {
    var showsLogo = true

    @Environment(\.darkMode) private var darkMode

    private let appName = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? ""

    var body: some View {
        HStack(spacing: 2 * .grid) {
            if showsLogo {
                BrandLogo()
                Text(appName)
                    .font(.brand(.title, 22))
                    .foregroundStyle(.fg1)
            }
            Spacer()
            Button(darkMode.wrappedValue ? "Hell" : "Dunkel") {
                darkMode.wrappedValue.toggle()
            }
            .buttonStyle(SecondaryButtonStyle())
        }
        .padding(.horizontal, 4 * .grid)
        .padding(.vertical, .grid)
        .background(.bg1) // An avatar video may reach up behind the bar.
    }
}

extension AgentState? {
    /// The state in words. Colors never stand alone.
    var label: String {
        switch self {
        case .initializing: "Startet..."
        case .listening: "Hört zu"
        case .thinking: "Denkt nach..."
        case .speaking: "Spricht"
        case .idle: "Bereit"
        case .none: "Verbinde..."
        @unknown default: "Verbunden"
        }
    }

    var color: Color {
        switch self {
        case .listening: .fgAccent
        case .thinking, .initializing: .fgModerate
        case .speaking: .fgSuccess
        default: .fg3
        }
    }
}
