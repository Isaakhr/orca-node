import SwiftUI
import AVFoundation
import WatchKit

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

/// Synthesized boot SFX via AVPlayer on generated wav files (no bundled
/// audio assets, no AVAudioEngine) + wrist haptics per beat.
final class BootSfx: ObservableObject {
    private var players: [String: AVPlayer] = [:]

    func unlock() {
        if !players.isEmpty { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {}
        players["tick"] = makePlayer(name: "tick.wav", dur: 0.07) { t, end in
            sin(2 * Double.pi * 880 * t) * 0.30 * (1 - t / end)
        }
        players["glitch"] = makePlayer(name: "glitch.wav", dur: 0.22) { t, end in
            Double.random(in: -1...1) * 0.22 * (1 - t / end)
        }
        players["impact"] = makePlayer(name: "impact.wav", dur: 0.30) { t, end in
            let f = 170 + (52 - 170) * (t / end)
            return sin(2 * Double.pi * f * t) * 0.45 * (1 - t / end)
        }
        players["enter"] = makePlayer(name: "enter.wav", dur: 0.18) { t, end in
            let f = t < end / 2 ? 660.0 : 990.0
            return sin(2 * Double.pi * f * t) * 0.25 * (1 - 0.4 * t / end)
        }
        players["lock"] = makePlayer(name: "lock.wav", dur: 0.30) { t, end in
            let f = t < end / 3 ? 520.0 : (t < 2 * end / 3 ? 780.0 : 1170.0)
            return sin(2 * Double.pi * f * t) * 0.25 * (1 - 0.4 * t / end)
        }
        players = players.filter { $0.value != nil }
    }

    private func play(_ name: String) {
        guard let p = players[name] else { return }
        p.seek(to: .zero)
        p.play()
    }

    private func makePlayer(name: String, dur: Double, sample: (Double, Double) -> Double) -> AVPlayer? {
        let rate = 44100.0
        let frames = Int(rate * dur)
        var pcm = Data()
        pcm.reserveCapacity(frames * 2)
        for i in 0..<frames {
            let t = Double(i) / rate
            var v = sample(t, dur)
            if v > 1 { v = 1 }
            if v < -1 { v = -1 }
            var s = Int16(v * 32767)
            withUnsafeBytes(of: &s) { pcm.append(contentsOf: $0) }
        }
        var data = Data()
        func u32(_ v: UInt32) { var x = v; withUnsafeBytes(of: &x) { data.append(contentsOf: $0) } }
        func u16(_ v: UInt16) { var x = v; withUnsafeBytes(of: &x) { data.append(contentsOf: $0) } }
        data.append(contentsOf: "RIFF".utf8)
        u32(UInt32(36 + pcm.count))
        data.append(contentsOf: "WAVE".utf8)
        data.append(contentsOf: "fmt ".utf8)
        u32(16); u16(1); u16(1)
        u32(UInt32(rate)); u32(UInt32(rate * 2)); u16(2); u16(16)
        data.append(contentsOf: "data".utf8)
        u32(UInt32(pcm.count))
        data.append(pcm)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            return nil
        }
        let player = AVPlayer(url: url)
        player.volume = 1.0
        return player
    }

    func tick() {
        play("tick")
        WKInterfaceDevice.current().play(.click)
    }

    func glitch() {
        play("glitch")
        WKInterfaceDevice.current().play(.notification)
    }

    func impact() {
        play("impact")
        WKInterfaceDevice.current().play(.success)
    }

    func enter() {
        play("enter")
        WKInterfaceDevice.current().play(.click)
    }

    func lock() {
        play("lock")
        WKInterfaceDevice.current().play(.success)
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
    var size: CGFloat = 84
    @State private var angle: Double = 0

    var body: some View {
        ZStack {
            ForEach([1.0, 0.66, 0.33], id: \.self) { s in
                Circle()
                    .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                    .frame(width: size * s, height: size * s)
            }
            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(width: size, height: 1)
            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 1, height: size)
            Circle()
                .trim(from: 0, to: 0.22)
                .fill(OrcaPalette.orange.opacity(0.75))
                .frame(width: size, height: size)
                .rotationEffect(.degrees(angle))
            Circle()
                .fill(OrcaPalette.lime)
                .frame(width: 5, height: 5)
                .offset(x: size * 0.31, y: -size * 0.17)
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                angle = 360
            }
        }
    }
}

struct WatchBootView: View {
    @Binding var done: Bool
    @StateObject private var sfx = BootSfx()
    @State private var startDate = Date()
    @State private var microCount = 0
    @State private var barsOn = 0
    @State private var glitching = false
    @State private var stage = 0   // 0 logo · 1 bang · 2 login · 3 align · 4 wordmark · 5 retrieve
    @State private var loginUser = ""
    @State private var loginDots = 0
    @State private var loginNode = ""
    @State private var linked = false
    @State private var alignStep = 0
    @State private var locked = false
    @State private var wordmarkLetters = 0
    @State private var pct = 0

