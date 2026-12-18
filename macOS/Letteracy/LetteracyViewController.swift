import AppKit
import WebKit

final class LetteracyViewController: NSViewController, WKNavigationDelegate {
    private let assetServer: OfflineAssetServer
    private let webView: WKWebView = {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.mediaTypesRequiringUserActionForPlayback = []
        return WKWebView(frame: .zero, configuration: configuration)
    }()

    private let errorLabel: NSTextField = {
        let label = NSTextField(wrappingLabelWithString:
            "LETTERACY could not start. Close and reopen the app to try again.")
        label.alignment = .center
        label.textColor = .secondaryLabelColor
        return label
    }()

    init(assetServer: OfflineAssetServer) {
        self.assetServer = assetServer
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func loadView() {
        view = NSView()
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor

        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        assetServer.start { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let url):
                    self.webView.load(URLRequest(url: url))
                case .failure:
                    self.webView.removeFromSuperview()
                    self.errorLabel.translatesAutoresizingMaskIntoConstraints = false
                    self.view.addSubview(self.errorLabel)
                    NSLayoutConstraint.activate([
                        self.errorLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
                        self.errorLabel.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),
                        self.errorLabel.leadingAnchor.constraint(
                            greaterThanOrEqualTo: self.view.leadingAnchor,
                            constant: 24
                        ),
                        self.errorLabel.trailingAnchor.constraint(
                            lessThanOrEqualTo: self.view.trailingAnchor,
                            constant: -24
                        )
                    ])
                }
            }
        }
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard navigationAction.request.url?.host == OfflineAssetServer.host else {
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }
}
