import SwiftUI

enum OrcaPalette {
    static let orange = Color(red: 1.0, green: 0.42, blue: 0.0)      // #FF6A00
    static let lime = Color(red: 0.72, green: 1.0, blue: 0.0)        // #B8FF00
    static let red = Color(red: 1.0, green: 0.18, blue: 0.18)        // #FF2F2F
    static let dim = Color(red: 0.55, green: 0.55, blue: 0.58)
}

@main
struct OrcaNodeWatchApp: App {
    var body: some Scene {
        WindowGroup {
            WatchRootView()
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

struct LogoMark: View {
    var width: CGFloat = 58

    private var barColor: Color { Color(red: 0.93, green: 0.95, blue: 0.92) }

    var body: some View {
        HStack(alignment: .bottom, spacing: width * 0.09) {
            bar(height: width * 0.62, color: barColor)
            bar(height: width * 0.40, color: OrcaPalette.orange, offsetY: width * 0.07)
            bar(height: width * 0.62, color: barColor)
        }
        .frame(width: width, height: width * 0.72, alignment: .bottom)
    }

    private func bar(height: CGFloat, color: Color, offsetY: CGFloat = 0) -> some View {
        RoundedRectangle(cornerRadius: width * 0.035)
            .fill(color)
            .frame(width: width * 0.24, height: height)
            .offset(y: offsetY)
    }
}

struct RadarSweep: View {
    @State private var angle: Double = 0

    var body: some View {
        ZStack {
            ForEach([1.0, 0.66, 0.33], id: \.self) { s in
                Circle()
                    .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                    .frame(width: 84 * s, height: 84 * s)
            }
            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 84, height: 1)
            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 1, height: 84)
            Circle()
                .trim(from: 0, to: 0.22)
                .fill(OrcaPalette.orange.opacity(0.75))
                .frame(width: 84, height: 84)
                .rotationEffect(.degrees(angle))
            Circle()
                .fill(OrcaPalette.lime)
                .frame(width: 5, height: 5)
                .offset(x: 26, y: -14)
        }
        .frame(width: 84, height: 84)
        .onAppear {
            withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                angle = 360
            }
        }
    }
}

struct WatchBootView: View {
    @Binding var done: Bool
    @State private var step = 0
    @State private var wordmarkOn = false

    private let lines = [
        "SYS_INITIALISING",
        "NEURAL LINK ....... OK",
        "UPLINK ORCA NODE .. OK",
        "AGENT BUS ......... OK",
    ]

    var body: some View {
        VStack(spacing: 7) {
            Text("MONOLITH SYSTEMS // TERMINAL_06")
                .font(.system(size: 7, design: .monospaced))
                .foregroundStyle(OrcaPalette.dim)
                .tracking(1)
                .opacity(step >= 0 ? 1 : 0)

            LogoMark(width: 56)
                .opacity(wordmarkOn ? 1 : 0)
                .offset(y: wordmarkOn ? 0 : 6)

            HStack(spacing: 3) {
                Text("ORCA")
                    .foregroundStyle(OrcaPalette.orange)
                Text("NODE")
                    .foregroundStyle(.white)
            }
            .font(.system(size: 19, weight: .bold, design: .monospaced))
            .tracking(4)
            .opacity(wordmarkOn ? 1 : 0)

            RadarSweep()
                .opacity(wordmarkOn ? 1 : 0)

            VStack(alignment: .leading, spacing: 2) {
                ForEach(Array(lines.enumerated()), id: \.offset) { idx, line in
                    Text(line)
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(idx == 0 ? OrcaPalette.red : Color.white.opacity(0.85))
                        .tracking(0.5)
                        .opacity(step > idx ? 1 : 0)
                }
            }
            .frame(width: 150, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeOut(duration: 0.3)) { done = true }
        }
        .task {
            try? await Task.sleep(nanoseconds: 150_000_000)
            withAnimation(.easeOut(duration: 0.35)) { wordmarkOn = true }
            for i in lines.indices {
                try? await Task.sleep(nanoseconds: 420_000_000)
                if done { return }
                withAnimation(.easeIn(duration: 0.18)) { step = i + 1 }
            }
            try? await Task.sleep(nanoseconds: 450_000_000)
            if !done {
                withAnimation(.easeOut(duration: 0.35)) { done = true }
            }
        }
    }
}

struct WatchRootView: View {
    @State private var booted = false
    @State private var bootID = UUID()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if booted {
                WatchStatusView(onReplay: {
                    bootID = UUID()
                    booted = false
                })
                    .transition(.opacity)
            } else {
                WatchBootView(done: $booted)
                    .id(bootID)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: booted)
    }
}

