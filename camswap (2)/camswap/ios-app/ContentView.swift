import SwiftUI

struct ContentView: View {
    @StateObject private var store = WebViewStore()

    @AppStorage("camswap.startURL") private var startURL: String = "https://your-streaming-service.example.com"
    @AppStorage("camswap.serverUrl") private var serverUrl: String = "wss://your-signaling-server.example.com"
    @AppStorage("camswap.room") private var room: String = "stream-1234"
    @AppStorage("camswap.showBadge") private var showBadge: Bool = true

    @State private var showSettings: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            if showSettings {
                settingsPanel
                    .padding(12)
                    .background(Color(.secondarySystemBackground))
            }

            HStack(spacing: 8) {
                Button {
                    withAnimation { showSettings.toggle() }
                } label: {
                    Image(systemName: "gearshape")
                }

                Button {
                    store.webView.goBack()
                } label: {
                    Image(systemName: "chevron.left")
                }
                .disabled(!store.webView.canGoBack)

                Button {
                    store.reload()
                } label: {
                    Image(systemName: store.isLoading ? "xmark" : "arrow.clockwise")
                }

                Text(store.statusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)

                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)

            Divider()

            WebViewRepresentable(webView: store.webView)
        }
        .onAppear {
            applyAndLoad()
        }
    }

    private var settingsPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Настройка подмены камеры")
                .font(.headline)

            labeledField("Адрес стримингового сервиса", text: $startURL)
            labeledField("Signaling server (wss://...)", text: $serverUrl)
            labeledField("Код комнаты", text: $room)

            Toggle("Показывать статус-бейдж (для отладки)", isOn: $showBadge)

            Button {
                applyAndLoad()
                withAnimation { showSettings = false }
            } label: {
                Text("Применить и открыть")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func labeledField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            TextField(label, text: text)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.none)
                .disableAutocorrection(true)
        }
    }

    private func applyAndLoad() {
        store.applyCamswapConfig(
            serverUrl: serverUrl,
            room: room,
            showStatusBadge: showBadge
        )
        store.load(urlString: startURL)
    }
}

#Preview {
    ContentView()
}
