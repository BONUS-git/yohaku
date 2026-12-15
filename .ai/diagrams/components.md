# 図: コンポーネント（端末・部品・主な技術）

- FR: FR-001, FR-002, FR-003, FR-004, FR-005, FR-006, FR-007, FR-008, FR-009, FR-010, FR-011, FR-012, FR-013, FR-014, FR-015, FR-016, FR-017, FR-018, FR-019, FR-020, FR-021, FR-022, FR-023, FR-024, FR-025, FR-026, FR-027, FR-028, FR-029, FR-030, FR-031, FR-032, FR-033, FR-034, FR-035, FR-036, FR-037, FR-038
- ADR: 0003, 0004, 0006, 0007, 0008
- 確かめた M: M1

対応する文書は `architecture.md` と ADR 0004 の「決定」。構成要素は端末のアプリ 1 つだけで、サーバー・定時の処理・通信
（Android の INTERNET の権限）はない。Web（ブラウザ）では動かさない。OS に触れる差し替え口は `api.md` の一覧のとおり
`EventSource`（カレンダー）・`TextRecognizer`（OCR）・`ImagePicker`（カメラ・写真）・`ImageStore`（画像のファイル）・`Clock`・`ShareTarget`
（図では画像と OCR とカレンダーの流れに関わる 4 つを描く）。部品の名前は `architecture.md` の「部品と責務」と同じ。

```mermaid
flowchart TB
    subgraph device["端末（iOS と Android）"]
        subgraph app["余白のアプリ 1 つ（Flutter / Dart）<br/>サーバー・定時の処理・INTERNET の権限は持たない"]
            subgraph dart["Dart の部品"]
                ui["画面<br/>月表示・日の詳細・確認カード<br/>手入力・定期項目・設定"]
                entry["エントリ・状態の判定"]
                rec["定期項目と回の計算<br/>ADR 0003"]
                link["予定への金額の紐づけ"]
                intake["画像の取り込み"]
                parse["レシートの読み取り<br/>合計・日付・店名"]
                csv["書き出し CSV"]
                store[("保存<br/>SQLite・drift<br/>ADR 0006")]
                ip{{"差し替え口 ImagePicker"}}
                tr{{"差し替え口 TextRecognizer"}}
                es{{"差し替え口 EventSource"}}
                is{{"差し替え口 ImageStore"}}
            end
            img[("画像のファイル<br/>images/・images/pending/<br/>アプリの保存領域")]
            subgraph native["OS に触れる部品（platform/・platform channel）"]
                ocr["TextRecognizer の実装（文字の認識）<br/>PP-OCR（ONNX）・ONNX Runtime Mobile<br/>モデルは同梱"]
                ipimpl["ImagePicker・ImageStore の実装<br/>OS 標準のカメラと写真の選択・画像のファイル"]
                ek["EventKit（Swift・iOS）"]
                cc["CalendarContract（Kotlin・Android）"]
            end
        end
        cal[("端末の標準カレンダー<br/>読み取りのみ")]
        cam["カメラ・写真"]
        share["OS の共有の画面"]
        enc["OS の暗号化<br/>ADR 0007"]
        backup["OS のバックアップ<br/>外す・ADR 0008"]
    end

    cam --> ipimpl --> ip --> intake
    intake --> tr --> ocr
    intake --> is --- ipimpl
    ipimpl --> img
    ocr --> parse --> ui
    ui --> entry --> store
    ui --> rec --> store
    ui --> link --> store
    cal --> ek --> es
    cal --> cc --> es
    es --> ui
    ui -. 作成は OS 標準の画面を開く .-> cal
    store --> csv --> share
    store -. 画像の参照 image_path .-> img
    store -. 保存領域 .- enc
    img -. 保存領域 .- enc
    store -. 対象から外す .- backup
    img -. 対象から外す .- backup
```
