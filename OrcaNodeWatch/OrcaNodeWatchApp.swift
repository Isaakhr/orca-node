import SwiftUI

@main
struct OrcaNodeWatchApp: App {
    var body: some Scene {
        WindowGroup {
            WatchStatusView()
        }
    }
}

struct Agent: Codable, Identifiable {
    let orcaSessionId: String
    let workspace: String?
    let agent: String?
    let state: String?
    var id: String { orcaSessionId }
}

struct AgentsResponse: Codable {
    let ok: Bool
    let counts: Counts?
    let agents: [Agent]?

    struct Counts: Codable {
        let working: Int?
        let targetAgents: Int?
    }
}

struct WatchStatusView: View {
    @State private var agents: [Agent] = []
    @State private var working: Int = 0
    @State private var errorText: String = ""

    var body: some View {
        List {
            Section {
                Text("ONLINE · \(working) WORKING").font(.headline)
                if !errorText.isEmpty {
                    Text(errorText)
                        .font(.caption2)
                        .foregroundStyle(.red)
                }
            }
            ForEach(agents) { a in
                VStack(alignment: .leading, spacing: 2) {
                    Text(a.workspace ?? a.agent ?? "agent").font(.body)
                    Text("\(a.agent ?? "") · \(a.state ?? "")")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Section {
                Button("REFRESH") {
                    Task { await fetchStatus() }
                }
            }
        }
        .task { await fetchStatus() }
    }

    func fetchStatus() async {
        guard let url = BridgeConfig.url("/api/agents") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let r = try JSONDecoder().decode(AgentsResponse.self, from: data)
            agents = r.agents ?? []
            working = r.counts?.working ?? 0
            errorText = ""
        } catch {
            errorText = "OFFLINE"
        }
    }
}
