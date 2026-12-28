import SwiftUI

extension EnvironmentValues {
    @Entry var voiceEnabled: Bool = true
    @Entry var videoEnabled: Bool = true
    @Entry var textEnabled: Bool = true
    /// Starts light on purpose, even on a dark system. The choice lasts until the app quits.
    @Entry var darkMode: Binding<Bool> = .constant(false)
    @Entry var namespace: Namespace.ID? // don't initialize outside View
}
