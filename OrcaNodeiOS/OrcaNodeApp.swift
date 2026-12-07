import SwiftUI
import WebKit

enum OrcaPalette {
    static let orange = Color(red: 1.0, green: 0.42, blue: 0.0)      // #FF6A00
    static let lime = Color(red: 0.72, green: 1.0, blue: 0.0)        // #B8FF00
    static let red = Color(red: 1.0, green: 0.18, blue: 0.18)        // #FF2F2F
    static let ink = Color(red: 0.05, green: 0.05, blue: 0.06)
    static let dim = Color(red: 0.45, green: 0.45, blue: 0.48)
}

@main
struct OrcaNodeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

enum LoadPhase: Equatable {
    case loading
    case ready
    case failed(String)
}

final class LoadTracker: NSObject, ObservableObject, WKNavigationDelegate {
    @Published var phase: LoadPhase = .loading

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        phase = .loading
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        phase = .ready
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        phase = .failed(error.localizedDescription)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        phase = .failed(error.localizedDescription)
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    @ObservedObject var tracker: LoadTracker

    func makeCoordinator() -> LoadTracker { tracker }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let wv = WKWebView(frame: .zero, configuration: config)
        wv.navigationDelegate = tracker
        wv.backgroundColor = .black
        wv.scrollView.backgroundColor = .black
        wv.load(URLRequest(url: url))
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct LogoMark: View {
    var width: CGFloat = 104

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: width * 0.10)
                .fill(Color(red: 0.02, green: 0.02, blue: 0.02))
            RoundedRectangle(cornerRadius: width * 0.10)
                .strokeBorder(OrcaPalette.orange, lineWidth: width * 0.035)
            VStack(spacing: width * 0.045) {
                Text("ORCA")
                    .font(.system(size: width * 0.30, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.orange)
                Text("NODE")
                    .font(.system(size: width * 0.20, weight: .semibold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.lime)
                    .tracking(width * 0.09)
            }
        }
        .frame(width: width, height: width * 1.18)
    }
}

struct BootSplash: View {
    @State private var lit = 0
    private let timer = Timer.publish(every: 0.09, on: .main, in: .common).autoconnect()
    private let segments = 16

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                LogoMark(width: 104)
                HStack(spacing: 2) {
                    Text("ORCA").foregroundStyle(OrcaPalette.orange)
                    Text("NODE").foregroundStyle(.white)
                }
                .font(.system(size: 26, weight: .bold, design: .monospaced))
                .tracking(6)

                HStack(spacing: 3) {
                    ForEach(0..<segments, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(i <= lit ? OrcaPalette.lime : Color.white.opacity(0.14))
                            .frame(width: 13, height: 5)
                    }
                }
                .onReceive(timer) { _ in
                    lit = (lit + 1) % (segments + 5)
                }

                Text(statusText)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(OrcaPalette.dim)
                    .tracking(2)
                Spacer()
                Text("MONOLITH SYSTEMS // TERMINAL_06")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(Color.white.opacity(0.35))
                    .tracking(2)
                    .padding(.bottom, 18)
            }
        }
    }

    private var statusText: String {
        if lit < 5 { return "ESTABLISHING SECURE LINK…" }
        if lit < 10 { return "RETRIEVING AGENT BUS…" }
        return "UPLINK ORCA NODE … OK"
    }
}

struct LinkFailedView: View {
    let message: String
    var onRetry: () -> Void

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 16) {
                LogoMark(width: 76)
                    .opacity(0.75)
                Text("LINK FAILED")
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.red)
                    .tracking(4)
                Text(message)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(OrcaPalette.dim)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Text("Check the bridge is running, Tailscale is on, and this device trusts the bridge CA profile.")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(OrcaPalette.dim)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Button("RETRY") { onRetry() }
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundStyle(OrcaPalette.orange)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 10)
                    .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(OrcaPalette.orange, lineWidth: 1.5))
            }
        }
    }
}

struct ContentView: View {
    @AppStorage("bridgeURL") private var bridgeURL: String = BridgeConfig.defaultBaseURL
    @AppStorage("bridgeToken") private var bridgeToken: String = ""
    @StateObject private var tracker = LoadTracker()
    @State private var reloadID = UUID()
    @State private var showSettings = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let url = targetURL() {
                WebView(url: url, tracker: tracker)
                    .id(reloadID)
                    .ignoresSafeArea()
            }

            switch tracker.phase {
            case .loading:
                BootSplash()
                    .transition(.opacity)
            case .ready:
                EmptyView()
            case .failed(let message):
                LinkFailedView(message: message) {
                    tracker.phase = .loading
                    reloadID = UUID()
                }
                .transition(.opacity)
            }

            VStack {
                HStack {
                    Spacer()
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.75))
                            .padding(10)
                            .background(Color.black.opacity(0.35))
                            .clipShape(Circle())
                    }
                    .padding(.top, 10)
                    .padding(.trailing, 12)
                    .opacity(tracker.phase == .ready ? 0.55 : 0)
                    .disabled(tracker.phase != .ready)
                }
                Spacer()
            }
        }
        .animation(.easeOut(duration: 0.45), value: tracker.phase)
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                Form {
                    Section("BRIDGE") {
                        TextField("https://…:8443", text: $bridgeURL)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        SecureField("token (optional)", text: $bridgeToken)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    Section {
                        Button("APPLY + RELOAD") {
                            tracker.phase = .loading
                            reloadID = UUID()
                            showSettings = false
                        }
                        .foregroundStyle(OrcaPalette.orange)
                    }
                }
                .navigationTitle("ORCA NODE")
                .tint(OrcaPalette.orange)
            }
            .presentationDetents([.medium])
        }
    }

    func targetURL() -> URL? {
        var s = bridgeURL.trimmingCharacters(in: .whitespacesAndNewlines)
        while s.hasSuffix("/") { s.removeLast() }
        if s.isEmpty { return nil }
        if !bridgeToken.isEmpty {
            s += "?token=" + bridgeToken
        }
        return URL(string: s)
    }
}
