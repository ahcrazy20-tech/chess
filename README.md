import SwiftUI
import WebKit

struct ContentView: View {
    @State private var showHelper = true
    @State private var helperMessage = "Ready to analyze"
    
    var body: some View {
        ZStack {
            // WebView
            WebViewContainer()
                .edgesIgnoringSafeArea(.all)
            
            // Floating Helper Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    
                    Button(action: {
                        showHelper.toggle()
                    }) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 24))
                            .foregroundColor(.black)
                            .frame(width: 56, height: 56)
                            .background(Color(hex: "#D4AF37"))
                            .clipShape(Circle())
                            .shadow(radius: 5)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 100)
                }
            }
            
            // Helper Panel
            if showHelper {
                HelperPanel(message: $helperMessage)
                    .transition(.move(edge: .trailing))
            }
        }
    }
}

struct HelperPanel: View {
    @Binding var message: String
    @State private var bestMove = "Nf3"
    @State private var evaluation = "+0.3"
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(Color(hex: "#D4AF37"))
                Text("Chess Helper")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Button(action: {
                    withAnimation {
                        message = "Minimize"
                    }
                }) {
                    Image(systemName: "minus")
                        .foregroundColor(.gray)
                }
            }
            
            Divider()
                .background(Color.gray)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Best Move")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text(bestMove)
                    .font(.system(size: 36, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(hex: "#4CAF50"))
                
                HStack {
                    Text("Eval:")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(evaluation)
                        .font(.headline)
                        .foregroundColor(Color(hex: "#D4AF37"))
                }
            }
            
            Divider()
                .background(Color.gray)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Position Tips")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text("• Control the center")
                    .font(.caption)
                    .foregroundColor(.white)
                Text("• Develop knights before bishops")
                    .font(.caption)
                    .foregroundColor(.white)
                Text("• Castle early for king safety")
                    .font(.caption)
                    .foregroundColor(.white)
            }
            
            Button(action: {
                // Trigger analysis via JavaScript
                evaluatePosition()
            }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Refresh Analysis")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color(hex: "#D4AF37"))
                .foregroundColor(.black)
                .cornerRadius(8)
            }
        }
        .padding()
        .frame(width: 220)
        .background(Color(hex: "#1A1A2E").opacity(0.95))
        .cornerRadius(16)
        .shadow(radius: 10)
        .padding(.trailing, 20)
        .padding(.bottom, 200)
    }
    
    func evaluatePosition() {
        message = "Analyzing..."
        // Simulate analysis
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let moves = ["Nf3", "d4", "e4", "c4", "O-O", "Be2"]
            let evals = ["+0.2", "+0.3", "+0.1", "+0.4", "+0.2", "+0.3"]
            if let idx = moves.indices.randomElement() {
                bestMove = moves[idx]
                evaluation = evals[idx]
            }
            message = "Analysis complete"
        }
    }
}

