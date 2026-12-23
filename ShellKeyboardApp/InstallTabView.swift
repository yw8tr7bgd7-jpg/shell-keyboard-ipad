import SwiftUI
import UIKit

struct InstallTabView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var isKeyboardAdded: Bool = false

    private let accent = Color(red: 0.20, green: 0.78, blue: 0.55)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Install")
                    .font(.system(size: 30, weight: .bold))

                statusCard

                VStack(alignment: .leading, spacing: 14) {
                    Text("iPad の設定にキーボードを追加する手順")
                        .font(.headline)

                    stepRow(number: 1, title: "設定アプリを開く", detail: "下の「設定を開く」ボタン、または iPad の「設定」アプリを開きます。")
                    stepRow(number: 2, title: "一般 ＞ キーボード ＞ キーボード", detail: "「新しいキーボードを追加…」をタップします。")
                    stepRow(number: 3, title: "「Shell Keyboard」を選択", detail: "他社製キーボード一覧にある「Shell Keyboard」をタップして追加します。")
                    stepRow(number: 4, title: "必要に応じて「フルアクセスを許可」をオン", detail: "上部バーの貼り付け（Paste）ボタンを使う場合のみ必要です。通信は一切行いません。")
                    stepRow(number: 5, title: "地球儀キー 🌐 で切り替え", detail: "「Try it」タブやターミナルアプリの入力欄で地球儀キーをタップ・長押しして切り替えます。")
                }
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(uiColor: .secondarySystemBackground))
                )

                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label("設定アプリを開く", systemImage: "gearshape.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(accent)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .onAppear { refreshKeyboardStatus() }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                refreshKeyboardStatus()
            }
        }
    }

    private var statusCard: some View {
        HStack(spacing: 14) {
            Image(systemName: isKeyboardAdded ? "checkmark.circle.fill" : "keyboard.badge.ellipsis")
                .font(.system(size: 26))
                .foregroundStyle(isKeyboardAdded ? accent : .orange)

            VStack(alignment: .leading, spacing: 3) {
                Text(isKeyboardAdded ? "Shell Keyboard は追加済みです" : "Shell Keyboard はまだ有効化されていません")
                    .font(.headline)
                Text(isKeyboardAdded ? "「Try it」タブで入力と特殊キーの動作を確認できます。" : "下のステップに沿って iPad の設定から追加してください。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("再確認") {
                refreshKeyboardStatus()
            }
            .buttonStyle(.bordered)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }

    private func stepRow(number: Int, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(.black)
                .frame(width: 24, height: 24)
                .background(Circle().fill(accent))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func refreshKeyboardStatus() {
        let hostPrefix = Bundle.main.bundleIdentifier ?? "com.shellkeyboard"
        let activeIDs = UITextInputMode.activeInputModes.compactMap { mode -> String? in
            mode.value(forKey: "identifier") as? String
        }
        isKeyboardAdded = activeIDs.contains { id in
            id.hasPrefix(hostPrefix) || id.localizedCaseInsensitiveContains("shellkeyboard")
        }
    }
}
