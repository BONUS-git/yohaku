# 図: 撮影から確認カード・保存・月表示までの順（シーケンス）

- FR: FR-002, FR-005, FR-006, FR-016, FR-019, FR-025, FR-026, FR-027, FR-028, FR-029, FR-030, FR-032, FR-037, FR-038
- ADR: 0001, 0003, 0004
- 確かめた M: M1

対応する文書は `async.md` の ③（まとめての取り込み）・④（画像の掃除）・⑥（紐づけの日付の直し）・⑦（予定の読み取り）と
「状態の切り替え」、`api.md` の「差し替え口」「画像の書き込みの順とトランザクション」「ドメインの関数」「操作の一覧」
（取り込む・確認カードを保存する・カードを捨てる・月を出す）、`db.md` の「画像」。
名前は `api.md` の差し替え口・メソッド・操作にそろえる。画面は操作だけを呼び、DB に触るのは保存の差し替え口だけ。
OCR は 1 枚ずつ順に別の isolate で裏で読み、読み終えたカードから順に出す。保存と捨てるは利用者が押した順に行う。
DB の書き込みは主の側で行う。

```mermaid
sequenceDiagram
    autonumber
    actor U as 利用者
    participant UI as 画面（確認カード・月表示）
    participant UC as 操作（usecase）
    participant D as ドメインの関数
    participant IP as ImagePicker
    participant IS as ImageStore
    participant TR as TextRecognizer（isolate）
    participant ER as EntryRepository
    participant RR as RecurringRepository
    participant SR as SettingsRepository
    participant ES as EventSource
    participant CL as Clock

    Note over U,CL: 取り込む（FR-025・async.md の ③・④）
    U->>UI: 撮る・写真から選ぶ・スクリーンショットを選ぶ
    UI->>UC: 取り込む
    UC->>ER: imagePaths（エントリが指す image_path の集合。読むだけ）
    ER-->>UC: 指すパスの集合
    UC->>IS: sweep（指すパスの集合を渡す。images/pending/ と、集合にない images/ の画像・キャッシュの写しを消す。④）
    UC->>IP: takePhoto または pickImages（上限 30）
    IP-->>UC: 画像（1 枚以上）／権限なし（takePhoto のみ）／取りやめ／使えない
    Note over UC,UI: 権限なしは取り込みを始めず、設定画面へのボタンを示す（NFR-006）
    UC->>D: 取り込みの確かめ（31 枚以上を断る・JPEG・PNG・HEIC）
    alt 31 枚以上
        D-->>UC: 断る
        UC-->>UI: 取り込みを始めず「1 回に 30 枚まで」と示す
    else 通る
        D-->>UC: 通る画像（ほかの形式は「読めない画像」の空のカード）
        UC->>IS: putPending（images/pending/ に置く）
    end

    par OCR は裏で 1 枚ずつ順に（FR-030）
        loop 画像ごとに順に
            UC->>TR: recognize（画像のパス。長辺 4,000px 超は TR が fitLongSide で大きさを決めてメモリ上で縮めて読む）
            alt 読めた
                TR-->>UC: 文字の行の一覧
                UC->>D: レシートの読み取り（合計・日付・店名だけ。FR-026・FR-027）
                D-->>UC: 下書き（取れない項目は空。FR-028）
            else 失敗
                TR-->>UC: 失敗
                Note over UC: 空欄のカードで続け、残りも読む。空のカードも金額を入れれば保存できる（FR-028）
            end
            UC-->>UI: 確認カード（読み終えたカードから順に出す。1 枚目を先に出し、残りは裏で読む）
        end
    and 保存と捨てるは利用者が押した順（押せるのは読み終えたカードだけ）
        loop 押された操作ごとに
            alt 保存（FR-029）
                U->>UI: 直す欄をその場で直して「保存」
                UI->>UC: 確認カードを保存する
                UC->>D: 入力の確かめ（金額 1〜9,999,999,999 円・利用先 100 字・メモ 1,000 字）
                alt 外れた（金額が空を含む。ADR 0001・FR-038）
                    D-->>UC: 外れた欄と理由
                    UC-->>UI: 「保存」を押せない。欄と理由をその場で示す
                else 通る
                    UC->>ER: save（source = image・import_key 付きで 1 トランザクション。image_path は入れない）
                    ER-->>UC: 確定（二度押しでも 1 行）
                    UC->>SR: get（delete_image_after_ocr）
                    alt 0（画像を残す）
                        UC->>IS: commit（images/ に移す）
                        IS-->>UC: images/ からの相対パス
                        UC->>ER: setImagePath（確定のあとの別の 1 文。止まれば NULL のまま ④ で消える）
                    else 1（OCR 後に自動削除。FR-037）
                        UC->>IS: delete（image_path は入れない）
                    end
                    UC-->>UI: 次のカードへ
                end
            else 閉じる・次へ送る（FR-038）
                U->>UI: 閉じる・次へ
                UI->>UC: カードを捨てる
                UC->>IS: delete（その場で消す。DB は書かず、エントリの行は作らない）
            end
        end
    end

    Note over U,CL: 月を出す（FR-032・FR-005・async.md の「状態の切り替え」・⑥・⑦）
    UI->>UC: 月を出す
    UC->>CL: today（操作の始めに 1 回だけ）
    CL-->>UC: 今日
    UC->>SR: get（week_start・visible_calendars）
    UC->>ER: inMonth（その月の entries と event_links）
    UC->>RR: all（定期項目の全件）
    UC->>D: 回の計算・状態の判定（日付 ≤ 今日なら実績。保存しない）・月の集計（skipped = 1 は数えない）
    D-->>UC: 日ごとの合計・実績と予定
    UC-->>UI: 月表示（先に出せるほうを出す）
    par 予定は別に読む
        UC->>ES: eventsIn（visible_calendars・その月。権限を求めない）
        ES-->>UC: 予定の一覧／権限なし／使えない
        UC-->>UI: 予定の有無（権限なし・使えないときは予定なしで続ける）
        opt 繰り返しでない予定の開始が instance_start と違う（⑥）
            UC->>ER: fixLinkDate（直す紐づけごとに 1 トランザクション。エントリの date と instance_start）
        end
    end
```
