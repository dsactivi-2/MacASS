import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: AgentStore
    @Environment(\.dismiss) private var dismiss

    @State private var showAddSheet = false
    @State private var editingAgent: AgentConfiguration?

    var body: some View {
        NavigationStack {
            List {
                Section("Aktiver Agent") {
                    ForEach(store.agents) { agent in
                        agentRow(agent)
                    }
                    .onDelete { indices in
                        for index in indices {
                            let agent = store.agents[index]
                            store.deleteAgent(agent)
                        }
                    }
                }
                .listRowBackground(Color.bg1)

                Section {
                    Button {
                        showAddSheet = true
                    } label: {
                        Label("Agent hinzufügen", systemImage: "plus.circle")
                    }
                }
                .listRowBackground(Color.bg1)
            }
            .brandForm()
            .navigationTitle("Einstellungen")
            #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
            #endif
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Fertig") { dismiss() }
                    }
                }
                .sheet(isPresented: $showAddSheet) {
                    AgentEditView(store: store, mode: .add)
                }
                .sheet(item: $editingAgent) { agent in
                    AgentEditView(store: store, mode: .edit(agent))
                }
        }
        #if os(macOS)
        .frame(minWidth: 400, minHeight: 300)
        #endif
    }

    private func agentRow(_ agent: AgentConfiguration) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(agent.name)
                    .font(.brand(.text, 15, weight: 600))
                Text("ID: \(agent.tokenServerID)")
                    .font(.brand(.technical, 12))
                    .foregroundStyle(.fg3)
                    .lineLimit(1)
            }

            Spacer()

            if agent.id == store.selectedAgentID {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.fgAccent)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            store.selectedAgentID = agent.id
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                store.deleteAgent(agent)
            } label: {
                Label("Löschen", systemImage: "trash")
            }
            Button {
                editingAgent = agent
            } label: {
                Label("Bearbeiten", systemImage: "pencil")
            }
            .tint(.fgAccent)
        }
    }
}

struct AgentEditView: View {
    @ObservedObject var store: AgentStore
    @Environment(\.dismiss) private var dismiss

    enum Mode: Identifiable {
        case add
        case edit(AgentConfiguration)
        var id: String {
            switch self {
            case .add: "add"
            case let .edit(agent): agent.id.uuidString
            }
        }
    }

    let mode: Mode

    @State private var name: String = ""
    @State private var tokenServerID: String = ""
    @State private var dispatchName: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Agent-Name") {
                    TextField("Agent-Name", text: $name, prompt: Text("z.B. Mein Sales Agent"))
                }
                .listRowBackground(Color.bg1)
                Section("Token Server ID") {
                    TextField("Token Server ID", text: $tokenServerID, prompt: Text("Token Server ID aus LiveKit Cloud"))
                        .font(.brand(.technical, 13))
                }
                .listRowBackground(Color.bg1)
                Section("Agent Dispatch Name") {
                    TextField("Agent Dispatch Name", text: $dispatchName, prompt: Text("z.B. stepsales-gptlive"))
                        .font(.brand(.technical, 13))
                }
                .listRowBackground(Color.bg1)
                Section("So findest du die Werte") {
                    VStack(alignment: .leading, spacing: 8) {
                        Label {
                            Text("**Name** \u{2013} Frei w\u{00E4}hlbar, z.B. Mein Sales Agent")
                        } icon: {
                            Image(systemName: "1.circle.fill").foregroundStyle(.fgAccent)
                        }
                        Label {
                            Text("**Token Server ID** \u{2013} cloud.livekit.io \u{2192} Projekt \u{2192} Settings \u{2192} Development Token Server \u{2192} ID kopieren")
                        } icon: {
                            Image(systemName: "2.circle.fill").foregroundStyle(.fgAccent)
                        }
                        Label {
                            Text("**Dispatch Name** \u{2013} Der agent_name aus dem Agent-Code, oder: lk agent list \u{2192} Spalte Dispatch Name")
                        } icon: {
                            Image(systemName: "3.circle.fill").foregroundStyle(.fgAccent)
                        }
                    }
                    .font(.brand(.text, 13))
                    .foregroundStyle(.fg3)
                }
                .listRowBackground(Color.bg1)
            }
            .labelsHidden()
            .brandForm()
            .navigationTitle(isEditing ? "Agent bearbeiten" : "Neuer Agent")
            #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
            #endif
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Abbrechen") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Speichern") {
                            saveAgent()
                            dismiss()
                        }
                        .disabled(name.isEmpty || tokenServerID.isEmpty || dispatchName.isEmpty)
                    }
                }
                .onAppear {
                    if case let .edit(agent) = mode {
                        name = agent.name
                        tokenServerID = agent.tokenServerID
                        dispatchName = agent.dispatchName
                    }
                }
        }
        #if os(macOS)
        .frame(minWidth: 380, minHeight: 250)
        #endif
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private func saveAgent() {
        switch mode {
        case .add:
            store.addAgent(name: name, tokenServerID: tokenServerID, dispatchName: dispatchName)
        case var .edit(agent):
            agent.name = name
            agent.tokenServerID = tokenServerID
            agent.dispatchName = dispatchName
            store.updateAgent(agent)
        }
    }
}
