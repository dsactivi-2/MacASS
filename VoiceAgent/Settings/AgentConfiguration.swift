import Foundation
import LiveKit

struct AgentConfiguration: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var tokenServerID: String
    var dispatchName: String
    var isHomepageAgent: Bool

    static let liveKitHomepage = AgentConfiguration(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!,
        name: "LiveKit Demo",
        tokenServerID: "",
        dispatchName: "",
        isHomepageAgent: true
    )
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

    var selectedAgent: AgentConfiguration {
        agents.first(where: { $0.id == selectedAgentID }) ?? .liveKitHomepage
    }

    private init() {
        if let data = UserDefaults.standard.data(forKey: agentsKey),
           let decoded = try? JSONDecoder().decode([AgentConfiguration].self, from: data)
        {
            agents = decoded
        } else {
            agents = [.liveKitHomepage]
        }

        if let idString = UserDefaults.standard.string(forKey: selectedKey),
           let id = UUID(uuidString: idString)
        {
            selectedAgentID = id
        } else {
            selectedAgentID = AgentConfiguration.liveKitHomepage.id
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(agents) {
            UserDefaults.standard.set(data, forKey: agentsKey)
        }
    }

    func addAgent(name: String, tokenServerID: String, dispatchName: String) {
        let agent = AgentConfiguration(id: UUID(), name: name, tokenServerID: tokenServerID, dispatchName: dispatchName, isHomepageAgent: false)
        agents.append(agent)
        selectedAgentID = agent.id
    }

    func deleteAgent(_ agent: AgentConfiguration) {
        guard !agent.isHomepageAgent else { return }
        agents.removeAll { $0.id == agent.id }
        if selectedAgentID == agent.id {
            selectedAgentID = AgentConfiguration.liveKitHomepage.id
        }
    }

    func updateAgent(_ agent: AgentConfiguration) {
        if let index = agents.firstIndex(where: { $0.id == agent.id }) {
            agents[index] = agent
        }
    }
}
