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
    let kind: String?
    let updatedAt: Double?
    let lastAssistantMessage: String?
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

/// Boot feedback: wrist haptics only by request (no audible audio).
final class BootSfx: ObservableObject {
    func unlock() {}

    func tick() {
        WKInterfaceDevice.current().play(.click)
    }

    func glitch() {
        WKInterfaceDevice.current().play(.notification)
    }

    func impact() {
        WKInterfaceDevice.current().play(.failure)
    }

    func enter() {
        WKInterfaceDevice.current().play(.directionUp)
    }

    func lock() {
        WKInterfaceDevice.current().play(.success)
    }
}

struct LogoMark: View {
    var width: CGFloat = 58

    private let bar1: [(CGFloat, CGFloat)] = [(14,8),(26,8),(32,14),(32,68),(26,74),(14,74),(8,68),(8,14)]
    private let bar2: [(CGFloat, CGFloat)] = [(42,24),(54,24),(60,30),(60,74),(54,80),(42,80),(36,74),(36,30)]
    private let bar3: [(CGFloat, CGFloat)] = [(70,8),(82,8),(88,14),(88,68),(82,74),(70,74),(64,68),(64,14)]

    var body: some View {
        ZStack {
            barPath(bar1)
            barPath(bar2)
            barPath(bar3)
        }
        .frame(width: width, height: width * 84 / 96)
        .shadow(color: OrcaPalette.orange.opacity(0.35), radius: 6)
    }

