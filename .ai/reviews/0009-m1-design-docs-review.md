# 0009 M1 の設計の文書を読むレビュー

R-028（`.ai/reviews/0008-phase-evaluation-2026-12-16.md`）への対応。ジョブが書いた設計の文書と新しい図を、書いた変更とは別の
変更で読んだ。この変更では対象を直さない。番号は R-031 から（0008 に R-030 まであり、重ならないようにした `[assumed]`）。

## 対象

- 図: `.ai/diagrams/usecase.md`・`.ai/diagrams/components.md`・`.ai/diagrams/capture-sequence.md`・`.ai/diagrams/er.md`・
  `.ai/diagrams/occurrence-states.md`（各図の `- FR:`・`- ADR:`・`- 確かめた M:` の行を含む）
- 設計の文書: `.ai/requirements.md`・`.ai/features.md`（全体。「画面との対応」を含む）・`.ai/roadmap.md`・`.ai/api.md`・`.ai/db.md`・
  `.ai/async.md`・`.ai/architecture.md`・`.ai/environment.md`・`.ai/security.md`・`.ai/tests/test-plan.md`
- ADR: `.ai/adr/0001-no-save-without-amount.md`・`.ai/adr/0003-materialize-occurrences-through-today.md`・
  `.ai/adr/0004-flutter-on-device-stack.md`・`.ai/adr/0005-measure-ocr-with-synthetic-images.md`・
  `.ai/adr/0006-store-saved-occurrences-as-entries.md`・`.ai/adr/0007-rely-on-os-encryption.md`・
  `.ai/adr/0008-exclude-data-from-os-backup.md`（置き換え済みの 0002 は読まない）
- チケット: `.ai/tickets/YOH-045-design-refs-for-m1-implementation.md` の受け入れ確認（R-029。YOH-053 のマージに相乗りして done になった）
- デザイン: `.ai/design/notes.md`（全体。「デザインの決まり」を含む）・`.ai/design/mock/a-paper-gray/`（`style.css`・
  `index.html`・`day.html`・`capture.html`・`entry.html`・`recurring.html`・`recurring-new.html`・`settings.html`）

## 照らしたこと

| 照らしたこと | 結果 | かかる指摘 |
|---|---|---|
| architecture.md・environment.md ↔ ADR・security.md・test-plan.md（技術・環境の名前と値） | 技術の名前と版の固定は合う。構成と技術の言葉に細かいずれがある | R-047 |
| 図 ↔ db.md（テーブル・キー・制約） | 表・キー・UNIQUE・ON DELETE は合う。NOT NULL・CHECK・既定の書き漏れがある。画像のファイルが構成図にない | R-034・R-044 |
| 図 ↔ async.md・api.md（名前と呼ぶ順） | 差し替え口とメソッドの名前は合う。取り込みの図の画像の書き込みと順が合わない | R-031・R-045 |
| occurrence-states ↔ db.md・ADR 0003・ADR 0006 | 保存した回・スキップ・削除の遷移は合う。日付の編集・実績になる遷移・枠の条件がない | R-033 |
| usecase ↔ features.md | F-01〜F-09 と FR の対応は合う。線と名前に不足がある | R-043 |
| api.md・async.md ↔ security.md | 読めない画像の扱いと縮める処理の受け持ちが合わない。カメラの権限を断られたときの結果の形がない | R-032・R-046 |
| 設計文書 ↔ test-plan.md | NFR-010・security.md の「手」の守り・`deploy/readiness.md` に受け持ちがない | R-038・R-040・R-041 |
| 「画面との対応」↔ notes.md・モック | FR の落ちと、44px の決まりに当たらないボタンがある | R-036・R-037 |
| 図の冒頭の行と roadmap の依存 | 図の `- FR:`・`- ADR:` に過不足がある。段 2 の受け入れ条件と表が合わない。このレビューの指摘のチケットが表にない | R-035・R-039・R-042・R-048 |
| YOH-045 の受け入れ確認 ↔ roadmap・段の実装のチケット・gaps・features・notes・api・security・git | 10 項目すべて満たす（FR の落ちは R-036） | R-029・R-036 |

