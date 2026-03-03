import SwiftUI
import WebKit

// MARK: - Root View with Splash Screen

struct ContentView: View {
    @State private var showSplash = true
    @State private var showPaywall = false

    var body: some View {
        ZStack {
            WebAppView(showPaywall: $showPaywall)
            if showSplash {
                SplashView(onDismiss: {
                    withAnimation(.easeOut(duration: 0.4)) {
                        showSplash = false
                    }
                })
                .transition(.opacity)
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - Splash Screen

struct SplashView: View {
    var onDismiss: () -> Void

    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    @State private var buttonsVisible: Bool = false

    private let amber = Color(red: 0.98, green: 0.75, blue: 0.14)
    private let navy  = Color(red: 0.04, green: 0.09, blue: 0.16)

    var body: some View {
        ZStack {
            // Background
            navy.ignoresSafeArea()

            // Amber glow
            RadialGradient(
                colors: [amber.opacity(0.14), Color.clear],
                center: .center,
                startRadius: 0,
                endRadius: 320
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Logo + wordmark
                VStack(spacing: 20) {
                    Image("AppIcon-Splash")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: amber.opacity(0.45), radius: 24, x: 0, y: 8)

                    VStack(spacing: 6) {
                        Text("bizkid.ai")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("The AI Co-Pilot for First-Time Founders")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(amber)
                            .multilineTextAlignment(.center)
                    }
                }
                .scaleEffect(scale)
                .opacity(opacity)
                .onAppear {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        scale = 1.0
                        opacity = 1.0
                    }
                    // Show buttons after logo animates in
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        withAnimation(.easeOut(duration: 0.35)) {
                            buttonsVisible = true
                        }
                    }
                }

                Spacer()

                // Action buttons
                if buttonsVisible {
                    VStack(spacing: 14) {
                        // Primary: Get Started (goes to sign-up)
                        Button(action: onDismiss) {
                            HStack {
                                Text("Get Started")
                                    .font(.system(size: 17, weight: .semibold))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .foregroundColor(navy)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(amber)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        // Secondary: Continue as Guest
                        Button(action: onDismiss) {
                            Text("Continue as Guest")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.75))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                                )
                        }

                        Text("No account required to browse")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.35))
                            .padding(.top, 2)
                    }
                    .padding(.horizontal, 28)
                    .padding(.bottom, 52)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }
}

// MARK: - WebApp View (WKWebView wrapper)

struct WebAppView: UIViewRepresentable {
    let url = URL(string: "https://bizkid.ai")!
    @Binding var showPaywall: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        // Enable JavaScript and local storage
        let prefs = WKWebpagePreferences()
        prefs.allowsContentJavaScript = true
        config.defaultWebpagePreferences = prefs

        // Allow cookies and session persistence
        config.websiteDataStore = WKWebsiteDataStore.default()

        // Add JavaScript message handler so the web app can trigger the native paywall
        // Usage from web app JS: window.webkit.messageHandlers.bizkidNative.postMessage({ action: 'showPaywall' })
        config.userContentController.add(context.coordinator, name: "bizkidNative")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.04, green: 0.09, blue: 0.16, alpha: 1.0)
        webView.scrollView.backgroundColor = UIColor(red: 0.04, green: 0.09, blue: 0.16, alpha: 1.0)

        let request = URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 30)
        webView.load(request)

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    // MARK: - Coordinator (Navigation & UI Delegate)

    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
        var parent: WebAppView
        var webView: WKWebView?

        init(_ parent: WebAppView) {
            self.parent = parent
        }

        // Handle messages from the web app JavaScript
        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard message.name == "bizkidNative",
                  let body = message.body as? [String: Any],
                  let action = body["action"] as? String else { return }

            DispatchQueue.main.async {
                switch action {
                case "showPaywall":
                    self.parent.showPaywall = true
                default:
                    break
                }
            }
        }

        // Handle deep links — open bizkid.ai URLs in-app, external URLs in Safari
        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            let host = url.host ?? ""

            // Allow all bizkid.ai navigation in-app
            if host.contains("bizkid.ai") || host.contains("manus.space") || host == "localhost" {
                decisionHandler(.allow)
                return
            }

            // Open external links in Safari
            if navigationAction.navigationType == .linkActivated {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }

            decisionHandler(.allow)
        }

        // Handle window.open() calls — open in the same webview
        func webView(_ webView: WKWebView,
                     createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction,
                     windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }

        // Show native alerts for JavaScript alert() calls
        func webView(_ webView: WKWebView,
                     runJavaScriptAlertPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo,
                     completionHandler: @escaping () -> Void) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let vc = scene.windows.first?.rootViewController {
                vc.present(alert, animated: true)
            } else {
                completionHandler()
            }
        }

        // Handle navigation errors with a retry page
        func webView(_ webView: WKWebView,
                     didFailProvisionalNavigation navigation: WKNavigation!,
                     withError error: Error) {
            let html = """
            <html>
            <head>
            <meta name='viewport' content='width=device-width, initial-scale=1'>
            <style>
              body { background: #0a1628; color: #94a3b8; font-family: -apple-system;
                     display: flex; align-items: center; justify-content: center;
                     min-height: 100vh; margin: 0; text-align: center; padding: 2rem; }
              h2 { color: #f59e0b; margin-bottom: 0.5rem; }
              button { background: #f59e0b; color: #0a1628; border: none;
                       padding: 12px 28px; border-radius: 12px; font-size: 16px;
                       font-weight: 600; margin-top: 1.5rem; cursor: pointer; }
            </style>
            </head>
            <body>
              <div>
                <h2>No Connection</h2>
                <p>Please check your internet connection and try again.</p>
                <button onclick='window.location.reload()'>Retry</button>
              </div>
            </body>
            </html>
            """
            webView.loadHTMLString(html, baseURL: nil)
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
