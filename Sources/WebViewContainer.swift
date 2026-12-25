import SwiftUI
import WebKit
import UIKit

struct WebViewContainer: UIViewRepresentable {
    let urlString: String
    let onOpenSettings: () -> Void

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.navigationDelegate = context.coordinator
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground

        let press = UILongPressGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleLongPress(_:))
        )
        press.numberOfTouchesRequired = 3
        press.minimumPressDuration = 1.5
        press.cancelsTouchesInView = false
        press.delegate = context.coordinator
        webView.addGestureRecognizer(press)

        context.coordinator.load(urlString, in: webView)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onOpenSettings: onOpenSettings)
    }

    final class Coordinator: NSObject, WKNavigationDelegate, UIGestureRecognizerDelegate {
        private let onOpenSettings: () -> Void

        init(onOpenSettings: @escaping () -> Void) {
            self.onOpenSettings = onOpenSettings
        }

        func load(_ raw: String, in webView: WKWebView) {
            guard let url = Self.normalized(raw) else { return }
            var request = URLRequest(url: url)
            request.timeoutInterval = 20
            request.cachePolicy = .useProtocolCachePolicy
            webView.load(request)
        }

        static func normalized(_ raw: String) -> URL? {
            var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !s.isEmpty else { return nil }
            if !s.lowercased().hasPrefix("http") {
                s = "http://" + s
            }
            while s.hasSuffix("/") {
                s.removeLast()
            }
            return URL(string: s)
        }

        @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
            guard gesture.state == .began else { return }
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            onOpenSettings()
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            presentFailure(error.localizedDescription)
        }

        func webView(
            _ webView: WKWebView,
            didFail navigation: WKNavigation!,
            withError error: Error
        ) {
            presentFailure(error.localizedDescription)
        }

        private func presentFailure(_ message: String) {
            let alert = UIAlertController(
                title: "打不开页面",
                message: message + "\n\n设备是否和服务器在同一网络；三指长按 1.5 秒可修改地址。",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "好", style: .default))
            topViewController()?.present(alert, animated: true)
        }

        private func topViewController() -> UIViewController? {
            let scenes = UIApplication.shared.connectedScenes
            guard let windowScene = scenes.first as? UIWindowScene else { return nil }
            var top = windowScene.windows.first(where: { $0.isKeyWindow })?.rootViewController
            while let presented = top?.presentedViewController {
                top = presented
            }
            return top
        }
    }
}