地図の確かめ: `.ai/` のファイルで地図に載っていないものはなく、地図が指すパスに切れたものはない。固定コードが見つけた切れた参照 2 つは、
秘書の評価の記録の原文にある。0007 の `.ai/diagrams/architecture.md` は YOH-053 で消した図（今の行き先は `.ai/diagrams/components.md`）、
0008 の `.ai/reviews/0008-m1-design-docs.md` は名前が `.ai/reviews/0009-m1-design-docs-review.md` になった。秘書の記録なので書き換えない。

重大の指摘は 0 件。M1 の外の指摘も 0 件なので、`.ai/gaps.md` に足す行はない。

## YOH-045 の受け入れ確認

出どころ: R-029。YOH-045 は YOH-053 のマージに相乗りして done になったので、受け入れ確認の 10 項目を今の文書と git に照らした。

| 項目 | 照らした箇所 | 結果 |
|---|---|---|
| roadmap の M1「着手の前に要る設計文書」 | `.ai/roadmap.md` の 36〜37 行に `design/notes.md` と `design/mock/a-paper-gray/` がある | 満たす |
| open の段の実装のチケットの「依存」 | YOH-033・034・035・036・037・039 は 6 枚とも `状態: open`。依存に (a) を指す行と、受け持つ画面のモックか `notes.md` の行がある | 満たす（done のものはない） |
| YOH-033 の空の月の既定 | `.ai/tickets/YOH-033-stage1-implementation.md` の 42〜45 行に `[assumed]` で書いてある | 満たす |
| G-033 | `.ai/gaps.md` 43 行: 列が 5 つ・仕分けが「決定」・理由に「残りはない」・出どころに YOH-045 | 満たす |
| features.md の「画面との対応」 | 29 行の節。7 画面の行に開く所・F・FR・`api.md` の節があり、F-01〜F-09 がすべて出る。3 つのタブと「撮って記録」の開く所がある。FR-003・FR-007 の落ちは R-036（YOH-064）で直す | 満たす |
| notes.md の「見せる FR」 | `.ai/design/notes.md` の 18〜26 行の表が、`features.md` の 40〜46 行の FR の列と画面ごとに同じ | 満たす |
| 許可の行 | `notes.md` 56〜59 行が、`api.md` の 51・62・67・124 行、`security.md` の「権限」（131 行）と合う。YOH-036 の依存の `settings.html` の行に設定の文を合わせる `[assumed]` がある | 満たす |
| デザインの決まりの節 | `notes.md` の 67〜77 行に 41ee526・efe5329・3ae70df の 3 行があり、各行に当たる画面がある。3 つのコミットの指示と中身が合う | 満たす |
| 「守ること」の照らした先 | `notes.md` の 42〜65 行の各行に、F と `api.md` の操作か「全画面の見た目」がある | 満たす |
| check.sh | `sh scripts/check.sh` が通る | 満たす |

新しい指摘はない。

## 指摘

### R-031 — 取り込みの図の画像の書き込みと順が api.md・async.md と合わない

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/diagrams/capture-sequence.md` の 57〜65 行・68〜72 行・38〜48 行、`.ai/api.md` の 19・92・112〜127 行、
  `.ai/db.md` の「画像」（204 行）、`.ai/async.md` の ③（68 行）
- 何が:
  - 図は `ER` の `save` のあとに「`ER` に image_path を入れる」という 2 つ目の書き込みを描くが、`api.md` の `EntryRepository` に
    そのメソッドがなく、トランザクションの扱いも書いていない。`db.md` は「確定のあとに `images/` に移し、`image_path` を入れる」とだけ書く
  - 「カードを捨てる」は図にだけあり、`api.md` の操作の一覧にない
  - ループが 1 枚ごとに OCR → 確認カード → 保存まで進む形に読め、`async.md` ③ の「1 枚目を先に出し、残りは裏で読む」と合わない
- 直し方の案: `api.md` に `image_path` を入れる書き込み（トランザクションの扱いを含む）と「カードを捨てる」の操作を足し、
  図のループを「OCR は順に裏で、カードの保存と捨てるは利用者が押した順」に分けて描く
- 扱い: チケット YOH-059

### R-032 — 読めない画像を保存させるかが security.md と api.md で違う

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/security.md` の「経路ごとの断る条件と流量の上限」（53〜54 行）、`.ai/api.md` の「取り込みの確かめ」（110 行）
- 何が: security.md は「読めない画像の空のカードにし、保存させない」、api.md と図は「空のカード」とだけ書き、保存できるかを書かない。
  FR-028（取れない項目は空欄）の空のカードは金額を入れて保存できる。「長辺 4,000px 以下に縮める」処理を受け持つ層・差し替え口がどの文書にもない
