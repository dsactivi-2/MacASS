import Foundation
import LiveKit

struct AgentConfiguration: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var tokenServerID: String
    var dispatchName: String
}

@MainActor
final class AgentStore: ObservableObject {
    static let shared = AgentStore()

    private let agentsKey = "savedAgents"
    private let selectedKey = "selectedAgentID"

    @Published var agents: [AgentConfiguration] {
        didSet { save() }
    }

    @Published var selectedAgentID: UUID {
        didSet { UserDefaults.standard.set(selectedAgentID.uuidString, forKey: selectedKey) }
    }

    var selectedAgent: AgentConfiguration? {
        agents.first(where: { $0.id == selectedAgentID })
    }

    private init() {
        var loaded: [AgentConfiguration]
        if let data = UserDefaults.standard.data(forKey: agentsKey),
           var decoded = try? JSONDecoder().decode([AgentConfiguration].self, from: data)
        {
            decoded.removeAll { $0.name == "LiveKit Demo" }
            loaded = decoded
        } else {
            loaded = []
        }

        agents = loaded

        if let idString = UserDefaults.standard.string(forKey: selectedKey),
           let id = UUID(uuidString: idString)
        {
            selectedAgentID = id
        } else {
            selectedAgentID = loaded.first?.id ?? UUID()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(agents) {
            UserDefaults.standard.set(data, forKey: agentsKey)
        }
    }

    func addAgent(name: String, tokenServerID: String, dispatchName: String) {
        let agent = AgentConfiguration(id: UUID(), name: name, tokenServerID: tokenServerID, dispatchName: dispatchName)
        agents.append(agent)
        selectedAgentID = agent.id
    }

    func deleteAgent(_ agent: AgentConfiguration) {
        agents.removeAll { $0.id == agent.id }
        if selectedAgentID == agent.id {
            selectedAgentID = agents.first?.id ?? UUID()
        }
    }

    func updateAgent(_ agent: AgentConfiguration) {
        if let index = agents.firstIndex(where: { $0.id == agent.id }) {
            agents[index] = agent
        }
    }
}
