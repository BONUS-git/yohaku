# YOH-045 G-033 M1 の実装が確かめたモックとデザインの決まりを指す
状態: open
M: M1
種類: 持ち越しの整理

## 目的

マスターが確かめた画面のデザインのモック（案 A「灰の地」`.ai/design/mock/a-paper-gray/` の 7 画面）と
`.ai/design/notes.md` の決まり（「守ること」「配色」「文字」「余白」）を、M1 の実装が必ず参照するようにする。
今は `roadmap.md` の M1 の「着手の前に要る設計文書」にも、実装のチケットの「依存」にもない（`.ai/gaps.md` の行）。
モックが見せない画面（空の月・許可を断ったときの表示）は、`notes.md` の決まりに沿って実装の中で描く `[assumed]`。

## 範囲

- `.ai/roadmap.md` の M1 の「着手の前に要る設計文書」に `design/notes.md` と `design/mock/a-paper-gray/` を足す
- `.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の順で、YOH-045 を YOH-025 の直前に入れる
- 実装のチケットの「依存」に、受け持つ画面のモックを 1 行ずつ足す:
  YOH-033（`index.html`・`day.html`・`entry.html`・`settings.html`）・YOH-034（`capture.html`）・
  YOH-035（許可を断ったときの表示。`notes.md` の「守ること」）・YOH-036（`day.html`・`settings.html`）・
  YOH-037（`recurring.html`・`recurring-new.html`）・YOH-039（`settings.html`）
- YOH-033 に、空の月（初めて開いた月）の表示の既定を `[assumed]` で書く
- `.ai/gaps.md` のこのチケットの題の行の仕分けを「決定」にし、理由に `残りはない` を書き、出どころに YOH-045 を足す
- 変えないもの: `mvp.md`・`design/`・`status.md`・`triage.md`・ADR・各チケットの「受け持つ TC」と「受け入れ確認」

## 受け入れ確認

- `.ai/roadmap.md` の M1 の「着手の前に要る設計文書」に `design/notes.md` と `design/mock/a-paper-gray/` がある
- `.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の順で、YOH-045 が YOH-025 の直前にある
- YOH-033・YOH-034・YOH-035・YOH-036・YOH-037・YOH-039 の「依存」に、上の範囲の画面のモックか `notes.md` の行がある
- YOH-033 に空の月の表示の既定（`[assumed]`）がある
- `.ai/gaps.md` のこのチケットの題の行の仕分けが「決定」で、列が 5 つで、理由に `残りはない` があり、出どころに YOH-045 がある
- `sh scripts/check.sh` が通る