- 直し方の案: 読めない画像のカードの保存の可否を 1 つに決め、security.md・api.md・図・test-plan.md をそろえる。縮める処理を
  `ImageStore` か `TextRecognizer` の責務として `api.md` に書く
- 扱い: チケット YOH-060

### R-033 — 状態遷移図に日付の編集と求める回が実績になる遷移と枠の条件がない

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/diagrams/occurrence-states.md` の 19〜36 行、`.ai/api.md` の 118〜119 行（日の詳細・手入力で保存する）、
  `.ai/async.md` の ⑥、`.ai/db.md` の 138 行（枠）
- 何が:
  - エントリの日付を編集すると「予定」と「実績」が入れ替わりうるが、図は保存時の日付だけで始まり、編集の遷移がない。
    ⑥（紐づけの日付の直し）による日付の変わり方も描いていない
  - 「求める回」が日付の経過で予定から実績になる遷移がない（エントリには描いてある）
  - 「保存した回がある枠では求める回を出さない」条件（`db.md` 138 行）が `Computed` への遷移に書かれていない
- 直し方の案: エントリに「日付を編集（⑥ を含む）」の遷移を足し、求める回に実績になる遷移と枠の条件を足す
- 扱い: チケット YOH-061

### R-034 — 構成図に画像のファイルがなく差し替え口を 2 つだけと書いている

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/diagrams/components.md` の 8・22・49〜50 行、`.ai/api.md` の 84〜94 行、`.ai/adr/0008-exclude-data-from-os-backup.md`
- 何が: 図は保存の部品を SQLite・drift だけで描き、`images/`（`images/pending/` を含む）の画像のファイルがない。
  バックアップから外す対象と暗号化の対象に画像があるのに、点線が `store` だけを指す。8 行目は差し替え口を `TextRecognizer`・
  `EventSource` の 2 つだけと書くが、`api.md` は `ImagePicker`・`ImageStore`・`Clock`・`ShareTarget` ほかを持つ
- 直し方の案: 画像のファイル（`ImageStore`）を図に足して暗号化・バックアップの点線を結び、8 行目を「OS に触れる差し替え口は …」に直す
- 扱い: チケット YOH-062

### R-035 — 図の冒頭の FR・ADR の行に過不足がある

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/diagrams/er.md`・`.ai/diagrams/occurrence-states.md`・`.ai/diagrams/capture-sequence.md`・`.ai/diagrams/usecase.md` の 3〜4 行目
- 何が:
  - `er.md` は金額の上限（1〜9,999,999,999）の出どころを ADR 0001 とするが、上限は FR-038 で、`- FR:` に FR-038 がない。
    CHECK を持つ `entries` を描くのに ADR 0001 も `- ADR:` にない
  - `occurrence-states.md` は FR-005・FR-006 を挙げるが、FR-018（単発の予定になる遷移）・FR-009〜FR-011（求める回）を落とす
  - `capture-sequence.md` は「月を出す」を描くのに、FR-006・FR-016 と ADR 0003 を落とす
  - `usecase.md` の `- ADR:` に 0006・0007・0008 の扱いが書かれていない（図には出さない旨がない）
- 直し方の案: 各図の中身が実際に描く FR・ADR だけを、指す FR・ADR の本文を読んで 1 つずつ照らして書き直す
- 扱い: チケット YOH-063

### R-036 — 「画面との対応」が画面に出ている FR を落としている

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/features.md` の 43 行・48 行、`.ai/design/mock/a-paper-gray/entry.html`・`capture.html`・`day.html`
- 何が: 48 行の「画面を持たない FR」は FR-001・FR-003・FR-007・FR-008・FR-014・FR-020・FR-027 を挙げるが、そのうち FR-003（種別）は
  手入力の画面に種別の選択があり（43 行の FR 列は FR-002・FR-004・FR-018・FR-031 で FR-003 がない）、FR-007（発生元）は確認カード・
  日の詳細に発生元の表示が出る。この 2 つは画面に出ているのに、表にも列挙にも食い違いがある
