# 図: システムアーキテクチャ

- FR: FR-001〜FR-038
- ADR: 0001, 0003, 0004, 0006
- 確かめた M: M1

対応する文書は `architecture.md`。構成要素は端末のアプリだけで、サーバー・定時の処理・通信はない。

```mermaid
flowchart TB
    subgraph app["端末のアプリ（Flutter / Dart・iOS と Android）"]
        ui["画面<br/>月表示・日の詳細・確認カード<br/>手入力・定期項目・設定"]
        entry["エントリ・状態の判定"]
        rec["定期項目と回の計算<br/>ADR 0003"]
        link["予定への金額の紐づけ"]
        intake["画像の取り込み"]
        ocr["文字の認識 TextRecognizer<br/>PP-OCR（ONNX）・ONNX Runtime"]
        parse["レシートの読み取り<br/>合計・日付・店名"]
        csv["書き出し CSV"]
        store[("保存<br/>SQLite・drift")]
        events["予定の取得 EventSource<br/>EventKit / CalendarContract"]
    end
    cal[("端末の標準カレンダー<br/>読み取りのみ")]
    cam["カメラ・写真"]
    share["OS の共有の画面"]

    cam --> intake --> ocr --> parse --> ui
    ui --> entry --> store
    ui --> rec --> store
    ui --> link --> store
    cal --> events --> ui
    ui -. 作成は OS 標準の画面を開く .-> cal
    store --> csv --> share
```
