import SwiftUI

struct ReferenceTabView: View {
    private struct KeyRefRow: Identifiable {
        let id = UUID()
        let key: String
        let normalBehavior: String
        let terminalBehavior: String
    }

    private let specialKeyRows: [KeyRefRow] = [
        KeyRefRow(key: "[>_] (N / T)", normalBehavior: "Terminal モードへ切替", terminalBehavior: "Normal モードへ切替"),
        KeyRefRow(key: "← / → / ↑ / ↓", normalBehavior: "テキスト内カーソル移動", terminalBehavior: "ESC[D / C / A / B"),
        KeyRefRow(key: "home / end", normalBehavior: "行頭 / 行末へ移動", terminalBehavior: "ESC[H / ESC[F"),
        KeyRefRow(key: "pgup / pgdn", normalBehavior: "5行上 / 5行下へ移動", terminalBehavior: "ESC[5~ / ESC[6~"),
        KeyRefRow(key: "del", normalBehavior: "カーソル直後の1文字削除", terminalBehavior: "ESC[3~"),
        KeyRefRow(key: "ins", normalBehavior: "Terminal モード時のみ送信", terminalBehavior: "ESC[2~"),
        KeyRefRow(key: "F1 – F4", normalBehavior: "Terminal モード時のみ送信", terminalBehavior: "ESC OP – ESC OS"),
        KeyRefRow(key: "F5 – F12", normalBehavior: "Terminal モード時のみ送信", terminalBehavior: "ESC[15~ – ESC[24~"),
        KeyRefRow(key: "esc", normalBehavior: "修飾解除 / ESC (0x1B)", terminalBehavior: "ESC (0x1B)"),
        KeyRefRow(key: "tab / shift+tab", normalBehavior: "Tab (\\t)", terminalBehavior: "Tab / Backtab (ESC[Z)"),
    ]

    private let shortcutRows: [(String, String)] = [
        ("ctrl + c", "0x03 (SIGINT — 実行中コマンドの中断)"),
        ("ctrl + d", "0x04 (EOF — シェル終了 / 入力終了)"),
        ("ctrl + l", "0x0C (画面クリア)"),
        ("ctrl + r", "0x12 (コマンド履歴の逆検索)"),
        ("ctrl + a / e", "0x01 / 0x05 (行頭 / 行末移動)"),
        ("ctrl + z", "0x1A (ジョブの一時停止)"),
        ("alt + b / f", "ESC b / ESC f (単語単位で前後移動)"),
        ("alt + .", "ESC . (直前コマンドの最後の引数を挿入)"),
        ("数字・記号を長押し", "Shift なしで上段記号 (! @ # { } | ~ 等) を直接入力"),
        ("shift ダブルタップ", "Shift ロック (もう一度タップで解除)"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Reference")
                    .font(.system(size: 30, weight: .bold))

                sectionCard(title: "特殊キーの動作（Normal / Terminal 切替）") {
                    VStack(spacing: 0) {
                        HStack {
                            Text("キー").frame(width: 110, alignment: .leading)
                            Text("Normal (N)").frame(maxWidth: .infinity, alignment: .leading)
                            Text("Terminal (T)").frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)

                        Divider()

                        ForEach(specialKeyRows) { row in
                            HStack(alignment: .top) {
                                Text(row.key)
                                    .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                                    .frame(width: 110, alignment: .leading)
                                Text(row.normalBehavior)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(row.terminalBehavior)
                                    .font(.system(size: 12, design: .monospaced))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.vertical, 8)
                            Divider()
                        }
                    }
                }

                sectionCard(title: "よく使うシェルショートカットと便利操作") {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(shortcutRows, id: \.0) { item in
                            HStack(alignment: .top, spacing: 12) {
                                Text(item.0)
                                    .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                                    .frame(width: 150, alignment: .leading)
                                Text(item.1)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
    }

    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content()
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }
}
