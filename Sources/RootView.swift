import SwiftUI

struct RootView: View {
    @AppStorage("server_url") private var serverURL: String = ""
    @State private var showSettings: Bool = false

    var body: some View {
        Group {
            if showSettings || serverURL.isEmpty {
                SettingsView(serverURL: $serverURL) {
                    showSettings = false
                }
            } else {
                WebViewContainer(
                    urlString: serverURL,
                    onOpenSettings: { showSettings = true }
                )
                .ignoresSafeArea(.container, edges: .bottom)
            }
        }
    }
}
