# Shell Keyboard (75% Layout for iPadOS)

iPad の「設定 ＞ 一般 ＞ キーボード」に追加して使える、**75% US 配列（F1〜F12・数字行・Caps Lock・逆T字矢印・右端ナビ列付き）** のカスタムキーボードアプリです。

## 主な特徴

- **6段・75% フル配列**：`esc` / `F1`〜`F12` / `ins` / `del` / 数字行 / `home`・`end`・`pgup`・`pgdn` / 逆T字矢印
- **Normal (`N`) / Terminal (`T`) モード切替**：右下の `[>_]` キーで、通常アプリ向けのカーソル移動とターミナル向けの ANSI/VT100 エスケープシーケンス送信を切り替え可能
- **修飾キー**：`shift`（ワンショット／ダブルタップでロック）、`caps`、`ctrl`（`Ctrl+C`, `Ctrl+D`, `Ctrl+R` 等の制御文字）、`alt`（`ESC` 前置）
- **上部ユーティリティバー**：Undo / Redo / Paste とリアルタイム状態表示
- **インライン設定（`⚙` キー）**：App Groups 不要でキーボード自身の `System / Light / Dark` と起動モード（`N / T`）をその場で変更・保存
- **3タブ本体アプリ**：`Install`（追加手順＆有効化状態確認）、`Try it`（入力テスト＆`What arrived` 制御文字可視化）、`Reference`（全キー対応表）

---

## Mac なしで iPad に入れる手順（Codemagic 無料枠 または GitHub Actions ＋ SideStore / AltStore）

### 1A. Codemagic（おすすめ・月 500 分無料・待ち時間ほぼゼロ）で未署名 `.ipa` をビルドする

1. [Codemagic](https://codemagic.io/) を開き、**Sign up / Log in with GitHub** で GitHub アカウントでログインします。
2. **Add application** → GitHub を選択 → **`shell-keyboard-ipad`** を選び、プロジェクト種別は **iOS App**（`codemagic.yaml` を使用）を選択します。
3. **Start new build** → ワークフロー **`Build Unsigned iPadOS IPA` (`ios-unsigned-ipa`)** を選んでビルドを開始します（約 2〜3 分で完了）。
4. 完了後、画面の **Artifacts** から **`ShellKeyboard.ipa`** を直接ダウンロードします（ZIP 解凍不要）。

### 1B. GitHub Actions で未署名 `.ipa` をビルドする（予備）

1. GitHub リポジトリ画面の **Actions** タブを開きます。
2. 左メニューの **Build Unsigned iPadOS IPA** を選び、**Run workflow** を実行します（`main` ブランチへのソース更新時にも自動実行されます）。
3. 完了後、ワークフロー結果の下部 **Artifacts** から **`ShellKeyboard-ipa`** をダウンロードして解凍すると、**`ShellKeyboard.ipa`** が取り出せます。

### 2. SideStore / AltStore で iPad にインストールする

1. iPad の「ファイル」アプリに `ShellKeyboard.ipa` を保存します。
2. **SideStore**（または **AltStore**）を開き、`My Apps` タブ左上の **`+`** から `ShellKeyboard.ipa` を選択します。
3. 「App Extensions（キーボード機能拡張）を含めてインストールするか」の確認ダイアログが表示されたら、**必ず「Keep App Extensions（機能拡張を保持）」を選択**してください。
   > ※ 機能拡張を除外すると、iPad の「設定 ＞ キーボード」に Shell Keyboard が表示されません。無料 Apple ID の場合は本体とキーボード拡張で App ID を 2 枠使用します。

### 3. iPad の「設定」でキーボードを有効にする

1. iPad の **設定 ＞ 一般 ＞ キーボード ＞ キーボード ＞ 新しいキーボードを追加…** を開きます。
2. 他社製キーボード一覧の **Shell Keyboard** をタップして追加します。
3. 上部バーの貼り付け（Paste）ボタンを使いたい場合は、追加した **Shell Keyboard** をタップして **「フルアクセスを許可」** をオンにします（通信は一切行いません）。
4. 任意の入力欄や「Try it」タブで **地球儀キー 🌐** をタップ（または長押し）し、**Shell Keyboard** に切り替えて完了です。
