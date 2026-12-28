import SwiftUI

struct SetupRequiredView: View {
    @EnvironmentObject private var agentStore: AgentStore
    @State private var settingsPresented = false

    var body: some View {
        VStack(spacing: 8 * .grid) {
            BrandLogo(width: 20 * .grid)

            VStack(spacing: 2 * .grid) {
                Text("Agent einrichten")
                    .font(.brand(.title, 22))
                    .foregroundStyle(.fg1)

                Text("Bitte zuerst einen Agent konfigurieren, um eine Verbindung herzustellen.")
                    .font(.brand(.text, 14))
                    .foregroundStyle(.fg3)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            }

            Button {
                settingsPresented = true
            } label: {
                HStack {
                    Spacer()
                    Label("Agent einrichten", systemImage: "gear")
                    Spacer()
                }
                .frame(width: 58 * .grid, height: 11 * .grid)
            }
            .buttonStyle(ProminentButtonStyle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .top) {
            HeaderView(showsLogo: false)
        }
        .background(.bg1)
        .sheet(isPresented: $settingsPresented) {
            SettingsView(store: agentStore)
        }
    }
}