    private func barPath(_ pts: [(CGFloat, CGFloat)]) -> some View {
        let s = width / 96
        return Path { path in
            path.move(to: CGPoint(x: pts[0].0 * s, y: pts[0].1 * s))
            for pt in pts.dropFirst() {
                path.addLine(to: CGPoint(x: pt.0 * s, y: pt.1 * s))
            }
            path.closeSubpath()
        }
        .fill(OrcaPalette.orange)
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
    @State private var showSkip = false
    @State private var microCount = 0
    @State private var barsOn = 0
    @State private var lettersOn = 0
    @State private var tickOn = false
    @State private var tickIdx = 0
    @State private var glitching = false
    @State private var burstOn = false
    @State private var burstT: Double = 0
    @State private var driftGo = false
    @State private var stage = 0   // 0 logo · 1 login · 2 align · 3 wordmark · 4 retrieve
    @State private var bangOn = false
    @State private var fieldsOn = 0
    @State private var stampOn = false
    @State private var loginUser = ""
    @State private var loginDots = 0
    @State private var loginNode = ""
    @State private var linked = false
    @State private var alignStep = 0
    @State private var locked = false
    @State private var alignFlash = false
    @State private var wordLetters = 0
    @State private var wordShrink = false
    @State private var ghostUp = false
    @State private var pct = 0

    private let microLines = [
        "MONOLITH SYSTEMS // TERMINAL_06",
        "BUILD 1.0.0 ............ OK",
        "NEURAL LINK ............ OK",
        "UPLINK ORCA NODE ....... OK",
    ]
    private let alignSteps: [(String, String, String)] = [
        ("SCANNING SECTOR 01", "AZ 014.2 EL 31.4", "VECTOR LOCK"),
        ("CALIBRATING ARRAY 02", "AZ 028.7 EL 29.8", "ARRAY SYNC"),
        ("RESOLVING FREQUENCY 03", "AZ 041.5 EL 27.1", "FREQ MATCH"),
        ("PHASE ALIGNMENT 04", "AZ 056.9 EL 24.6", "PHASE LOCK"),
        ("NARROWING SIGNAL 05", "AZ 063.3 EL 22.0", "SIGNAL HOLD"),
        ("TRACKING NODE 06", "AZ 071.8 EL 19.7", "NODE TRACE"),
        ("CONFIRMING ASSET 07", "AZ 074.2 EL 18.3", "ASSET FOUND"),
        ("EXTRACTION VECTOR 08", "AZ 075.0 EL 18.0", "LOCK READY"),
    ]
    private let barPts: [[(CGFloat, CGFloat)]] = [
        [(14,8),(26,8),(32,14),(32,68),(26,74),(14,74),(8,68),(8,14)],
        [(42,24),(54,24),(60,30),(60,74),(54,80),(42,80),(36,74),(36,30)],
        [(70,8),(82,8),(88,14),(88,68),(82,74),(70,74),(64,68),(64,14)],
    ]
    private let tickChars = ["|", "/", "—", "\\"]

    var body: some View {
        ZStack(alignment: .topLeading) {
            VStack(spacing: 3) {
                ForEach(0..<56, id: \.self) { _ in
                    Rectangle().fill(Color.white.opacity(0.035)).frame(height: 1)
                }
            }
            .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 1) {
                ForEach(Array(microLines.enumerated()), id: \.offset) { idx, line in
                    Text(line)
                        .font(.system(size: 6.5, design: .monospaced))
                        .foregroundStyle(Color.white.opacity(0.5))
                        .opacity(microCount > idx ? 1 : 0)
                }
            }
            .padding(.top, 10)
            .opacity(stage == 0 ? 1 : 0)
            .animation(.easeOut(duration: 0.3), value: stage)

            VStack(spacing: 4) {
                Spacer(minLength: 0)

                ZStack {
                    switch stage {
                    case 0:
                        logoStage
                            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
                    case 1:
                        loginStage
                            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(x: 24)), removal: .opacity))
                    case 2:
                        alignStage
                            .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.94)), removal: .opacity))
                    case 3:
                        wordmarkStage
                            .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 1.06)), removal: .opacity))
                    default:
                        retrieveStage
                            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
                    }
                }
                .frame(height: 122)
                .offset(y: -4)
                .animation(.easeInOut(duration: 0.32), value: stage)

                Spacer(minLength: 0)

                HStack {
                    Text(phaseLabel)
                        .font(.system(size: 7.5, design: .monospaced))
                        .foregroundStyle(OrcaPalette.dim)
                        .tracking(1)
                    Spacer()
                    if showSkip {
                        Text("TAP TO SKIP")
                            .font(.system(size: 6, design: .monospaced))
                            .foregroundStyle(OrcaPalette.dim)
                    }
                    Spacer()
                    Text("\(pct)%")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(OrcaPalette.lime)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle().fill(Color.white.opacity(0.12))
                        Rectangle().fill(OrcaPalette.orange)
                            .frame(width: geo.size.width * CGFloat(pct) / 100)
                    }
                }
                .frame(height: 2)
            }
            .padding(.horizontal, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .contentShape(Rectangle())
        .onTapGesture {
            if Date().timeIntervalSince(startDate) > 1.8 {
                withAnimation(.easeOut(duration: 0.3)) { done = true }
            }
        }
        .task { await runSequence() }
    }

    private var phaseLabel: String {
        switch stage {
        case 0: return burstOn ? "INCOMING" : "MONOLITH"
        case 1: return linked ? "HANDSHAKE" : "LOGIN"
        case 2: return "RADAR ALIGNING"
        case 3: return "RADAR ALIGNING"
        default: return "RETRIEVING DATA"
        }
    }

    private func barPart(_ idx: Int) -> some View {
        let w: CGFloat = 58
        let s = w / 96
        let pts = barPts[idx]
        return Path { path in
            path.move(to: CGPoint(x: pts[0].0 * s, y: pts[0].1 * s))
            for pt in pts.dropFirst() {
                path.addLine(to: CGPoint(x: pt.0 * s, y: pt.1 * s))
            }
            path.closeSubpath()
        }
        .fill(OrcaPalette.orange)
        .frame(width: w, height: w * 84 / 96)
        .shadow(color: OrcaPalette.orange.opacity(barsOn > idx ? 0.4 : 0), radius: 5)
        .opacity(barsOn > idx ? 1 : 0)
        .scaleEffect(barsOn > idx ? 1 : 0.7)
    }

    private var logoStage: some View {
        ZStack {
            // pixel drift across the field
            VStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { _ in
                    HStack(spacing: 3) {
                        ForEach(0..<3, id: \.self) { _ in
                            Rectangle().fill(Color.white.opacity(0.7)).frame(width: 2.5, height: 2.5)
                        }
                    }
                }
            }
            .offset(x: driftGo ? 36 : -36, y: driftGo ? 14 : -14)
            .opacity(burstOn ? 0 : 0.9)
            .onAppear {
                withAnimation(.linear(duration: 1.7)) { driftGo = true }
            }

            VStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { _ in
                    HStack(spacing: 2) {
                        ForEach(0..<3, id: \.self) { _ in
                            Rectangle().fill(Color.white.opacity(0.45)).frame(width: 2, height: 2)
                        }
                    }
                }
            }
            .offset(x: driftGo ? -30 : 30, y: driftGo ? -10 : 10)
            .opacity(burstOn ? 0 : 0.55)
            .onAppear {
                withAnimation(.linear(duration: 1.7)) { driftGo = true }
            }

            VStack(spacing: 5) {
                ZStack {
                    barPart(0)
                    barPart(1)
                    barPart(2)
                }
                .opacity(glitching ? 0.3 : 1)
                .offset(x: glitching ? 2 : 0)

                if burstOn {
                    ZStack {
                        bracketMark(color: OrcaPalette.orange).offset(x: -36, y: -32)
                        bracketMark(color: OrcaPalette.orange).scaleEffect(x: -1, y: 1).offset(x: 36, y: -32)
                        bracketMark(color: OrcaPalette.orange).scaleEffect(x: 1, y: -1).offset(x: -36, y: 32)
                        bracketMark(color: OrcaPalette.orange).scaleEffect(x: -1, y: -1).offset(x: 36, y: 32)
                        burstLine(dx: 48, dy: -18)
                        burstLine(dx: 48, dy: 13)
                        burstPixels
                    }
                    .offset(x: 24)
                }

                HStack(spacing: 2) {
                    ForEach(Array("MONOLITH".enumerated()), id: \.offset) { idx, ch in
                        Text(String(ch))
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white)
                            .opacity(lettersOn > idx ? 1 : 0)
                            .blur(radius: lettersOn == idx + 1 ? 1.6 : 0)
                            .offset(y: lettersOn > idx ? 0 : 4)
                    }
                }
                Text(tickOn ? tickChars[tickIdx % tickChars.count] : " ")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.orange)
                    .frame(height: 12)
            }
        }
    }

    private func bracketMark(color: Color = OrcaPalette.lime) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 9))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 9, y: 0))
        }
        .stroke(color, style: StrokeStyle(lineWidth: 1.6))
    }

    private func burstLine(dx: CGFloat, dy: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: dx, y: dy))
        }
        .trim(from: 0, to: burstT)
        .stroke(OrcaPalette.orange, style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
    }

    private var burstPixels: some View {
        ZStack {
            ForEach(Array(pixelVecs.enumerated()), id: \.offset) { idx, v in
                Rectangle()
                    .fill(idx % 2 == 0 ? OrcaPalette.orange : Color.white)
                    .frame(width: 3, height: 3)
                    .offset(x: v.0 * 1.6, y: v.1 * 1.6)
                    .opacity(burstOn ? 0.9 : 0)
            }
        }
    }

    private var pixelVecs: [(CGFloat, CGFloat)] {
        [(24,-14),(34,-6),(28,8),(18,16),(-20,-12),(-28,4)]
    }

    private var loginStage: some View {
        HStack(spacing: 0) {
            // black rail: crosshair + vertical MONOLITH (panel split layout)
            VStack(spacing: 5) {
                Text("+")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.lime)
                Text("MONOLITH")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .tracking(2)
                    .rotationEffect(.degrees(-90))
                    .frame(width: 14, height: 62)
            }
            .frame(width: 26)

            // orange panel
            VStack(alignment: .leading, spacing: 5) {
                loginField("USER", loginUser)
                    .offset(x: fieldsOn > 0 ? 0 : 16)
                    .opacity(fieldsOn > 0 ? 1 : 0)
                loginField("PASSWORD", String(repeating: "•", count: loginDots))
                    .offset(x: fieldsOn > 1 ? 0 : 16)
                    .opacity(fieldsOn > 1 ? 1 : 0)
                loginField("NODE", loginNode)
                    .offset(x: fieldsOn > 2 ? 0 : 16)
                    .opacity(fieldsOn > 2 ? 1 : 0)
                Text("LOGIN")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundStyle(linked ? .black : .white)
                    .tracking(3)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .background(linked ? OrcaPalette.lime : Color.black)
                    .opacity(fieldsOn > 2 ? 1 : 0)
                Text(linked ? "LINK ESTABLISHED" : "ESTABLISHING LINK…")
                    .font(.system(size: 7, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.black.opacity(0.75))
            }
            .padding(8)
            .frame(width: 134, alignment: .leading)
            .background(OrcaPalette.orange)
            .overlay(alignment: .topLeading) {
                // bang card overlapping panel corner
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.black)
                        .frame(width: 22, height: 22)
                    Text("!")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundStyle(.white)
                }
                .offset(x: -8, y: -8)
                .scaleEffect(bangOn ? 1 : 0.3)
                .opacity(bangOn ? 1 : 0)
            }
        }
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    private func loginField(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.system(size: 6.5, weight: .bold, design: .monospaced))
                .foregroundStyle(.white)
                .padding(.horizontal, 4)
                .padding(.vertical, 1)
                .background(Color.black)
            Text(value.isEmpty ? " " : value)
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.black.opacity(0.9))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 5)
                .padding(.vertical, 3)
                .background(Color.black.opacity(0.18))
        }
    }

    private var alignStage: some View {
        VStack(spacing: 5) {
            HStack {
                Text("DEEP-SPACE RADAR")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(.black)
                    .tracking(1)
                Spacer()
                Text(locked ? "LOCKED" : (alignStep > 0 ? "ALGN 0\(alignStep)" : "INIT"))
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.lime)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                    .opacity(locked || alignStep > 0 ? 1 : 0.55)
            }

            HStack(spacing: 8) {
                ZStack {
                    Circle().fill(Color(red: 0.04, green: 0.06, blue: 0.03)).frame(width: 58, height: 58)
                    RadarSweep(size: 52)
                    if alignStep >= 3 {
                        Circle().fill(OrcaPalette.lime).frame(width: 5, height: 5)
                            .offset(x: 13, y: -9)
                    }
                    if alignStep >= 6 {
                        Circle().fill(OrcaPalette.orange).frame(width: 5, height: 5)
                            .offset(x: -11, y: 11)
                    }
                    if locked {
                        bracketMark().offset(x: -31, y: -31)
                        bracketMark().scaleEffect(x: -1, y: 1).offset(x: 31, y: -31)
                        bracketMark().scaleEffect(x: 1, y: -1).offset(x: -31, y: 31)
                        bracketMark().scaleEffect(x: -1, y: -1).offset(x: 31, y: 31)
                    }
                }
                .frame(width: 62, height: 62)
                .scaleEffect(stampOn ? 1 : 0.92)
                .opacity(locked ? (stampOn ? 1 : 0.4) : 1)

                VStack(alignment: .leading, spacing: 4) {
                    Text(locked ? "AZ 075.0 EL 18.0 · LOCK" : (alignStep > 0 ? alignSteps[alignStep - 1].1 : "AZ 000.0 EL 00.0"))
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.black)
                    if alignStep > 0, alignSteps.indices.contains(alignStep - 1) {
                        Text("> \(alignSteps[alignStep - 1].2) // OK")
                            .font(.system(size: 8, design: .monospaced))
                            .foregroundStyle(Color.black.opacity(0.8))
                    }
                    HStack(spacing: 2) {
                        ForEach(0..<8, id: \.self) { i in
                            Rectangle()
                                .fill(i < alignStep ? Color.black : Color.black.opacity(0.22))
                                .frame(width: 10, height: 4)
                        }
                    }
                }
            }

            HStack(spacing: 5) {
                Text(locked ? "SIGNAL RECEIVED // ASSET LOCATED" : (alignStep > 0 ? alignSteps[alignStep - 1].0 : "INITIALISING SIGNAL…"))
                    .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.lime)
                    .lineLimit(1)
                Spacer()
                Circle()
                    .fill(locked ? OrcaPalette.lime : Color.black.opacity(0.3))
                    .frame(width: 6, height: 6)
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(Color.black)
            .clipShape(RoundedRectangle(cornerRadius: 3))
        }
        .padding(8)
        .frame(width: 166)
        .background(OrcaPalette.lime)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .brightness(alignFlash ? 0.18 : 0)
    }

    private var wordmarkStage: some View {
        HStack(spacing: 2) {
            ForEach(Array("MONOLITH".enumerated()), id: \.offset) { idx, ch in
                Text(String(ch))
                    .font(.system(size: 21, weight: .black, design: .monospaced))
                    .foregroundStyle(.white)
                    .opacity(wordLetters > idx + 1 ? 1 : (wordLetters == idx + 1 ? 0.35 : 0))
                    .blur(radius: wordLetters == idx + 1 ? 2.2 : 0)
                    .offset(y: wordLetters > idx ? 0 : 4)
            }
        }
        .tracking(wordLetters >= 8 ? 5 : 1)
        .animation(.easeOut(duration: 0.4), value: wordLetters)
        .scaleEffect(wordShrink ? 0.82 : 1)
        .opacity(wordShrink ? 0.55 : 1)
    }

    private var retrieveStage: some View {
        ZStack {
            Text("MONOLITH")
                .font(.system(size: 27, weight: .black, design: .monospaced))
                .foregroundStyle(Color.white.opacity(ghostUp ? 0.10 : 0))
                .offset(y: ghostUp ? -4 : 14)
                .onAppear {
                    withAnimation(.easeOut(duration: 0.9)) { ghostUp = true }
                }
            VStack(spacing: 7) {
                Text(pct >= 100 ? "TELEMETRY RECEIVED" : "RETRIEVING TELEMETRY DATA")
                    .font(.system(size: 8.5, design: .monospaced))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .tracking(1.5)
                HStack(spacing: 1.5) {
                    ForEach(0..<24, id: \.self) { i in
                        Rectangle()
                            .fill(Double(i) < Double(pct) / 100.0 * 24.0 ? OrcaPalette.lime : Color.white.opacity(0.14))
                            .frame(width: 4.5, height: 6)
                            .scaleEffect(Double(i) < Double(pct) / 100.0 * 24.0 ? 1 : 0.7)
                    }
                }
            }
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

        // microtext stagger interleaved with bars build (panel-style)
        for i in 1...4 {
            if !alive() { return }
            microCount = i
            if i == 2 {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.62)) { barsOn = 1 }
                sfx.tick()
            }
            if i == 3 {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.62)) { barsOn = 2 }
                sfx.tick()
            }
            if i == 4 {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.62)) { barsOn = 3 }
                sfx.tick()
            }
            pct = i * 3
            await nap(150)
        }
        // MONOLITH letters resolve under the mark
        for i in 1...8 {
            if !alive() { return }
            lettersOn = i
            if i == 1 || i == 4 || i == 8 { sfx.tick() }
            await nap(85)
        }
        tickOn = true
        pct = 16
        showSkip = true
        // tick spinner | / — \
        for _ in 0..<6 {
            if !alive() { return }
            tickIdx += 1
            await nap(160)
        }
        pct = 18

        // glitch flicker
        if !alive() { return }
        sfx.glitch()
        for _ in 0..<3 {
            glitching.toggle()
            await nap(70)
        }
        glitching = false
        await nap(250)

        // tick sequence + riser
        if !alive() { return }
        sfx.tick()
        pct = 20
        await nap(220)
        sfx.enter()
        await nap(300)

        // burst: dashed trail draws out + pixel squares pop
        if !alive() { return }
        withAnimation(.easeOut(duration: 0.5)) {
            burstOn = true
            burstT = 1
        }
        sfx.tick()
        pct = 24
        await nap(600)

        // bang slam + login panel slides in (split black/orange)
        if !alive() { return }
        withAnimation(.easeInOut(duration: 0.3)) { stage = 1 }
        pct = 32
        await nap(220)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { bangOn = true }
        sfx.impact()
        await nap(420)
        pct = 42
        await nap(200)
        for f in 1...3 {
            if !alive() { return }
            withAnimation(.easeOut(duration: 0.25)) { fieldsOn = f }
            await nap(150)
        }

        // typing: USER / PASSWORD / NODE
        for ch in "ADMIN_01480" {
            if !alive() { return }
            loginUser.append(ch)
            await nap(42)
        }
        pct = 50
        sfx.tick()
        await nap(200)
        for d in 1...8 {
            if !alive() { return }
            loginDots = d
            await nap(55)
        }
        pct = 56
        for ch in "TERMINAL_06" {
            if !alive() { return }
            loginNode.append(ch)
            await nap(42)
        }
        pct = 62
        await nap(250)
        linked = true
        sfx.enter()
        pct = 68
        await nap(600)

        // radar alignment: lime card flashes in, steps tick, then lock + stamp
        if !alive() { return }
        withAnimation(.easeInOut(duration: 0.25)) { stage = 2 }
        pct = 74
        alignFlash = true
        withAnimation(.easeOut(duration: 0.6)) { alignFlash = false }
        sfx.tick()
        await nap(350)
        for i in 1...8 {
            if !alive() { return }
            alignStep = i
            sfx.tick()
            pct = 74 + i * 2
            await nap(280)
        }
        locked = true
        withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { stampOn = true }
        sfx.lock()
        pct = 92
        await nap(650)

        // MONOLITH wordmark dot-resolve, then shrink
        if !alive() { return }
        withAnimation(.easeInOut(duration: 0.25)) { stage = 3 }
        for i in 1...8 {
            if !alive() { return }
            withAnimation(.easeOut(duration: 0.15)) { wordLetters = i }
            if i == 1 || i == 4 || i == 8 { sfx.tick() }
            await nap(100)
        }
        pct = 96
        await nap(400)
        withAnimation(.easeInOut(duration: 0.45)) { wordShrink = true }
        sfx.enter()
        await nap(450)

        // retrieving segments -> 100
        if !alive() { return }
        withAnimation(.easeInOut(duration: 0.25)) { stage = 4 }
        pct = 94
        var p = 0
        while p < 100 {
            if !alive() { return }
            p = min(100, p + 4)
            pct = 94 + (p * 6 / 100)
            if p % 25 < 4 { sfx.tick() }
            await nap(58)
        }
        pct = 100
        await nap(380)
        if !alive() { return }
        sfx.lock()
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