    private let microLines = [
        "MONOLITH SYSTEMS // TERMINAL_06",
        "BUILD 1.0.0 ............ OK",
        "NEURAL LINK ............ OK",
        "UPLINK ORCA NODE ....... OK",
    ]
    private let alignSteps: [(String, String)] = [
        ("SCANNING SECTOR 01", "AZ 014.2 EL 31.4"),
        ("CALIBRATING ARRAY 02", "AZ 028.7 EL 29.8"),
        ("RESOLVING FREQ 03", "AZ 041.5 EL 27.1"),
        ("PHASE ALIGNMENT 04", "AZ 056.9 EL 24.6"),
        ("NARROWING SIGNAL 05", "AZ 063.3 EL 22.0"),
        ("TRACKING NODE 06", "AZ 071.8 EL 19.7"),
        ("CONFIRMING ASSET 07", "AZ 074.2 EL 18.3"),
        ("EXTRACTION VECTOR 08", "AZ 075.0 EL 18.0"),
    ]

    var body: some View {
        VStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 1) {
                ForEach(Array(microLines.enumerated()), id: \.offset) { idx, line in
                    Text(line)
                        .font(.system(size: 7, design: .monospaced))
                        .foregroundStyle(Color.white.opacity(0.55))
                        .opacity(microCount > idx ? 1 : 0)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            ZStack {
                switch stage {
                case 0: logoStage
                case 1: bangStage
                case 2: loginStage
                case 3: alignStage
                case 4: wordmarkStage
                default: retrieveStage
                }
            }
            .frame(height: 118)

            HStack {
                Text(phaseLabel)
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundStyle(OrcaPalette.dim)
                Spacer()
                Text("\(pct)%")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.lime)
            }
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .contentShape(Rectangle())
        .onTapGesture {
            if Date().timeIntervalSince(startDate) > 1.5 {
                withAnimation(.easeOut(duration: 0.3)) { done = true }
            }
        }
        .task { await runSequence() }
    }

    private var phaseLabel: String {
        switch stage {
        case 0: return "MONOLITH"
        case 1: return "INCOMING"
        case 2: return linked ? "HANDSHAKE" : "LOGIN"
        case 3: return locked ? "LOCKED" : "RADAR ALIGNING"
        case 4: return "ORCA NODE"
        default: return "RETRIEVING DATA"
        }
    }

    private var logoStage: some View {
        VStack(spacing: 5) {
            HStack(alignment: .bottom, spacing: 6) {
                barView(on: barsOn > 0, h: 44, color: Color(red: 0.93, green: 0.95, blue: 0.92))
                barView(on: barsOn > 1, h: 28, color: OrcaPalette.orange, dy: 5)
                barView(on: barsOn > 2, h: 44, color: Color(red: 0.93, green: 0.95, blue: 0.92))
            }
            .opacity(glitching ? 0.35 : 1)
            .offset(x: glitching ? 2 : 0)
            Text("MONOLITH")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .tracking(5)
                .foregroundStyle(.white)
                .opacity(barsOn > 2 ? 1 : 0)
        }
    }

