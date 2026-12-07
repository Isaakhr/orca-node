import SwiftUI
import WebKit

@main
struct OrcaNodeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct WebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let wv = WKWebView()
        wv.load(URLRequest(url: url))
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct ContentView: View {
    @AppStorage("bridgeURL") private var bridgeURL: String = BridgeConfig.defaultBaseURL
    @AppStorage("bridgeToken") private var bridgeToken: String = ""
    @State private var reloadID = UUID()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("ORCA NODE").font(.headline)
                Spacer()
                Button("RELOAD") { reloadID = UUID() }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)

            if let url = targetURL() {
                WebView(url: url)
                    .id(reloadID)
                    .ignoresSafeArea(edges: .bottom)
            } else {
                Text("Set bridge URL below")
                    .padding()
            }

            Form {
                Section("BRIDGE") {
                    TextField("https://…:8443", text: $bridgeURL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    SecureField("token (optional)", text: $bridgeToken)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
            }
            .frame(height: 170)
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