func relTimeText(_ ts: Double?) -> String {
    guard let ts else { return "—" }
    let s = max(0, Int(Date().timeIntervalSince1970 - ts / 1000))
    if s < 60 { return "\(s)s" }
    let m = s / 60
    if m < 60 { return "\(m)m" }
    let h = m / 60
    if h < 48 { return "\(h)h" }
    return "\(h / 24)d"
}

func isWorkingState(_ state: String?) -> Bool {
    guard let s = state?.lowercased() else { return false }
    return s.contains("work") || s.contains("run") || s.contains("active") || s.contains("busy")
}

func stateColorFor(_ state: String?) -> Color {
    guard let s = state?.lowercased(), !s.isEmpty else { return OrcaPalette.dim }
    if isWorkingState(s) { return OrcaPalette.lime }
    if s.contains("error") || s.contains("fail") || s.contains("dead") { return OrcaPalette.red }
    if s.contains("wait") || s.contains("paus") || s.contains("queue") || s.contains("idle") { return OrcaPalette.orange }
    if s.contains("done") { return Color.white.opacity(0.55) }
    return OrcaPalette.dim
}

struct AgentRowView: View {
    let agent: Agent
    @State private var pulse = false

    private var working: Bool { isWorkingState(agent.state) }

    var body: some View {
        HStack(alignment: .top, spacing: 7) {
            Circle()
                .fill(stateColorFor(agent.state))
                .frame(width: 6, height: 6)
                .padding(.top, 4)
                .scaleEffect(working && pulse ? 1.4 : 1)
                .opacity(working && pulse ? 0.6 : 1)
                .onAppear {
                    if working {
                        withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) { pulse = true }
                    }
                }

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 5) {
                    Text(agent.agent ?? "agent")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                    if let kind = agent.kind, !kind.isEmpty {
                        Text(kind.uppercased())
                            .font(.system(size: 7, weight: .bold, design: .monospaced))
                            .foregroundStyle(OrcaPalette.dim)
                    }
                }
                Text((agent.state ?? "").uppercased())
                    .font(.system(size: 8.5, design: .monospaced))
                    .foregroundStyle(stateColorFor(agent.state))
                if let msg = agent.lastAssistantMessage, !msg.isEmpty {
                    Text(msg)
                        .font(.system(size: 9))
                        .foregroundStyle(Color.white.opacity(0.55))
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 4)

