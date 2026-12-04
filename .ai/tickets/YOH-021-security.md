# YOH-021 セキュリティ設計を書く
状態: done
M: M1
種類: 設計の文書

## 目的

この段階の目標の条件 8（`.ai/security.md` にセキュリティ設計）を進める。`.ai/security.md` を書き、`triage.md` の K-004 を
解く。`open-questions.md` の RK-002（部品を足すときの、通信しないことの確かめ方）と RK-009（権限を断られたときの動き）の
扱いが指す先を作る。

## 範囲

- `.ai/security.md` を新しく書く。前提は `.ai/brief.md`・`.ai/mvp.md`・`.ai/requirements.md`・`.ai/architecture.md`・
  ADR 0004（端末内のスタック）・`.ai/api.md`・`.ai/db.md`・`.ai/async.md`。M1 の範囲だけを整合させ、M1 の外は
  `.ai/gaps.md` に向かう M を付けて行を足す
- 節は少なくとも: (1) 守るもの（写真・金額・予定などの個人のデータ）と脅威 (2) 個人情報の扱い（端末内の保存・暗号化・
  写真の保持と消去・ログに出さないもの） (3) 認証（M1 で要るかどうかと、その理由） (4) 権限（カメラ・写真・通知など
  端末の権限を求める時と断られたときの動き） (5) モデレーション（構想にあるか確かめ、なければ M1 の外とその理由）
  (6) セキュリティの判断を LLM や OCR の結果の裁量にしない決まり（ADR 0001 と合わせる）。関係する FR・NFR を番号で書く
- 重要な判断は 1 つに決定 1 つの ADR にする（ADR 0007・ADR 0008）
- 作るもの・直すもの: `security.md`・ADR 0007・ADR 0008・`db.md`・`async.md`・`api.md`・`architecture.md`・
  `open-questions.md`（RK-002・RK-009 の扱い）・`gaps.md`・`INDEX.md`・`requirements.md`（`[assumed]` の FR-038 の
  保存させない条件に上限を足す。`[explicit]` の FR-002 は構想のとおりにし、上限を書かない）・`scripts/check_security.sh` とそのテスト・`scripts/check.sh`
- 変えないもの: `brief.md`・`mvp.md`・`roadmap.md`・`triage.md`・`status.md`。`requirements.md` には NFR を足さない
  （`mvp.md` の「NFR-001〜NFR-018 は、すべて M1 で守る」と食い違わないよう、決めることは今の NFR-004〜NFR-008 の設計として書く）
- `app/` がまだないので、マニフェストの自動の点検とカメラの権限を断ったときの手の確かめは、段 1・段 2 に向けて
  `gaps.md` の G-024 に置く
- 新しい「要回答」は足さない（理由は `security.md` の「マスターに聞くこと」）

## 受け入れ確認

- `.ai/security.md` に 6 つの節がある: 「## 守るものと脅威」「## 個人情報の扱い」「## 認証」「## 権限」「## モデレーション」
  「## LLM と OCR の結果に任せない決まり」
- 6 つの節のそれぞれに、関係する FR か NFR の番号が 1 つ以上ある
- 「個人情報の扱い」に「### 写真の保持と消去」があり、作る・保つ・消すの条件が書かれている
- 「個人情報の扱い」に、ログに出さないものの一覧と暗号化の扱い（ADR 0007）がある
- 「権限」に、カメラ・写真・カレンダー・通知のそれぞれについて、求める時機と断られたときの動きがある
- 「LLM と OCR の結果に任せない決まり」が ADR 0001 を指している
- `.ai/adr/0007-rely-on-os-encryption.md` と `.ai/adr/0008-exclude-data-from-os-backup.md` があり、状態の行は `採用` の
  1 行だけ、題は 40 字以内
- `open-questions.md` の RK-002・RK-009 の扱いが `security.md` の節を指し、「K-001 のあとに書く」が残っていない
- `db.md`・`async.md`・`api.md`・`architecture.md` が `security.md` の決定と食い違わない（CSV の数式の注入、一時ファイルを
  消すこと、`secure_delete`、OS のバックアップから外すこと、写真の選択で権限を求めないこと）
- 金額の上限（9,999,999,999 円）が `requirements.md` の FR-038、`db.md` の CHECK、`security.md` の
  「経路ごとの断る条件と流量の上限」で同じ値になっている。字数（利用先 100 字・メモ 1,000 字・定期項目の名前 100 字）と
  枚数（30 枚）を確かめる層が `api.md` のドメインの関数（「入力の確かめ」「取り込みの確かめ」）にあり、値が `security.md` と同じ
- M1 の外のものが `gaps.md` の G-021・G-022・G-023 にある
- 段 1 で `scripts/check.sh` に足すマニフェストの点検（権限の宣言・`INTERNET`/`ACCESS_NETWORK_STATE`・ATS・
  `allowBackup` と `dataExtractionRules`・`NSURLIsExcludedFromBackupKey`）と、段 2 のカメラの権限を断ったときの手の
  確かめが `gaps.md` の G-024（M1）にあり、`security.md` の「部品を足すときの確かめ方」・脅威の表・「権限」の確かめ方が
  G-024 を指している
- `open-questions.md` に新しい「要回答」がない
- `.ai/INDEX.md` に `` `.ai/security.md` ``・ADR 0007・ADR 0008・YOH-021 の行がある
- `sh scripts/check.sh` が通る（`scripts/check_security.sh` とそのテストを含む）
