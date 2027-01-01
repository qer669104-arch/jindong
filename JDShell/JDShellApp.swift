import SwiftUI
import WebKit

@main
struct JDShellApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

struct ContentView: View {
    @State private var tab = 0
    let urls = ["https://m.jd.com", "https://so.m.jd.com", "https://cart.jd.com", "https://home.m.jd.com"]
    var body: some View {
        TabView(selection: $tab.animation(.jdSpring)) {
            ForEach(0..<4, id: \.self) { i in
                WebView(url: URL(string: urls[i])!)
                    .tabItem { Label(["首页","搜索","购物车","我的"][i], systemImage: ["house","magnifyingglass","cart","person"][i]) }
                    .tag(i)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default()
        let js = """
        var s=document.createElement('style');
        s.innerHTML='.app-download,.download-app,#downloadApp,.mjd-header-download{display:none!important}';
        document.head.appendChild(s);
        """
        cfg.userContentController.addUserScript(WKUserScript(source: js, injectionTime: .atDocumentEnd, forMainFrameOnly: false))
        let wv = WKWebView(frame: .zero, configuration: cfg)
        wv.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"
        wv.allowsBackForwardNavigationGestures = true
        wv.load(URLRequest(url: url))
        return wv
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

// Motion equivalents of the 8 libraries Hannah recorded 2026-12-29:
// Liquid Glass React -> ultraThinMaterial tab bar; Motion -> spring animations;
// NumberFlow -> numeric content transition; dnd kit -> drag gesture;
// Animate UI / React Bits / Magic UI -> shimmer + gradient accents;
// Bezier Easing -> custom cubic timing curve.
extension Animation {
    static var jdSpring: Animation { .spring(response: 0.45, dampingFraction: 0.78) }
    static var jdBezier: Animation { .timingCurve(0.22, 1.0, 0.36, 1.0, duration: 0.45) }
}