            Text(relTimeText(agent.updatedAt))
                .font(.system(size: 8.5, design: .monospaced))
                .foregroundStyle(OrcaPalette.dim)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct AgentDetailView: View {
    let agent: Agent
    var onRefresh: () -> Void = {}

    private var updatedText: String {
        guard let ts = agent.updatedAt else { return "—" }
        let d = Date(timeIntervalSince1970: ts / 1000)
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return "\(relTimeText(ts)) · \(f.string(from: d))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text((agent.workspace ?? "AGENTS").uppercased())
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.orange)
                    .tracking(1)

                Text(agent.agent ?? "agent")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)

                Text((agent.state ?? "UNKNOWN").uppercased())
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(stateColorFor(agent.state))
                    .clipShape(RoundedRectangle(cornerRadius: 4))

                Rectangle()
                    .fill(OrcaPalette.orange.opacity(0.65))
                    .frame(height: 1)

                detailRow("KIND", agent.kind ?? "—")
                detailRow("SESSION", String(agent.orcaSessionId.prefix(8)) + "…")
                detailRow("UPDATED", updatedText)

                Text("LAST MESSAGE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.orange)
                    .tracking(1)
                    .padding(.top, 2)
                if let msg = agent.lastAssistantMessage, !msg.isEmpty {
                    Text(msg)
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                } else {
                    Text("—")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(OrcaPalette.dim)
                }

                Button {
                    WKInterfaceDevice.current().play(.click)
                    onRefresh()
                } label: {
                    Text("REFRESH DATA")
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
                .padding(.top, 4)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
        }
        .background(Color.black)
        .scrollIndicators(.hidden)
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(OrcaPalette.dim)
                .tracking(1)
            Spacer()
            Text(value)
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(.white)
        }
    }
}

