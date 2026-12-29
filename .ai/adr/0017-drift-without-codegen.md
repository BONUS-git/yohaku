# 0017 — drift はコード生成なしの SQL で使う

- 状態: 採用
- 日付: 2026-12-29

## 背景

- 保存は drift の SQLite（ADR 0004）。drift の表の定義とクエリの型は、ふつう `drift_dev` と `build_runner` で生成する。
- ジョブは `flutter`・`dart` を決まった命令だけで動かし、`dart run build_runner` を自分では動かせない（`environment.md` の §2）。
  生成物をレポジトリに入れるなら、生成物が定義とずれていないことの点検も要る。
- 段 1 の表は `entries` の 1 つで、文は数えるほどしかない。

## 決定

drift の `GeneratedDatabase` を手で継ぎ（`app/lib/data/app_database.dart`）、表は `app/lib/data/schema.dart` の SQL の DDL で作り、
読み書きは引数つきの文（`customSelect`・`customInsert`・`customUpdate`・`customStatement`。値は `Variable`）で書く。
`drift_dev`・`build_runner` は依存に足さない。値を SQL の文字列に連結しない（`security.md` の「LLM と OCR の結果に任せない決まり」）。

## 理由

- 生成の手順が要らず、`flutter test --no-pub` と `check.sh` だけで動く。生成物のずれの点検が要らない
- DDL が `db.md` の表の文字どおりに読める。CHECK・UNIQUE を SQL で書ける

## 代わりの案（選ばなかった理由）

| 案 | 選ばなかった理由 |
|---|---|
| `drift_dev` と `build_runner` | ジョブが `dart run` を動かせない。生成物の点検を足すことになる |
| 生成物をマスターが作ってコミットする | 表を足すたびにマスターの手が要る |
| 別の保存の部品 | ADR 0004 を変えることになる |

## 影響

- 移す処理（`MigrationStrategy.onUpgrade`）のテストは、drift の `SchemaVerifier` を使わず、版ごとの DDL と `sqlite_master` を比べる。
  版ごとの DDL の写し（`app/drift_schemas/`）は、M1 の表がそろってから置く（`gaps.md` の G-071）
- 表を足すチケットは、`schema.dart` に DDL を足し、`db.md` の表と合わせる。公開の前は版 1 のまま足す `[assumed]`
- 型つきのクエリの補助（drift の `select` など）は使わない。行の読み取りは `repository` の中の 1 か所で型に直す