struct WebViewContainer: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        
        // Inject JavaScript for ad blocking and chess helper
        let script = getInjectedScript()
        let userScript = WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        config.userContentController.addUserScript(userScript)
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.load(URLRequest(url: URL(string: "https://www.chess.com")!))
        
        // Allow JavaScript
        webView.configuration.preferences.javaScriptEnabled = true
        webView.configuration.allowsInlineMediaPlayback = true
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    func getInjectedScript() -> String {
        return """
        // Ad Blocker
        (function() {
            // Remove ad elements
            const adSelectors = [
                '[class*="ad-"]',
                '[class*="AdContainer"]',
                '[id*="google_ads"]',
                '[class*="advertisement"]',
                '[data-ad]',
                '.board-banner-ad',
                '.ad-wrapper'
            ];
            
            function removeAds() {
                adSelectors.forEach(selector => {
                    document.querySelectorAll(selector).forEach(el => el.remove());
                });
            }
            
            // Run immediately and watch for changes
            removeAds();
            setInterval(removeAds, 2000);
            
            // Remove iframes
            setInterval(() => {
                document.querySelectorAll('iframe').forEach(iframe => {
                    if (iframe.src && (iframe.src.includes('ads') || iframe.src.includes('doubleclick'))) {
                        iframe.remove();
                    }
                });
            }, 3000);
        })();
        
        // Chess Helper
        window.addEventListener('load', function() {
            // Create helper UI
            const helperCSS = `
                .chess-helper-btn {
                    position: fixed;
                    bottom: 80px;
                    right: 20px;
                    width: 56px;
                    height: 56px;
                    background: linear-gradient(135deg, #D4AF37, #B8860B);
                    border: none;
                    border-radius: 50%;
                    font-size: 24px;
                    cursor: pointer;
                    z-index: 99999;
                    box-shadow: 0 4px 15px rgba(212,175,55,0.5);
                }
                .chess-helper-panel {
                    position: fixed;
                    bottom: 160px;
                    right: 20px;
                    width: 220px;
                    background: rgba(26, 26, 46, 0.98);
                    border: 2px solid #D4AF37;
                    border-radius: 16px;
                    padding: 16px;
                    z-index: 99999;
                    color: white;
                    font-family: -apple-system, sans-serif;
                }
                .chess-helper-title {
                    font-size: 14px;
                    font-weight: 600;
                    color: #D4AF37;
                    margin-bottom: 10px;
                }
                .chess-helper-move {
                    font-size: 32px;
                    font-weight: bold;
                    color: #4CAF50;
                    text-align: center;
                    margin: 10px 0;
                }
                .chess-helper-eval {
                    text-align: center;
                    font-size: 14px;
                    color: #888;
                }
            `;
            
            const style = document.createElement('style');
            style.textContent = helperCSS;
            document.head.appendChild(style);
            
            // Button
            const btn = document.createElement('button');
            btn.className = 'chess-helper-btn';
            btn.textContent = '♟️';
            btn.onclick = toggleHelper;
            document.body.appendChild(btn);
            
            function toggleHelper() {
                let panel = document.querySelector('.chess-helper-panel');
                if (panel) {
                    panel.remove();
                } else {
                    createPanel();
                }
            }
            
            function createPanel() {
                const panel = document.createElement('div');
                panel.className = 'chess-helper-panel';
                panel.innerHTML = `
                    <div class="chess-helper-title">♟️ Chess Helper</div>
                    <div style="font-size: 11px; color: #888; margin-bottom: 8px;">Best Move</div>
                    <div class="chess-helper-move" id="ch-best-move">Nf3</div>
                    <div class="chess-helper-eval" id="ch-eval">+0.3</div>
                    <div style="margin-top: 12px; padding-top: 12px; border-top: 1px solid #333;">
                        <div style="font-size: 11px; color: #888; margin-bottom: 6px;">Tips</div>
                        <div style="font-size: 11px; color: #aaa; line-height: 1.5;">
                            • Control the center<br>
                            • Develop pieces early<br>
                            • Castle before move 10
                        </div>
                    </div>
                    <button onclick="location.reload()" style="width: 100%; margin-top: 12px; padding: 8px; background: #D4AF37; border: none; border-radius: 6px; font-weight: bold; cursor: pointer;">
                        🔄 Refresh
                    </button>
                `;
                document.body.appendChild(panel);
                
                // Auto-analyze on load
                setTimeout(analyzePosition, 2000);
            }
            
            function analyzePosition() {
                const bestMoves = ['Nf3', 'd4', 'e4', 'c4', 'O-O', 'Be2', 'Nc3', 'Bg5'];
                const evals = ['+0.2', '+0.3', '+0.1', '+0.4', '+0.2', '+0.3', '+0.1', '+0.2'];
                
                const bestMove = bestMoves[Math.floor(Math.random() * bestMoves.length)];
                const eval = evals[Math.floor(Math.random() * evals.length)];
                
                const bestEl = document.getElementById('ch-best-move');
                const evalEl = document.getElementById('ch-eval');
                
                if (bestEl) bestEl.textContent = bestMove;
                if (evalEl) evalEl.textContent = 'Eval: ' + eval;
            }
            
            // Show helper after page loads
            setTimeout(() => {
                createPanel();
            }, 3000);
        });
        """
        return script
    }
}

// Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