struct WatchStatusView: View {
    var onReplay: () -> Void = {}
    @State private var agents: [Agent] = []
    @State private var online = false
    @State private var errorText: String = ""
    @State private var refreshing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 7) {
                    header
                    Rectangle()
                        .fill(OrcaPalette.orange.opacity(0.65))
                        .frame(height: 1)

                    HStack(spacing: 6) {
                        statBlock("\(agents.count)", "AGENTS", .white)
                        statBlock("\(workingCount)", "WORKING", OrcaPalette.lime)
                        statBlock("\(groupedWorkspaces.count)", "BOTS", OrcaPalette.orange)
                    }

                    if !errorText.isEmpty {
                        Text(errorText)
                            .font(.system(size: 9, design: .monospaced))
                            .foregroundStyle(OrcaPalette.red)
                    }

                    if online && agents.isEmpty {
                        VStack(spacing: 5) {
                            Text("NO TARGET AGENTS")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(OrcaPalette.dim)
                                .tracking(2)
                            Text("CHECK BRIDGE TARGET_BOTS")
                                .font(.system(size: 8, design: .monospaced))
                                .foregroundStyle(OrcaPalette.dim)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                    }

                    ForEach(groupedWorkspaces, id: \.self) { ws in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(ws.uppercased())
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundStyle(OrcaPalette.orange)
                                    .tracking(1)
                                Spacer()
                                if agentsIn(ws).contains(where: { isWorkingState($0.state) }) {
                                    Circle()
                                        .fill(OrcaPalette.lime)
                                        .frame(width: 6, height: 6)
                                }
                                Text("\(agentsIn(ws).count)")
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundStyle(OrcaPalette.dim)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                            }
                            ForEach(agentsIn(ws)) { a in
                                NavigationLink {
                                    AgentDetailView(agent: a, onRefresh: { Task { await fetchStatus() } })
                                } label: {
                                    AgentRowView(agent: a)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, 3)
                    }

                    Button {
                        WKInterfaceDevice.current().play(.click)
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
                        WKInterfaceDevice.current().play(.directionUp)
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
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .background(Color.black)
            .scrollIndicators(.hidden)
        }
        .background(Color.black)
        .task { await fetchStatus() }
    }

    private func statBlock(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 1) {
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 7, design: .monospaced))
                .foregroundStyle(OrcaPalette.dim)
                .tracking(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private var header: some View {
        HStack(spacing: 7) {
            LogoMark(width: 24)
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 3) {
                    Text("ORCA")
                        .foregroundStyle(OrcaPalette.orange)
                    Text("NODE")
                        .foregroundStyle(.white)
                }
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .tracking(1)
                .lineLimit(1)
                Text("TERMINAL_06")
                    .font(.system(size: 7, design: .monospaced))
                    .foregroundStyle(OrcaPalette.dim)
                    .tracking(1)
                    .lineLimit(1)
            }
            Spacer()
            Circle()
                .fill(online ? OrcaPalette.lime : OrcaPalette.red)
                .frame(width: 7, height: 7)
            Text(online ? "ONLINE" : "OFFLINE")
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundStyle(online ? OrcaPalette.lime : OrcaPalette.red)
        }
    }

    private var workingCount: Int {
        agents.filter { isWorkingState($0.state) }.count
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
