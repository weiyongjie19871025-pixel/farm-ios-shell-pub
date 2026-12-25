import SwiftUI
import Foundation

struct SettingsView: View {
    @Binding var serverURL: String
    var onDone: () -> Void

    @State private var input: String = ""
    @State private var tip: String = ""
    @State private var tipOK: Bool = false
    @State private var testing: Bool = false

    private let defaultURL = "http://192.168.3.95:3007"

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("服务器地址")) {
                    TextField(defaultURL, text: $input)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                }

                Section {
                    Button {
                        test()
                    } label: {
                        HStack {
                            Text(testing ? "测试中..." : "测试连接")
                            Spacer()
                            if !tip.isEmpty {
                                Text(tip)
                                    .foregroundColor(tipOK ? .green : .red)
                            }
                        }
                    }
                    .disabled(testing || input.isEmpty)

                    Button {
                        save()
                    } label: {
                        Text("保存并进入").bold()
                    }
                    .disabled(input.isEmpty)
                }

                Section {
                    EmptyView()
                } footer: {
                    Text("提示：进入后三指长按页面任意位置 1.5 秒，可随时回到这里修改地址。\n地址不带 http:// 也能识别，会自动补上。")
                }
            }
            .navigationTitle("农场助手")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
        .onAppear {
            if input.isEmpty {
                input = serverURL.isEmpty ? defaultURL : serverURL
            }
        }
    }

    private func filledURL() -> String {
        var s = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if !s.lowercased().hasPrefix("http") {
            s = "http://" + s
        }
        while s.hasSuffix("/") {
            s.removeLast()
        }
        return s
    }

    private func test() {
        let raw = filledURL()
        guard let url = URL(string: raw) else {
            tip = "格式不对"
            tipOK = false
            return
        }
        testing = true
        tip = ""
        var request = URLRequest(url: url)
        request.timeoutInterval = 8

        URLSession.shared.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                testing = false
                if let http = response as? HTTPURLResponse {
                    tip = "HTTP \(http.statusCode)"
                    tipOK = true
                } else if error != nil {
                    tip = "连接失败"
                    tipOK = false
                } else {
                    tip = "无响应"
                    tipOK = false
                }
            }
        }.resume()
    }

    private func save() {
        let raw = filledURL()
        guard URL(string: raw) != nil else {
            tip = "格式不对"
            tipOK = false
            return
        }
        serverURL = raw
        onDone()
    }
}