    private func barView(on: Bool, h: CGFloat, color: Color, dy: CGFloat = 0) -> some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(width: 17, height: h)
            .offset(y: dy)
            .opacity(on ? 1 : 0)
            .scaleEffect(on ? 1 : 0.6)
    }

    private var bangStage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(OrcaPalette.red)
                .frame(width: 56, height: 56)
            Text("!")
                .font(.system(size: 34, weight: .black, design: .monospaced))
                .foregroundStyle(.white)
        }
        .scaleEffect(1.15)
    }

    private var loginStage: some View {
        VStack(alignment: .leading, spacing: 4) {
            loginRow("USER", loginUser)
            loginRow("PASSWORD", String(repeating: "•", count: loginDots))
            loginRow("NODE", loginNode)
            Text(linked ? "LINK ESTABLISHED — WELCOME, ADMIN" : "ESTABLISHING SECURE LINK…")
                .font(.system(size: 8, design: .monospaced))
                .foregroundStyle(linked ? OrcaPalette.lime : OrcaPalette.dim)
                .padding(.top, 2)
        }
        .frame(width: 158, alignment: .leading)
        .padding(9)
        .background(Color(red: 0.07, green: 0.07, blue: 0.08))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Color.white.opacity(0.16), lineWidth: 1))
    }

    private func loginRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(label)
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundStyle(OrcaPalette.orange)
                .frame(width: 58, alignment: .leading)
            Text(value.isEmpty ? " " : value)
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(.white)
        }
    }

    private var alignStage: some View {
        VStack(spacing: 5) {
            RadarSweep(size: 62)
            if alignStep > 0, alignSteps.indices.contains(alignStep - 1) {
                Text(locked ? "SIGNAL RECEIVED // ASSET LOCATED" : alignSteps[alignStep - 1].0)
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundStyle(locked ? OrcaPalette.lime : .white)
                    .tracking(0.5)
                Text(locked ? "AZ 075.0 EL 18.0 · LOCK" : alignSteps[alignStep - 1].1)
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundStyle(OrcaPalette.dim)
            }
            if locked {
                Text("ASSET LOCATED")
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(OrcaPalette.lime)
                    .clipShape(RoundedRectangle(cornerRadius: 3))
            }
        }
    }

    private var wordmarkStage: some View {
        HStack(spacing: 4) {
            ForEach(Array("ORCA NODE".enumerated()), id: \.offset) { idx, ch in
                Text(String(ch))
                    .font(.system(size: 21, weight: .black, design: .monospaced))
                    .foregroundStyle(idx < 4 ? OrcaPalette.orange : .white)
                    .opacity(wordmarkLetters > idx ? 1 : 0)
                    .offset(y: wordmarkLetters > idx ? 0 : 5)
            }
        }
    }

    private var retrieveStage: some View {
        VStack(spacing: 7) {
            Text("RETRIEVING TELEMETRY")
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.8))
                .tracking(2)
            HStack(spacing: 3) {
                ForEach(0..<16, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Double(i) < Double(pct) / 100.0 * 16.0 ? OrcaPalette.lime : Color.white.opacity(0.14))
                        .frame(width: 8, height: 5)
                }
            }
            Text("ORCA NODE BUILD 1.0.0")
                .font(.system(size: 7, design: .monospaced))
                .foregroundStyle(OrcaPalette.dim)
                .tracking(1)
        }
    }

    private func nap(_ ms: UInt64) async {
        try? await Task.sleep(nanoseconds: ms * 1_000_000)
    }

    private func alive() -> Bool {
        !done && !Task.isCancelled
    }

    private func runSequence() async {
        startDate = Date()
        sfx.unlock()

        // microtext + bars build-in
        for i in 1...4 {
            if !alive() { return }
            microCount = i
            if i >= 2 {
                barsOn = i - 1
                sfx.tick()
            }
            await nap(150)
        }
        if !alive() { return }
        barsOn = 3
        await nap(320)

        // glitch flicker
        if !alive() { return }
        sfx.glitch()
        for _ in 0..<3 {
            glitching.toggle()
            await nap(70)
        }
        glitching = false
        await nap(240)

        // bang
        if !alive() { return }
        withAnimation(.easeOut(duration: 0.15)) { stage = 1 }
        sfx.impact()
        pct = 24
        await nap(520)

        // login typing
        if !alive() { return }
        withAnimation(.easeInOut(duration: 0.25)) { stage = 2 }
        pct = 42
        for ch in "ADMIN_01480" {
            if !alive() { return }
            loginUser.append(ch)
            await nap(48)
        }
        sfx.tick()
        for d in 1...8 {
            if !alive() { return }
            loginDots = d
            await nap(65)
        }
        for ch in "TERMINAL_06" {
            if !alive() { return }
            loginNode.append(ch)
            await nap(48)
        }
        pct = 60
        linked = true
        sfx.enter()
        await nap(650)

        // radar alignment
        if !alive() { return }
        withAnimation(.easeInOut(duration: 0.25)) { stage = 3 }
        pct = 68
        for i in 1...8 {
            if !alive() { return }
            alignStep = i
            sfx.tick()
            pct = 68 + i * 3
            await nap(270)
        }
        locked = true
        sfx.lock()
        pct = 92
        await nap(650)

        // wordmark resolve
        if !alive() { return }
        withAnimation(.easeInOut(duration: 0.25)) { stage = 4 }
        for i in 1...9 {
            if !alive() { return }
            withAnimation(.easeOut(duration: 0.15)) { wordmarkLetters = i }
            await nap(80)
        }
        sfx.impact()
        await nap(550)

        // retrieving segments
        if !alive() { return }
        withAnimation(.easeInOut(duration: 0.25)) { stage = 5 }
        var p = 0
        while p < 100 {
            if !alive() { return }
            p = min(100, p + 7)
            pct = p
            if p % 28 < 7 { sfx.tick() }
            await nap(65)
        }
        await nap(380)
        if !alive() { return }
        sfx.enter()
        withAnimation(.easeOut(duration: 0.35)) { done = true }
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
