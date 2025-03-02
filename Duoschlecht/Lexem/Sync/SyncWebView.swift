//
//  SyncWebView.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.03.2025.
//
import Combine
import os
import SwiftUI
import UIKit
import WebKit

private let FETCH_JS_FILE_NAME = "background"
private let INTERCEPTOR_JS_FILE_NAME = "interceptor"
private let LOGGER_JS_FILE_NAME = "logger"

private let DUOLINGO_URL_STRING = "https://www.duolingo.com/practice-hub/words"
private let DUOLINGO_URL = URL(string: DUOLINGO_URL_STRING)!

private struct WebView: UIViewRepresentable {
	let url: URL
	let targetURL: String
	let onAuth: ([String: String]) -> Void
	
	func makeCoordinator() -> Coordinator {
		Coordinator(self)
	}
	
	func makeUIView(context: Context) -> WKWebView {
		let contentController = WKUserContentController()
		
		let preloadScript = WebView.loadJavaScriptFromAssets(jsFileName: INTERCEPTOR_JS_FILE_NAME)
		let userScript = WKUserScript(source: preloadScript, injectionTime: .atDocumentStart, forMainFrameOnly: false)
		contentController.addUserScript(userScript)
		
		let config = WKWebViewConfiguration()
		config.userContentController = contentController
		
		let webView = WKWebView(frame: .zero, configuration: config)
		webView.navigationDelegate = context.coordinator
		webView.load(URLRequest(url: url))
		return webView
	}
	
	func updateUIView(_ webView: WKWebView, context: Context) {}
	
	internal class Coordinator: NSObject, WKNavigationDelegate {
		var parent: WebView
		
		init(_ parent: WebView) {
			self.parent = parent
		}
		
		private func pollWebViewMessage(webView: WKWebView) async -> [String: String]? {
			let code = WebView.loadJavaScriptFromAssets(jsFileName: FETCH_JS_FILE_NAME)
			
			return await withCheckedContinuation { continuation in
				webView.evaluateJavaScript(code) { jsResult, error in
					if let error = error {
						print("JavaScript Injection Error: \(error.localizedDescription)")
					} else {
						continuation.resume(returning: jsResult as? [String: String])
					}
				}
			}
		}
		
		func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
			Task {
				var result: [String: String]? = nil
				while result == nil {
					result = await pollWebViewMessage(webView: webView)
				}
				
				parent.onAuth(result!)
			}
		}
	}
	
	/// Loads JavaScript from the Asset Catalog
	static func loadJavaScriptFromAssets(jsFileName: String) -> String {
		guard let asset = NSDataAsset(name: jsFileName) else {
			print("Failed to load script.js from assets")
			return ""
		}
		return String(data: asset.data, encoding: .utf8) ?? ""
	}
}

struct SyncWebView: View {
	let isPresented: Binding<Bool>
	
	@Environment(LoadingController.self) var loadingController: LoadingController
	
	private func onJsResult(result: [String: String]) {
		isPresented.wrappedValue = false
		loadingController.isLoading = true
		
		Task {
			do {
				defer{
					loadingController.isLoading = false
				}
				
				try await SyncService().getLexemes(webViewResult: result)
			} catch {
				print(error)
			}
		}
	}

	var body: some View {
		VStack {
			WebView(url: DUOLINGO_URL, targetURL: DUOLINGO_URL_STRING, onAuth: onJsResult)
				.frame(maxWidth: .infinity, maxHeight: .infinity)
		}
		.padding([.top], 16)
		.presentationDragIndicator(.visible)
	}
}
