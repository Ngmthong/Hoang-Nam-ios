import SwiftUI
import WebKit
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var exportedFileURL: URL?
    @State private var showShareSheet = false

    var body: some View {
        ZStack {
            Color(red: 0.02, green: 0.02, blue: 0.027)
                .ignoresSafeArea()

            BundleStudioWebView(
                onDownloadData: { data, suggestedName in
                    saveAndShare(data: data, fileName: suggestedName)
                }
            )
            .ignoresSafeArea()
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = exportedFileURL {
                ShareSheet(activityItems: [url])
            }
        }
    }

    private func saveAndShare(data: Data, fileName: String) {
        let safeName = fileName.isEmpty ? "modified_bundle" : fileName
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(safeName)
        do {
            try data.write(to: tempURL, options: .atomic)
            exportedFileURL = tempURL
            showShareSheet = true
        } catch {
            print("Lỗi ghi file: \(error.localizedDescription)")
        }
    }
}

struct BundleStudioWebView: UIViewRepresentable {
    let onDownloadData: (Data, String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.preferences.javaScriptEnabled = true
        config.userContentController.add(context.coordinator, name: "ipaBridge")

        let bridgeScript = WKUserScript(
            source: """
            (function() {
                const origCreateObjectURL = URL.createObjectURL;
                const blobMap = new Map();
                URL.createObjectURL = function(obj) {
                    const url = origCreateObjectURL.apply(this, arguments);
                    if (obj instanceof Blob) {
                        blobMap.set(url, obj);
                    }
                    return url;
                };

                document.addEventListener('click', function(e) {
                    const a = e.target.closest('a[download]');
                    if (!a) return;
                    const blob = blobMap.get(a.href);
                    if (blob) {
                        e.preventDefault();
                        const reader = new FileReader();
                        reader.onload = function() {
                            const base64 = reader.result.split(',')[1] || '';
                            window.webkit.messageHandlers.ipaBridge.postMessage({
                                action: 'saveFile',
                                filename: a.download || 'output.bin',
                                base64: base64
                            });
                        };
                        reader.readAsDataURL(blob);
                    }
                }, true);
            })();
            """,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        config.userContentController.addUserScript(bridgeScript)

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.02, green: 0.02, blue: 0.027, alpha: 1.0)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.uiDelegate = context.coordinator

        if let htmlURL = Bundle.main.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(htmlURL, allowingReadAccessTo: htmlURL.deletingLastPathComponent())
        } else {
            webView.loadHTMLString("<h3>Không tìm thấy index.html trong Bundle</h3>", baseURL: nil)
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    class Coordinator: NSObject, WKScriptMessageHandler, WKUIDelegate {
        let parent: BundleStudioWebView

        init(_ parent: BundleStudioWebView) {
            self.parent = parent
        }

        func userContentController(_ userContentController: WKScriptMessageHandler, didReceive message: WKScriptMessage) {
            guard message.name == "ipaBridge",
                  let body = message.body as? [String: Any],
                  let action = body["action"] as? String,
                  action == "saveFile",
                  let filename = body["filename"] as? String,
                  let base64 = body["base64"] as? String,
                  let data = Data(base64Encoded: base64) else {
                return
            }
            DispatchQueue.main.async {
                self.parent.onDownloadData(data, filename)
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