struct WatchStatusView: View {
    var onReplay: () -> Void = {}
    @State private var agents: [Agent] = []
    @State private var online = false
    @State private var errorText: String = ""
    @State private var refreshing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 7) {
                header
                Rectangle()
                    .fill(OrcaPalette.orange.opacity(0.65))
                    .frame(height: 1)

                HStack(spacing: 4) {
                    Text("\(agents.count) AGENTS")
                        .foregroundStyle(.white)
                    Text("·")
                        .foregroundStyle(OrcaPalette.dim)
                    Text("\(workingCount) WORKING")
                        .foregroundStyle(OrcaPalette.lime)
                }
                .font(.system(size: 11, weight: .semibold, design: .monospaced))

                if !errorText.isEmpty {
                    Text(errorText)
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(OrcaPalette.red)
                }

                ForEach(groupedWorkspaces, id: \.self) { ws in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(ws.uppercased())
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundStyle(OrcaPalette.orange)
                                .tracking(1)
                            Spacer()
                            Text("\(agentsIn(ws).count)")
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(OrcaPalette.dim)
                        }
                        ForEach(agentsIn(ws)) { a in
                            agentRow(a)
                        }
                    }
                    .padding(.top, 3)
                }

                Button {
                    Task { await fetchStatus() }
                } label: {
                    Text(refreshing ? "LINKING…" : "REFRESH")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(OrcaPalette.orange)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .strokeBorder(OrcaPalette.orange, lineWidth: 1.2)
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, 5)

                Button {
                    onReplay()
                } label: {
                    Text("REPLAY BOOT ↺")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(OrcaPalette.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
        }
        .background(Color.black)
        .task { await fetchStatus() }
    }

    private var header: some View {
        HStack(spacing: 7) {
            LogoMark(width: 26)
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 3) {
                    Text("ORCA")
                        .foregroundStyle(OrcaPalette.orange)
                    Text("NODE")
                        .foregroundStyle(.white)
                }
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .tracking(2)
                Text("ORCA TERMINAL")
                    .font(.system(size: 7, design: .monospaced))
                    .foregroundStyle(OrcaPalette.dim)
                    .tracking(1)
            }
            Spacer()
            Circle()
                .fill(online ? OrcaPalette.lime : OrcaPalette.red)
                .frame(width: 7, height: 7)
            Text(online ? "ONLINE" : "OFFLINE")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(online ? OrcaPalette.lime : OrcaPalette.red)
        }
    }

    private func agentRow(_ a: Agent) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Circle()
                .fill(stateColor(a.state))
                .frame(width: 6, height: 6)
                .padding(.top, 4)
            VStack(alignment: .leading, spacing: 1) {
                Text(a.agent ?? "agent")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                Text((a.state ?? "").uppercased())
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(stateColor(a.state))
            }
            Spacer()
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 5)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private var workingCount: Int {
        agents.filter { isWorking($0.state) }.count
    }

    private var groupedWorkspaces: [String] {
        var seen = Set<String>()
        var ordered: [String] = []
        for a in agents {
            let ws = a.workspace ?? "AGENTS"
            if !seen.contains(ws) {
                seen.insert(ws)
                ordered.append(ws)
            }
        }
        return ordered.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    private func agentsIn(_ ws: String) -> [Agent] {
        agents.filter { ($0.workspace ?? "AGENTS") == ws }
    }

    private func isWorking(_ state: String?) -> Bool {
        guard let s = state?.lowercased() else { return false }
        return s.contains("work") || s.contains("run") || s.contains("active") || s.contains("busy")
    }

    private func stateColor(_ state: String?) -> Color {
        guard let s = state?.lowercased(), !s.isEmpty else { return OrcaPalette.dim }
        if isWorking(s) { return OrcaPalette.lime }
        if s.contains("error") || s.contains("fail") || s.contains("dead") { return OrcaPalette.red }
        if s.contains("wait") || s.contains("paus") || s.contains("queue") || s.contains("idle") { return OrcaPalette.orange }
        if s.contains("done") { return Color.white.opacity(0.55) }
        return OrcaPalette.dim
    }

    func fetchStatus() async {
        refreshing = true
        defer { refreshing = false }
        guard let url = BridgeConfig.url("/api/agents") else {
            online = false
            errorText = "OFFLINE · NO BRIDGE URL"
            return
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let r = try JSONDecoder().decode(AgentsResponse.self, from: data)
            agents = r.agents ?? []
            online = r.ok
            errorText = r.ok ? "" : "OFFLINE"
        } catch {
            online = false
            errorText = "OFFLINE · BRIDGE UNREACHABLE"
        }
    }
}
