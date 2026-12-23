import SwiftUI
import UIKit

struct TryItTabView: View {
    @Binding var appearanceRaw: String
    @State private var inputText: String = "git status"

    private let accent = Color(red: 0.20, green: 0.78, blue: 0.55)

    private var tokens: [ArrivedToken] {
        ArrivedVisualizer.tokenize(inputText)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Try it")
                    .font(.system(size: 30, weight: .bold))

                Picker("Appearance", selection: $appearanceRaw) {
                    ForEach(AppearanceOption.allCases) { option in
                        Text(option.title).tag(option.rawValue)
                    }
                }
                .pickerStyle(.segmented)

                RawTerminalTextView(text: $inputText)
                    .frame(minHeight: 112, maxHeight: 160)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(uiColor: .secondarySystemBackground))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.primary.opacity(0.12), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 8) {
                    Text("What arrived")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            if tokens.isEmpty {
                                Text("(empty)")
                                    .font(.system(size: 13, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            } else {
                                ForEach(tokens) { token in
                                    Text(token.display)
                                        .font(.system(size: 14, weight: token.isControl ? .semibold : .regular, design: .monospaced))
                                        .foregroundStyle(token.isControl ? accent : .primary)
                                        .padding(.horizontal, token.isControl ? 6 : 2)
                                        .padding(.vertical, 2)
                                        .background(
                                            RoundedRectangle(cornerRadius: 5)
                                                .fill(token.isControl ? accent.opacity(0.16) : Color.clear)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(uiColor: .secondarySystemBackground))
                    )
                }

                HStack(spacing: 12) {
                    Button {
                        inputText = ""
                    } label: {
                        Text("Clear")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(accent)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(accent.opacity(0.18))
                            )
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text("\(inputText.unicodeScalars.count) scalars")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("入力欄をタップし、地球儀キー 🌐 から「Shell Keyboard」を選んで試してください。入力内容は端末外に送信されません。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text("キーボード本体の ⚙ キーから、キーボード自身の Light / Dark / System 表示と起動モード（N / T）も変更できます。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct RawTerminalTextView: UIViewRepresentable {
    @Binding var text: String

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.font = .monospacedSystemFont(ofSize: 15, weight: .regular)
        textView.backgroundColor = .clear
        textView.autocorrectionType = .no
        textView.autocapitalizationType = .none
        textView.spellCheckingType = .no
        textView.smartQuotesType = .no
        textView.smartDashesType = .no
        textView.smartInsertDeleteType = .no
        textView.keyboardType = .asciiCapable
        textView.text = text
        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        @Binding var text: String

        init(text: Binding<String>) {
            _text = text
        }

        func textViewDidChange(_ textView: UITextView) {
            text = textView.text
        }
    }
}
