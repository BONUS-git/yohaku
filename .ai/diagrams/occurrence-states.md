# 図: エントリと定期項目の回の状態（状態遷移）

- FR: FR-005, FR-006, FR-009, FR-010, FR-011, FR-012, FR-013, FR-014, FR-015, FR-016, FR-018, FR-019
- ADR: 0003, 0006
- 確かめた M: M1

対応する文書は `async.md` の「状態の切り替え」・①・②、`db.md` の「保存した定期項目の回」「データのライフサイクル」
（「保存した定期項目の回」「定期項目を消すとき」）、ADR 0003 と ADR 0006。

- エントリの「予定」「実績」は保存しない。読むたびに「日付 ≤ 今日」なら実績、それ以外は予定と求める（今日は実績。G-012）。
  時機を待って書き換える処理はない
- 定期項目の回は、テンプレートから求める回（行なし）と、`entries` の行にした保存した回（`source = 'recurring'`）がある。
  保存は (`recurring_id`, `date`) の UNIQUE で 1 行に決まり、変更・削除の前の保存は `INSERT OR IGNORE` で上書きしない
- 回ごとの削除の操作はない。数えないときはスキップにする（`db.md`）。保存した回・スキップした回のどちらの行も、日付から
  予定か実績かが求まる（スキップした回は合計に数えない。FR-016）
- エントリの日付は、編集（日の詳細）でも ⑥（月表示の読み取りの中で、繰り返しでない予定に紐づけたエントリの `date` と
  `instance_start` を予定の開始に直す。`async.md` ⑥）でも変わる。変わるのは `date` だけで、予定か実績かは新しい日付から
  読むときに求め直す（発生元の `source` は変えない。`api.md`）
- 求める回も、日付が今日に着けば予定から実績になる（行がないので書き換えはなく、読むたびに求める）。保存した定期項目の回は
  保存した回と同じ「枠」（ADR 0003: 定期項目と日付の組）で、その枠に行があれば求める回は出さない（`db.md` の「保存した定期項目の回」。
  FR-016・NFR-011）

```mermaid
stateDiagram-v2
    state "エントリ（手入力・取り込み・単発の予定）" as Entry {
        state "予定（日付が明日以後）" as Planned
        state "実績（日付が今日以前）" as Actual
        [*] --> Planned: 保存（日付が明日以後）
        [*] --> Actual: 保存（日付が今日以前）
        Planned --> Actual: 今日がその日付に着く（行は書き換えない）
        Planned --> Planned: 日付の編集（明日以後のまま）
        Actual --> Actual: 日付の編集（今日以前のまま）
        Planned --> Actual: 日付の編集（今日以前へ）
        Actual --> Planned: 日付の編集（明日以後へ）
        Planned --> Planned: ⑥ 紐づけの日付の直し（予定の開始に合わせる）
        Planned --> Actual: ⑥ 直した日付が今日以前
        Actual --> Planned: ⑥ 直した日付が明日以後
        Actual --> Actual: ⑥ 直した日付も今日以前
    }
    Entry --> [*]: 日を出すの削除（event_links と画像も消える）

    state "定期項目の回" as Occ {
        state "求める回（未保存・行なし）" as Computed {
            state "予定（日付が明日以後）" as CPlanned
            state "実績（日付が今日以前）" as CActual
            [*] --> CPlanned: 日付が明日以後
            [*] --> CActual: 日付が今日以前
            CPlanned --> CActual: 今日がその日付に着く（行は作らない。求め直すだけ）
        }
        state "保存した回（skipped = 0）" as Saved
        state "スキップした回（skipped = 1）" as Skipped
        [*] --> Computed: テンプレートの周期から generate_from 以後に求める（その枠に保存した回・スキップした回の行がないときだけ）
        Computed --> [*]: その枠に保存した回の行ができた（枠のルールの回は出さない。ADR 0003）
        Computed --> Saved: この回だけ修正
        Computed --> Saved: 変更・終了・削除の前に今日以前の回を保存（INSERT OR IGNORE）
        Computed --> Skipped: この回だけスキップ
        Computed --> [*]: 起点を明日に進めた・終了日を過ぎた・削除（求めなくなる）
        Saved --> Skipped: スキップ
        Skipped --> Saved: 取り消し（skipped = 0 に戻す）
        Saved --> Saved: 修正（テンプレートの変更は届かない）
    }

    state "普通のエントリ（recurring_id = NULL）" as Orphan
    Occ --> Orphan: 削除で過去の実績を残す（今日以前の保存した回・スキップした回）
    Occ --> [*]: 削除で一緒に消す、または残すでも明日以後の行（消える）
    Orphan --> [*]: 日を出すの削除
```