- 直し方の案: FR-003・FR-007 を表の該当の画面の行に足し、48 行の列挙を実際にどの画面にも出ないものだけにする
- 扱い: チケット YOH-064

### R-037 — モックの小ボタンが 44px 以上の決まりに当たらない

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/design/notes.md` の 51 行、`.ai/design/mock/a-paper-gray/style.css` の 195 行（`.btn.small { min-height: 36px; … }`）
- 何が: notes.md は「押せるものは高さ 44px 以上」と決めるが、`.btn.small` は 36px で、決まりと確かめ済みのモックが食い違う
- 直し方の案: 決まりを「小ボタンは 36px でも、まわりの余白を含めて押せる領域を 44px 以上にする」などにするか、モックの `.btn.small`
  を直す。モックの直しはマスターの確認が外れるので、次にマスターが確かめる変更とまとめる（CLAUDE.md の決まり）。notes.md の直しだけなら今できる
- 扱い: チケット YOH-065

### R-038 — NFR-010（月表示 1 秒以内）を測る TC がない

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/roadmap.md` の 69・100 行（受け入れ条件と段 1 の受け入れ条件が NFR-010 の計測を求める）、`.ai/tests/test-plan.md`（NFR-010 の行は 0 件）
- 何が: NFR-009 は TC-006 で測るが、NFR-010 は test-plan.md のどの TC も測らない。段 1 の実装のチケット（YOH-033）は計測の結果を求めるが、
  何をどう測るかの TC がない
- 直し方の案: test-plan.md に NFR-010 の TC（件数・端末・測り方・自動か手か）を足し、受け持つチケットと `roadmap.md` §4 の表の行に番号を書く。
  TC の行を足す同じ変更で受け持つチケットを切る（CLAUDE.md の決まり）
- 扱い: チケット YOH-066

### R-039 — 段 2 の受け入れ条件が段 2 の表にないチケットの結果を求めている

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/roadmap.md` の 107〜108 行（段 2 の受け入れ条件）、141〜142 行（段 2 の表は YOH-034・YOH-035 だけ）
- 何が: 段 2 は NFR-009 の計測の結果と OCR の精度の計測の結果を求めるが、それを作る YOH-018（TC-001〜TC-005）・YOH-019（TC-006）が段 2 の
  表にも「依存」にもない。段 2 を始める前に何が done であればよいかが分からない
- 直し方の案: 段 2 の「依存」か表に YOH-018・YOH-019 を前に要るものとして書く（表を指して書く。チケットを並べた順の文字列を写さない）
- 扱い: チケット YOH-067

### R-040 — M1 の受け入れ条件の deploy/readiness.md を作るチケットがない

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/roadmap.md` の 71 行、`.ai/architecture.md` の 127 行（`deploy/readiness.md` に書く）
- 何が: M1 の受け入れ条件は `deploy/readiness.md` を求め、architecture.md が書く内容を決めているが、ファイルを作るチケットがどこにもない
  （チケットを検索しても `readiness` の語は YOH-017 の 1 行のみ）。段 5（通しの確認）の前に作る所が決まっていない
- 直し方の案: `deploy/readiness.md` を書くチケットを切り、roadmap の依存に書く。ストアへの公開とデプロイはしない（CLAUDE.md）
- 扱い: チケット YOH-068

