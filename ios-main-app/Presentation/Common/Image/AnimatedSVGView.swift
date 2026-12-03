//
//  AnimatedSVGView.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import SwiftUI
import WebKit

/// Plays an SVG's own animation (CSS or SMIL) in a web view, filling or
/// fitting its frame the way an image does with `contentMode`.
///
/// `still` shows until the web view has drawn, so there's never a blank frame.
/// Each instance runs a web view, so use it for the one scene on screen, not
/// for rows of cards.
struct AnimatedSVGView: View {
    let data: Data
    let still: UIImage
    var contentMode: ContentMode = .fill

    @State private var isLoaded = false

    var body: some View {
        ZStack {
            Image(uiImage: still)
                .resizable()
                .aspectRatio(contentMode: contentMode)
                .opacity(isLoaded ? 0 : 1)

            SVGWebView(data: data, contentMode: contentMode) { isLoaded = true }
                .opacity(isLoaded ? 1 : 0)
        }
        .animation(.easeOut(duration: 0.2), value: isLoaded)
        .allowsHitTesting(false)
    }
}

/// A transparent, non-interactive web view showing one SVG.
private struct SVGWebView: UIViewRepresentable {
    let data: Data
    let contentMode: ContentMode
    let onLoad: () -> Void

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        // The page is only an <img>; nothing on it needs scripts or storage.
        configuration.defaultWebpagePreferences.allowsContentJavaScript = false
        configuration.websiteDataStore = .nonPersistent()
        configuration.suppressesIncrementalRendering = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isUserInteractionEnabled = false
        webView.navigationDelegate = context.coordinator
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.onLoad = onLoad
        context.coordinator.show(Self.page(data: data, contentMode: contentMode), in: webView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    /// The SVG as an `<img>` covering the page. `object-fit` crops or fits it
    /// like an image, and an SVG shown as an image still plays its animation
    /// but never runs scripts or loads anything from outside.
    private static func page(data: Data, contentMode: ContentMode) -> String {
        let fit = contentMode == .fill ? "cover" : "contain"
        return """
        <!doctype html>
        <html>
        <head>
        <meta name="viewport" content="width=device-width, initial-scale=1, user-scalable=no">
        <style>
        html, body { margin: 0; width: 100%; height: 100%; overflow: hidden; background: transparent; }
        img { display: block; width: 100%; height: 100%; object-fit: \(fit); }
        </style>
        </head>
        <body><img alt="" src="data:image/svg+xml;base64,\(data.base64EncodedString())"></body>
        </html>
        """
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var onLoad: () -> Void = {}
        private var shownPage: String?

        /// Loads `page` unless it's already showing, so SwiftUI updates don't
        /// restart the animation.
        func show(_ page: String, in webView: WKWebView) {
            guard page != shownPage else { return }
            shownPage = page
            webView.loadHTMLString(page, baseURL: nil)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            onLoad()
        }
    }
}