### R-041 — security.md が「手」で確かめるとした守りに TC がない

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/security.md` の 29〜33 行（脅威と守りの表の「手」）、`.ai/tests/test-plan.md`
- 何が: 「他のアプリから読まれる」「端末をなくす・盗まれる」「ログやクラッシュ報告から漏れる」は確かめ方が「手」だが、
  test-plan.md に対応する TC（確かめる手順・両 OS・結果の置き場所）がない。TC-044・TC-045（カメラの権限）は別の守り
- 直し方の案: 3 つの守りの TC を test-plan.md に足し、受け持つチケットと `roadmap.md` §4 の番号を書く
- 扱い: チケット YOH-069

### R-042 — このレビューの指摘のチケットが着手の前に済ませるチケットの表にない

- 区別: 中
- 出どころ: R-028
- 根拠: `.ai/roadmap.md` の 38〜49 行（「重大・中のすべてに直したか理由」と、着手の前に済ませるチケットの表）
- 何が: M1 の依存は設計のレビューの重大・中のすべてに「直した」か理由が書いてあることを求める。このレビューの中の指摘のチケット
  （YOH-059〜YOH-069）が表にないと、段の実装のチケットが先に動ける
- 直し方の案: 表に、題に R-031〜R-041 を持つチケットを行として足し、段の実装のチケットの前に要るものを表で指す。ただし、仕分けで
  「あとで変えても安い」とした行は入れない（秘書の決まり）ので、行ごとに前に要るかを決めて書く
- 扱い: チケット YOH-070

### R-043 — ユースケース図の線と名前

- 区別: 軽微
- 出どころ: R-028
- 根拠: `.ai/diagrams/usecase.md` の 17〜43 行
- 何が: F-02（月表示）が端末のカレンダー（予定の有無）と結ばれていない。F-09 は設定から開くのに、F-07・F-08 の「F-01 を使う」の線との
  対のように、F-09 が F-01 の行を読む線がない。F-08 の名前が `features.md` の F-08 の名前と違う
- 扱い: YOH-063 の範囲に入れる

### R-044 — ER 図に NOT NULL・CHECK・既定の書き漏れがある

- 区別: 軽微
- 出どころ: R-028
- 根拠: `.ai/diagrams/er.md` の 24〜75 行、`.ai/db.md` の「表」
- 何が: `kind`・`source`・`period`・`recurring_event` などの NOT NULL・CHECK・既定が、列によって書いてあったりなかったりする。
  冒頭の 9 行目は「CHECK の中身は db.md」とするので誤りではないが、書き方がそろっていない
- 扱い: YOH-063 の範囲に入れる

### R-045 — 取り込みの図の細部

- 区別: 軽微
- 出どころ: R-028
- 根拠: `.ai/diagrams/capture-sequence.md` の 31・34・82・86 行
- 何が: 30 枚を確かめる位置が、選ぶ前（枚数で選ばせない）か選んだあとかが `api.md` の「取り込みの確かめ」（超える枚数は選ばせず）と合わない。
  月を出すの中の ⑥（紐づけの日付の直し）がない。`eventsIn` の引数 `visible_calendars` と `SR` から取る順が書かれていない。
  `sweep` の対象の説明が `async.md` ④ より短い
- 扱い: YOH-059 の範囲に入れる

### R-046 — カメラの権限を断られたときの結果の形が api.md にない

- 区別: 軽微
- 出どころ: R-028
- 根拠: `.ai/api.md` の「ImagePicker」（88 行）、`.ai/security.md` の「権限」、`.ai/tests/test-plan.md` の TC-044・TC-045
- 何が: `EventSource` は「権限なし」の結果の型を持つが、`ImagePicker.takePhoto` が権限を断られたときの結果の形が書かれていない
- 扱い: YOH-060 の範囲に入れる

### R-047 — 構成と技術の言葉のずれ

- 区別: 軽微
- 出どころ: R-028
- 根拠: `.ai/architecture.md`・`.ai/adr/0004-flutter-on-device-stack.md`・`.ai/diagrams/components.md`
- 何が: 「保存」「画像の取り込み」「OS に触れる薄い部分」などの部品の名前が、architecture.md・図・api.md の層の名前（`data/`・`platform/`）と
  そろっていない。ADR 0004 は採用中の決定で、書き換えない
- 扱い: YOH-062 の範囲に入れる。ADR 0004 は直さない（決定の本文は合っており、言葉のずれは architecture.md と図の側で直す）

### R-048 — 段の依存の列挙が roadmap とチケットで違う

- 区別: 軽微
- 出どころ: R-028
- 根拠: `.ai/roadmap.md` の 97〜98・105〜106・124・131 行、`.ai/tickets/YOH-033-stage1-implementation.md` ほか段の実装のチケットの「依存」
- 何が: 段ごとの設計文書の列挙が、roadmap の段の節と段の実装のチケットの依存で、文書の数・順が違う
- 扱い: YOH-067 の範囲に入れる
