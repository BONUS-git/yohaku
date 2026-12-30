# 地図

知りたいこと → 図 → 文書の節。毎回すべての文書を読み直さず、ここが指すところだけを読む。

## 知りたいこと

| 知りたいこと | 図 | 文書の節 |
|---|---|---|
| 構想の原文 | なし | `.ai/brief.md` |
| 何を作るか（FR・NFR） | なし | `.ai/requirements.md` の「機能要件」「非機能要件」 |
| 構想の見出しと FR の対応 | なし | `.ai/brief-map.md` |
| M1（MVP）の範囲と完了の目安 | `.ai/diagrams/roadmap.md` | `.ai/mvp.md` の「M1 に入れる FR」「M1 の完了の目安」 |
| 要件ごとの向かう M・仕様・受け入れ条件・前提 | なし | `.ai/allocation.md` |
| システムの構成と技術選定（部品・責務・データの流れ） | `.ai/diagrams/components.md` | `.ai/architecture.md`・`.ai/adr/0004-flutter-on-device-stack.md` |
| 保存の形（表）とデータのライフサイクル（作る・保つ・消す）・保存の形式の版と移す処理 | `.ai/diagrams/er.md`・`.ai/diagrams/occurrence-states.md` | `.ai/db.md`・`.ai/adr/0006-store-saved-occurrences-as-entries.md`・`.ai/adr/0017-drift-without-codegen.md`・`.ai/adr/0018-host-tests-use-system-sqlite.md` |
| 処理ごとの起動の条件・冪等性・やり直しと、行わない処理（定時の処理・夜間のバッチ・モデレーション） | `.ai/diagrams/capture-sequence.md`・`.ai/diagrams/occurrence-states.md` | `.ai/async.md` |
| アプリの中の層の境目・差し替え口・操作の一覧・M2 の FR の層と操作 | `.ai/diagrams/capture-sequence.md` | `.ai/api.md` |
| 守るもの・個人情報・認証・権限・モデレーション・OCR の結果に任せない決まり | なし | `.ai/security.md`・`.ai/adr/0007-rely-on-os-encryption.md`・`.ai/adr/0008-exclude-data-from-os-backup.md`・`.ai/adr/0011-require-password-for-backup.md` |
| 利用者と外の登場人物（カメラ・端末のカレンダー）から見た M1 の使い方（ユースケース） | `.ai/diagrams/usecase.md` | `.ai/features.md`・`.ai/requirements.md` の「機能要件」 |
| 機能の一覧と優先順位（F-NN と受け持つ FR・M1 の段ごとの機能） | `.ai/diagrams/roadmap.md` | `.ai/features.md` |
| M1 の実装の順番（段・依存・受け入れ条件。段 1 の子 7 枚の順も） | `.ai/diagrams/roadmap.md` | `.ai/roadmap.md` の「M1 — MVP」の「実装の段」と、段 1 の「段 1 の子チケット」の表 |
| 段階ごとの FR・依存・受け入れ条件 | `.ai/diagrams/roadmap.md` | `.ai/roadmap.md` の「M ごとの FR」と各 M の節 |
| M1 の外に持ち越すもの・未確定のもの | `.ai/diagrams/roadmap.md` | `.ai/gaps.md` |
| 段階ごとの残りの仕分け（今決める K-NNN・チケットのある open の文書のチケット） | なし | `.ai/triage.md`（冒頭の決まり）・`.ai/roadmap.md` の M1 の「依存」の「着手の前に済ませるチケット」 |
| 失敗と再発防止 | なし | `.ai/retros.md` |
| マスターに聞いたこと・決まったこと・リスク・矛盾 | なし | `.ai/open-questions.md`（リスクは「リスクの一覧」、矛盾は「矛盾の一覧」） |
| 開発・検証環境（SDK と版の固定・OCR の呼び方・単体と結合と端末の確かめ方・IaC の有無・秘密の値の置き場所・マスターが用意するもの） | なし | `.ai/environment.md`（§1〜§5・マスターが用意するもの） |
| 公開の準備の状態（ストアの登録・署名・識別子・掲載情報・審査・ビルドの環境。確かめた M） | なし | `.ai/deploy/readiness.md`（§1 の表と §2）・`.ai/architecture.md`（「ライセンスの表示」）・`.ai/security.md`（「ストアの審査の申告」） |
| テスト項目（TC）と OCR の精度・NFR-009 の時間の計測のやり方 | なし | `.ai/tests/test-plan.md`（OCR は「OCR の精度の計測」、時間は「NFR-009 の時間の計測」）・`.ai/adr/0005-measure-ocr-with-synthetic-images.md` |
| 設計判断 | なし | `.ai/adr/README.md`・`.ai/adr/0001-no-save-without-amount.md`・`.ai/adr/0002-materialize-past-occurrences.md`・`.ai/adr/0003-materialize-occurrences-through-today.md`・`.ai/adr/0004-flutter-on-device-stack.md`・`.ai/adr/0005-measure-ocr-with-synthetic-images.md`・`.ai/adr/0006-store-saved-occurrences-as-entries.md`・`.ai/adr/0007-rely-on-os-encryption.md`・`.ai/adr/0008-exclude-data-from-os-backup.md`・`.ai/adr/0009-ocr-tools-in-python-stdlib.md`・`.ai/adr/0010-provision-flutter-sdk-in-worktree.md`・`.ai/adr/0011-require-password-for-backup.md`・`.ai/adr/0017-drift-without-codegen.md`・`.ai/adr/0018-host-tests-use-system-sqlite.md` |
| 秘書の段階の評価と指摘 | なし | `.ai/reviews/`（評価ごとのファイルは「文書と図の一覧」の `.ai/reviews/` の行） |
| 画面のデザインの案（モック・意図・情報の優先順位・配色と 4 色の役目・コントラスト） | なし | `.ai/design/notes.md`・`.ai/design/mock/index.html`（案 A「灰の地」の入口） |
| M1 の設計の文書と図を互いに照らしたレビュー（指摘とチケット） | なし | `.ai/reviews/0009-m1-design-docs-review.md` |
| M1 のセキュリティの見直し（守りと TC・受け持つチケットの表・指摘） | なし | `.ai/reviews/0010-m1-security-review.md` |
| 進捗 | なし | `.ai/status.md`（秘書が書く） |
| `.ai/` の文書の役目 | なし | `.ai/README.md` |

## 文書と図の一覧

- `.ai/INDEX.md` — この地図
- `.ai/README.md` — `.ai/` の文書の役目
- `.ai/brief.md` — マスターの構想の原文（変えない）
- `.ai/brief-map.md` — 構想の見出しと FR の対応（NFR は理由の列）
- `.ai/requirements.md` — プロダクト要求仕様書
- `.ai/mvp.md` — MVP（M1）の定義
- `.ai/architecture.md` — システムアーキテクチャと技術選定
- `.ai/db.md` — DB 設計方針（表とデータのライフサイクル）
- `.ai/async.md` — 非同期処理の設計（処理ごとの起動の条件・冪等性・やり直しと、行わない処理）
- `.ai/api.md` — API 設計方針（アプリの中の層の境目と差し替え口）
- `.ai/features.md` — 機能一覧と優先順位・画面との対応（7 画面のモックと F・FR・`.ai/api.md` の節・タブの開く所）
- `.ai/security.md` — セキュリティ設計（守るもの・個人情報・認証・権限・モデレーション・OCR の結果に任せない決まり）
- `.ai/environment.md` — 開発・検証環境の構築計画（スタック・検証環境・IaC の設計・しないこと・秘密の値と設定・マスターが用意するもの）
- `.ai/roadmap.md` — 開発ロードマップ
- `.ai/gaps.md` — 持ち越し
- `.ai/triage.md` — 仕分け（段階ごとの残り。open の文書のチケットも数える）
- `.ai/retros.md` — 失敗の記録（問題・根本原因・気づけなかった理由・再発防止）
- `.ai/open-questions.md` — 未確定事項・リスク・矛盾
- `.ai/status.md` — 進捗の写し（秘書が書く）
- `.ai/deploy/readiness.md` — デプロイの準備書（確かめた M・準備の項目の表・両 OS で公開できる状態までの手順。公開とデプロイはしない）
- `.ai/diagrams/roadmap.md` — 図: 開発ロードマップ
- `.ai/diagrams/usecase.md` — 図: ユースケース（利用者・カメラ・端末のカレンダーと F-01〜F-09）
- `.ai/diagrams/components.md` — 図: コンポーネント（端末・部品・主な技術・差し替え口）
- `.ai/diagrams/capture-sequence.md` — 図: 撮影から確認カード・保存・月表示までの順（シーケンス。`.ai/async.md` の ③・④・⑦・`.ai/api.md` の操作）
- `.ai/diagrams/er.md` — 図: 表（ER。`.ai/db.md` の 4 つの表）
- `.ai/diagrams/occurrence-states.md` — 図: エントリと定期項目の回の状態（状態遷移。`.ai/async.md` の「状態の切り替え」・①・②・ADR 0003）
- `.ai/diagrams/backup-sequence.md` — 図: バックアップの書き出しと読み込みの順（シーケンス。`.ai/async.md` の ⑨・⑩・`.ai/db.md` の「バックアップのファイル」・ADR 0014）
- `.ai/adr/README.md` — ADR の書き方
- `.ai/adr/0001-no-save-without-amount.md` — 金額のないエントリを保存しない
- `.ai/adr/0002-materialize-past-occurrences.md` — 定期項目の過去の回を変更・削除の前に保存する（状態は置き換え（→ 0003））
- `.ai/adr/0003-materialize-occurrences-through-today.md` — 定期項目の今日以前の回を変更・削除の前に保存する
- `.ai/adr/0004-flutter-on-device-stack.md` — Flutter と端末内の部品で両 OS のアプリを作る
- `.ai/adr/0005-measure-ocr-with-synthetic-images.md` — OCR の精度は作った画像を実機で計測する
- `.ai/adr/0006-store-saved-occurrences-as-entries.md` — 保存した定期項目の回をエントリの表に置く
- `.ai/adr/0007-rely-on-os-encryption.md` — 端末内のデータの暗号化は OS に任せる
- `.ai/adr/0008-exclude-data-from-os-backup.md` — 端末のデータを OS のバックアップから外す
- `.ai/adr/0009-ocr-tools-in-python-stdlib.md` — OCR の計測の道具と層 A を Python で書く
- `.ai/adr/0010-provision-flutter-sdk-in-worktree.md` — Flutter SDK は準備の台本がワークツリーの中に用意する（採用）
- `.ai/adr/0011-require-password-for-backup.md` — バックアップの書き出しはパスワードを必須にする
- `.ai/adr/0012-view-os-and-store-stats.md` — OS とストアが集める統計を見る
- `.ai/adr/0013-no-app-lock-or-switcher-cover.md` — アプリのロックと切り替え画面の覆いを入れない
- `.ai/adr/0014-chunked-aes-gcm-zip-backup.md` — バックアップは区切りごとに AES-GCM で封じた ZIP にする
- `.ai/adr/0015-android-device-tc-on-emulator-maestro.md` — Android の端末の TC は仮想端末の Maestro で動かす
- `.ai/adr/0016-flutter-home-in-worktree.md` — Flutter の設定と統計の置き場はワークツリーの中にする（採用）
- `.ai/adr/0017-drift-without-codegen.md` — drift はコード生成なしの SQL で使う（採用）
- `.ai/adr/0018-host-tests-use-system-sqlite.md` — ホストのテストは OS の SQLite を使う（採用）
- `e2e/` — 仮想端末で動かす Maestro の流れ（TC-053・TC-055・TC-079・TC-085。`scripts/dates.js` が日のマスの目印を作る。点検は `scripts/checks/e2e_flows.py`・TC-125）
- `.ai/tests/test-plan.md` — テスト項目書（段 1〜段 5 の FR と G-024 の守りの受け入れ確認・部品の TC・OCR の精度の計測）
- `.ai/design/notes.md` — 画面のデザイン（案 A「灰の地」）の意図・情報の優先順位・守ること・デザインの決まり（マスターのモックへの指示）・配色と 4 色の役目・コントラスト・文字・余白・レスポンシブ・出典
- `.ai/design/mock/index.html` — モック: 案 A「灰の地」の入口と 4 色の役目
- `.ai/design/mock/a-paper-gray/style.css` — モック 案 A「紙の余白」「灰の地」: 見た目
- `.ai/design/mock/a-paper-gray/index.html` — モック 案 A 灰の地: 月表示と月のサマリー（トップ）
- `.ai/design/mock/a-paper-gray/day.html` — モック 案 A 灰の地: 日の詳細
- `.ai/design/mock/a-paper-gray/capture.html` — モック 案 A 灰の地: 画像取り込みの確認カード
- `.ai/design/mock/a-paper-gray/entry.html` — モック 案 A 灰の地: 手入力
- `.ai/design/mock/a-paper-gray/recurring.html` — モック 案 A 灰の地: 定期項目の一覧と回の履歴
- `.ai/design/mock/a-paper-gray/recurring-new.html` — モック 案 A 灰の地: 定期項目を足す・終える・消す
- `.ai/design/mock/a-paper-gray/settings.html` — モック 案 A 灰の地: 設定
- `.ai/tickets/PRO-003-mvp-draft.md` — MVP の定義案
- `.ai/tickets/YOH-001-requirements.md` — プロダクト要求仕様書
- `.ai/tickets/YOH-002-oq-001-decision.md` — OQ-001 の答えの反映
- `.ai/tickets/YOH-004-oq-002-004-decision.md` — OQ-002〜OQ-004 の答えの反映
- `.ai/tickets/YOH-005-holiday-adjustment-review.md` — 土日祝の支払い日の調整の検討（M1 の外。G-004 へ持ち越し）
- `.ai/tickets/YOH-006-monetization-review.md` — 課金と広告の検討（M1 の外。G-005 へ持ち越し）
- `.ai/tickets/YOH-007-roadmap.md` — 開発ロードマップ
- `.ai/tickets/YOH-008-brief-map-format.md` — R-001 brief-map の書き方の直し
- `.ai/tickets/YOH-009-tech-stack-decision.md` — R-002 G-001・G-002 のチケットを切る（→ YOH-014・YOH-015）
- `.ai/tickets/YOH-010-template-history-conflict.md` — R-003 テンプレートの変更と過去の回の矛盾
- `.ai/tickets/YOH-011-m1-order.md` — R-004 M1 の中の順番
- `.ai/tickets/YOH-012-risk-list.md` — R-005 リスクと矛盾の一覧
- `.ai/tickets/YOH-013-diagram-metadata.md` — R-006 図のメタデータの書き方
- `.ai/tickets/YOH-014-tech-stack.md` — G-001 技術スタックを決める（→ ADR 0004）
- `.ai/tickets/YOH-015-ocr-accuracy-measurement.md` — G-002 OCR の精度を計測するやり方を決める（→ ADR 0005・`.ai/tests/test-plan.md`）
- `.ai/tickets/YOH-016-design-docs-for-m1-frs.md` — R-011 M1 の FR を受け持つ db・async・api を書く（→ `.ai/db.md`・`.ai/async.md`・`.ai/api.md`・ADR 0006）
- `.ai/tickets/YOH-017-reconcile-deferred-conflicts.md` — R-012 先送りした食い違いのそろえ直し
- `.ai/tickets/YOH-018-ocr-measurement-harness.md` — OCR の精度の計測の道具・一覧・集計を作る（TC-002・TC-003・TC-090）
- `.ai/tickets/YOH-073-g039-ocr-reader-images-device.md` — OCR の読み取りの確かめと画像と実機の計測を作る親（子は YOH-077・YOH-088・YOH-114・YOH-124・YOH-079・YOH-151）
- `.ai/tickets/YOH-077-g039-ocr-reader-layer-a-test.md` — OCR の層 A の入力と、その点検を作る（TC-092）
- `.ai/tickets/YOH-088-g039-ocr-reader-layer-a-flutter-test.md` — OCR の読み取りの層 A の flutter test を作る（TC-001）
- `.ai/tickets/YOH-114-g039-render-ocr-sample-images.md` — OCR の計測の画像 60 枚を開発機で描いて渡す（担当: マスター）
- `.ai/tickets/YOH-078-g039-ocr-sample-images.md` — OCR の計測の画像 60 枚を置く（取り下げ。後継は YOH-124）
- `.ai/tickets/YOH-079-g039-ocr-device-measurement.md` — OCR の精度の計測の integration_test と手順を作る（YOH-073 の子）
- `.ai/tickets/YOH-151-g039-ocr-accuracy-device-run.md` — OCR の精度と時間を両 OS の実機で測って記録する（担当: マスター。TC-004・TC-005）
- `.ai/tickets/YOH-019-nfr-009-timing.md` — NFR-009 の時間のログの形・記録の形・集計を作る（TC-091）
- `.ai/tickets/YOH-074-g040-nfr-009-device-timing.md` — G-040 撮影から確認カードまでの時間の計測用のビルドと手順を作る（NFR-009）
- `.ai/tickets/YOH-152-g040-nfr-009-device-run.md` — G-040 撮影から確認カードまでの時間を両 OS の実機で測って記録する（担当: マスター。TC-006・NFR-009）
- `.ai/tickets/YOH-020-features.md` — 機能一覧と優先順位を書く（→ `.ai/features.md`。K-003・G-014）
- `.ai/tickets/YOH-021-security.md` — セキュリティ設計を書く（→ `.ai/security.md`・ADR 0007・ADR 0008。K-004）
- `.ai/tickets/YOH-022-environment.md` — 開発・検証環境の構築計画を書く（→ `.ai/environment.md`。K-005・G-020）
- `.ai/tickets/YOH-023-db-lifecycle.md` — DB 設計のデータのライフサイクルを書く（→ `.ai/db.md` の「データのライフサイクル」）
- `.ai/tickets/YOH-024-async-idempotency.md` — 非同期処理の冪等性とやり直しを書く（→ `.ai/async.md` の処理ごとの節・G-027・G-028）
- `.ai/tickets/YOH-025-unblock-k006-k007.md` — R-014 K-006・K-007 を子チケット（YOH-028〜YOH-039）にして動かす（K-008・K-009 も同じ変更）
- `.ai/tickets/YOH-026-environment-master-provides.md` — R-015 `.ai/environment.md` に「マスターが用意するもの」の表と点検を足す
- `.ai/tickets/YOH-027-stage1-fr-test-cases.md` — R-016 段 1 の FR と G-012 の TC を `.ai/tests/test-plan.md` に書き、受け持つ番号を書き入れる（G-030）
- `.ai/tickets/YOH-028-align-g014-provisional-refs.md` — G-014 を決定として指す CF-004・CF-006・CF-008 を暫定にそろえる（→ `.ai/open-questions.md`・`.ai/gaps.md` の G-014。YOH-025 の題に G-014 の子）
- `.ai/tickets/YOH-029-stage2-and-g024-test-cases.md` — G-029 段 2 の FR とカメラの権限の守りの TC-032〜TC-045 を書く（K-008。YOH-025 の子）
- `.ai/tickets/YOH-030-stage3-4-fr-test-cases.md` — 段 3・段 4 の FR の TC を書く（TC-046〜TC-079。YOH-025 の子）
- `.ai/tickets/YOH-031-mvp-reference-fixes.md` — G-019 `.ai/mvp.md` の範囲を変えない参照の直し 2 つ（K-006。YOH-025 の子。M2。`.ai/mvp.md` の直しだけの変更で出した。done）
- `.ai/tickets/YOH-032-g012-tc-owner-check.md` — G-012 境目の TC と受け持つ実装のチケットのそろいの点検（K-007。YOH-025 の子）
- `.ai/tickets/YOH-033-stage1-implementation.md` — G-025 段 1 エントリ・月表示・手入力の実装の親（YOH-025 の子。子は YOH-080〜YOH-086。K-011・G-041）
- `.ai/tickets/YOH-034-stage2-implementation.md` — G-020 段 2 画像取り込みの実装（YOH-025 の子）
- `.ai/tickets/YOH-035-security-guard-checks.md` — G-024 両 OS でカメラの権限を断ったときを手で確かめる（YOH-025 の子。(a) の自動の点検は YOH-080）
- `.ai/tickets/YOH-036-stage3-implementation.md` — 段 3 カレンダーの予定の実装（YOH-025 の子）
- `.ai/tickets/YOH-037-stage4-implementation.md` — 段 4 定期項目と単発の予定の実装（YOH-025 の子）
- `.ai/tickets/YOH-038-stage5-fr-test-cases.md` — 段 5 の FR（FR-036）と CSV の守りの TC を書く（YOH-025 の子）
- `.ai/tickets/YOH-039-stage5-implementation.md` — 段 5 書き出しと通しの確認の実装（YOH-025 の子）
- `.ai/tickets/YOH-040-g030-tc-owner-check.md` — G-030 段 1〜段 4 の TC と受け持つ実装のチケットのそろいの点検（K-009）
- `.ai/tickets/YOH-041-stage3-5-fr-test-cases-gap.md` — R-017 段 3〜段 5 の FR の TC（YOH-030・YOH-038）を済ませ、受け持つ TC の番号をそろえる
- `.ai/tickets/YOH-042-align-environment-provides-table.md` — G-031 `.ai/environment.md` の「マスターが用意するもの」の表を今の状態にそろえる（待つチケットを YOH-033 に・場所をジョブか CI に）
- `.ai/tickets/YOH-043-count-open-doc-tickets-in-triage.md` — R-019 仕分けが open の文書のチケットを残りに数えない（→ `.ai/triage.md` の冒頭の決まり・`.ai/roadmap.md` の M1 の「依存」・`.ai/retros.md`）
- `.ai/tickets/YOH-044-decide-g014-provisional-defaults.md` — G-014 仮の既定の 3 つ（M1 の依存・M2・M3 の受け入れ条件・`.ai/db.md` の説明が指す ADR）を見直して決定にする
- `.ai/tickets/YOH-045-design-refs-for-m1-implementation.md` — G-033 M1 の実装が確かめたモックとデザインの決まりを指す
- `.ai/tickets/YOH-046-widen-yoh045-to-features-api.md` — R-021 確かめたモックと features・api を照らしていない（→ YOH-045 の範囲を広げる）
- `.ai/tickets/YOH-047-order-yoh044-045-in-roadmap.md` — R-022 roadmap の順に YOH-044・045 がなく前後も決まらない
- `.ai/tickets/YOH-048-break-doc-ticket-dependency-cycle.md` — YOH-044・YOH-045 と段の実装のチケットの依存の輪を解く（→ YOH-044・YOH-045 の「依存」・`.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の表・`.ai/gaps.md` の G-014・G-033・`.ai/retros.md`）
- `.ai/tickets/YOH-049-requirements-source-tags.md` — requirements.md の各要求に出どころの区別をそろえる（→ `.ai/requirements.md` の区分の列。付け直しは 0 件）
- `.ai/tickets/YOH-050-unblock-doc-order-from-yoh031.md` — G-035 着手の前の順と前に要るものから YOH-031 を外す（K-010。→ `.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の定義・表・表の下の YOH-044・YOH-045・YOH-031（M2）・YOH-033 の依存・YOH-044・YOH-045 の依存・YOH-031・YOH-025 の出し方・`.ai/gaps.md` の G-014・G-019・G-033・G-035・G-036（`.ai/triage.md` の冒頭の決まりの直し。次の仕分けのジョブ）・YOH-045 の done の実装のチケットの扱い・CF-005・CF-007・`.ai/diagrams/roadmap.md`・`.ai/retros.md`）
- `.ai/tickets/YOH-051-drop-yoh044-from-yoh050-deps.md` — YOH-050 の前に要るものから YOH-044 を外す（→ YOH-050 の依存・`.ai/roadmap.md` の M1 の表の下の表の外のチケット・`.ai/gaps.md` の G-035）
- `.ai/tickets/YOH-052-adr-device-parts-tech.md` — 条件 4 端末・部品の構成・主な技術を ADR 0004 の決定の節にそろえる（→ ADR 0004 の「決定」）
- `.ai/tickets/YOH-053-usecase-and-component-diagrams.md` — R-024 ユースケース図がなく、構成図が別にない（→ `.ai/diagrams/usecase.md`・`.ai/diagrams/components.md`）
- `.ai/tickets/YOH-054-m1-sequence-er-state-diagrams.md` — R-025 M1 の範囲の図が構成図の流用だけ（→ `.ai/diagrams/capture-sequence.md`・`.ai/diagrams/er.md`・`.ai/diagrams/occurrence-states.md`・地図の db・async・api の行）
- `.ai/tickets/YOH-055-decide-first-triage-k.md` — G-036 K-010 着手の前に済ませるチケットを表の行だけにする（決定の確かめ。→ `.ai/gaps.md` の G-035・G-036・`.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」・`.ai/triage.md` の冒頭）
- `.ai/tickets/YOH-056-decide-next-triage-k.md` — G-035 K-010 最新の仕分けの今決めるが反映済みであることを確かめる（決定の確かめ。→ `.ai/triage.md` の仕分け 14〜16・`.ai/gaps.md` の G-035・G-036）
- `.ai/tickets/YOH-057-index-map-complete.md` — 地図 INDEX.md に .ai/ のすべての文書と図を決まった書き方で載せる（→ `.ai/INDEX.md`）
- `.ai/tickets/YOH-058-m1-design-docs-review.md` — R-028 M1 の設計の文書と新しい図を読むレビューを書く（→ `.ai/reviews/0009-m1-design-docs-review.md`）
- `.ai/tickets/YOH-059-r031-capture-sequence-image-write.md` — R-031 取り込みの図の画像の書き込みと順を api.md・async.md にそろえる（R-045 を含む）
- `.ai/tickets/YOH-060-r032-unreadable-image-and-resize.md` — R-032 読めない画像の保存の可否と縮める処理の受け持ちをそろえる（R-046 を含む）
- `.ai/tickets/YOH-061-r033-occurrence-states-gaps.md` — R-033 状態遷移図に日付の編集・実績になる遷移・枠の条件を足す
- `.ai/tickets/YOH-062-r034-components-images.md` — R-034 構成図に画像のファイルと差し替え口を足す（R-047 を含む）
- `.ai/tickets/YOH-063-r035-diagram-header-lines.md` — R-035 図の冒頭の FR・ADR の行を直す（R-043・R-044 を含む）
- `.ai/tickets/YOH-064-r036-screen-map-fr.md` — R-036 「画面との対応」の FR の落としを直す
- `.ai/tickets/YOH-065-r037-tap-target-rule.md` — R-037 notes.md の 44px の決まりとモックの小ボタンをそろえる
- `.ai/tickets/YOH-066-r038-nfr010-test-case.md` — R-038 NFR-010 の TC を足す
- `.ai/tickets/YOH-067-r039-stage2-dependency.md` — R-039 段 2 の依存に計測のチケットを書く（R-048 を含む）
- `.ai/tickets/YOH-068-r040-deploy-readiness.md` — R-040 `deploy/readiness.md` を書く
- `.ai/tickets/YOH-069-r041-security-manual-test-cases.md` — R-041 security.md の「手」の守りの TC を足す
- `.ai/tickets/YOH-070-r042-review-tickets-in-prereq-table.md` — R-042 このレビューの指摘のチケットを着手の前に済ませるチケットの表に入れる
- `.ai/tickets/YOH-071-r029-one-ticket-per-merge.md` — R-029 YOH-045 が YOH-053 のマージに相乗りした（→ `.ai/reviews/0009-m1-design-docs-review.md` の「YOH-045 の受け入れ確認」・`.ai/retros.md`）
- `.ai/tickets/YOH-072-r030-usecase-user-to-f05.md` — G-038 R-030 ユースケース図に利用者から F-05 への線を足す（→ `.ai/diagrams/usecase.md`）
- `.ai/tickets/YOH-075-prepare-pub-cache-in-worktree.md` — 段 1 の準備: prepare.sh で Flutter の依存の置き場（`PUB_CACHE`）をワークツリーの中の `.pub-cache/` にする（後に続くのは YOH-080）（TC-093）
- `.ai/tickets/YOH-076-retros-m1-build-failures.md` — M1 の実装で失敗した変更の振り返りを retros.md に書く（→ `.ai/retros.md`）
- `.ai/tickets/YOH-080-g025-stage1-skeleton.md` — G-025 段 1 の骨組みと準備・点検（YOH-033 の子。G-024 の (a)・TC-042・TC-043・TC-128〜TC-132。画面は作らない）
- `.ai/tickets/YOH-081-stage1-entry-repository.md` — 段 1 エントリの保存（YOH-033 の子。画面は作らない）
- `.ai/tickets/YOH-082-stage1-month-view.md` — 段 1 月表示と月のサマリー（YOH-033 の子）
- `.ai/tickets/YOH-083-stage1-entry-screen.md` — 段 1 手入力の画面（YOH-033 の子）
- `.ai/tickets/YOH-084-stage1-day-detail.md` — 段 1 日の詳細の一覧と編集・削除・追加（YOH-033 の子）
- `.ai/tickets/YOH-085-stage1-settings-week-start.md` — 段 1 設定の週の始まり（YOH-033 の子）
- `.ai/tickets/YOH-086-stage1-device-check.md` — 段 1 を両 OS の実機で確かめる（YOH-033 の子。流れの 1 と 6・NFR-010・OS のバックアップから外す守り・TC-086・TC-099）
- `.ai/tickets/YOH-087-break-yoh075-yoh033-cycle.md` — YOH-075 の依存の書き方を直し、YOH-033 との依存の輪を解く
- `.ai/tickets/YOH-089-g041-stage1-split-bookkeeping.md` — G-041 段 1 の子への分けと TC の付け直しの帳簿（K-012。実装はしない）
- `.ai/tickets/YOH-090-m1-security-review.md` — M1 のセキュリティの見直し（security.md の守りを TC と受け持つチケットに照らす。→ `.ai/reviews/0010-m1-security-review.md`）
- `.ai/tickets/YOH-091-break-yoh075-yoh080-cycle.md` — YOH-075 と YOH-080 の依存の輪を解く（決定）
- `.ai/tickets/YOH-092-r049-secure-delete-test-cases.md` — R-049 secure_delete と wal_checkpoint の TC を足す（→ `.ai/reviews/0010-m1-security-review.md`）
- `.ai/tickets/YOH-093-r050-picker-cache-test-case.md` — R-050 選ぶ部品のキャッシュの写しを消す TC を足す（→ `.ai/reviews/0010-m1-security-review.md`）
- `.ai/tickets/YOH-094-r051-edit-path-limit-test-cases.md` — R-051 編集と予定の金額の保存の断る条件の TC を足す（→ `.ai/reviews/0010-m1-security-review.md`）
- `.ai/tickets/YOH-095-r052-backup-exclusion-manual-test-case.md` — R-052 バックアップから外す守りの手の TC を足す（→ `.ai/reviews/0010-m1-security-review.md`）
- `.ai/tickets/YOH-096-r054-tc-tickets-before-implementation.md` — R-054 TC 追加のチケットを実装の前に要るものに入れる（→ `.ai/reviews/0011-phase-evaluation-2026-12-17.md`）
- `.ai/tickets/YOH-097-r055-stage1-implementation-order.md` — R-055 段 1 の表の順の間に表の外の変更を入れない（→ `.ai/reviews/0011-phase-evaluation-2026-12-17.md`）
- `.ai/tickets/YOH-098-r056-verify-job-toolchain.md` — R-056 ジョブの環境の道具を確かめて environment.md に書く（→ `.ai/reviews/0011-phase-evaluation-2026-12-17.md`）
- `.ai/tickets/YOH-099-g045-dependency-section-ticket-numbers.md` — G-045 依存の輪の再発を retros に残す（→ `.ai/reviews/0011-phase-evaluation-2026-12-17.md`）
- `.ai/tickets/YOH-101-g045-ticket-deps-rewrite-and-check.md` — G-045 open のチケットの依存の節を書き分けて点検を足す（→ `.ai/reviews/0011-phase-evaluation-2026-12-17.md`）
- `.ai/tickets/YOH-100-g047-readiness-verified-m.md` — G-047 準備書に「確かめた M」の行を足す（→ `.ai/reviews/0011-phase-evaluation-2026-12-17.md`）
- `.ai/tickets/YOH-102-g048-store-readiness-three-items.md` — G-048 準備書で未確認の 3 行の受け持ちを置く（→ `.ai/deploy/readiness.md`）
- `.ai/tickets/YOH-103-g048-license-display.md` — G-048 使う部品のライセンスの表示を作る（→ `.ai/architecture.md` の「ライセンスの表示」）
- `.ai/tickets/YOH-104-g048-ios-privacy-manifest.md` — G-048 iOS のプライバシーマニフェストを置く（→ `.ai/security.md` の「ストアの審査の申告」。TC-102）
- `.ai/tickets/YOH-153-tc103-privacy-report-master.md` — TC-103 Xcode の Privacy Report を見て記録する（担当: マスター。YOH-104 の子）
- `.ai/tickets/YOH-154-tc110-same-day-publication-master.md` — TC-110 両 OS を同じ日に公開して記録する（担当: マスター。YOH-160 が done のあと）
- `.ai/tickets/YOH-105-g048-export-compliance.md` — G-048 暗号の輸出の申告の設定を置く（→ `.ai/security.md` の「ストアの審査の申告」）
- `.ai/tickets/YOH-106-yoh080-prepare-flutter-sdk.md` — YOH-080 の前提: prepare.sh が Flutter の SDK を決まった版で `.flutter-sdk/` に用意する（G-044・TC-105）
- `.ai/tickets/YOH-107-g044-confirm-flutter-sdk-in-job.md` — G-044 ジョブの中で `.flutter-sdk/` の Flutter SDK が動くと確かめて行を閉じる（→ `.ai/environment.md` の §2）
- `.ai/tickets/YOH-108-g050-ticket-assignee-lines.md` — G-050 open のチケットの `担当:` の行の抜けを直して行を閉じる（→ `.ai/triage.md`）
- `.ai/tickets/YOH-109-retros-failed-changes-1217.md` — 2026-12-17 に失敗した変更（YOH-078・YOH-080 の 2 回）の振り返りを retros.md に書く（→ `.ai/retros.md`）
- `.ai/tickets/YOH-110-r059-yoh080-wait-oq006.md` — R-059 YOH-080 の前に要るものに OQ-006 を足す（→ `.ai/reviews/0012-phase-evaluation-2026-12-18.md`）
- `.ai/tickets/YOH-111-r060-flutter-version-order.md` — R-060 `.flutter-version` を YOH-107 に移し、YOH-080 との前後を一方にする（→ `.ai/reviews/0012-phase-evaluation-2026-12-18.md`）
- `.ai/tickets/YOH-112-r061-master-task-tickets.md` — R-061 マスターの作業を `担当: マスター` のチケットに分ける（YOH-151〜YOH-154。→ `.ai/reviews/0012-phase-evaluation-2026-12-18.md`）
- `.ai/tickets/YOH-113-g051-sdk-provisioning-adr.md` — G-051 Flutter SDK の用意の仕方を ADR に書く（→ `.ai/reviews/0012-phase-evaluation-2026-12-18.md`）
- `.ai/tickets/YOH-115-r064-reopen-yoh078.md` — R-064 取り下げた YOH-078 の状態と依存を成果物に合わせる（→ `.ai/reviews/0014-phase-evaluation-2026-12-24.md`）
- `.ai/tickets/YOH-116-g052-close-prepare-permission.md` — G-052 ジョブで prepare.sh を許すかの答えを反映して行を閉じる（done）
- `.ai/tickets/YOH-117-g053-requirements-m1-four.md` — G-053 M1 の要件 4 件を受ける FR とテスト項目を起こす（done）
- `.ai/tickets/YOH-118-g053-req003-undecided-items.md` — G-053 REQ-003 未決定事項を確定仕様にしない（土日祝の調整は作らない）（done）
- `.ai/tickets/YOH-119-g053-req020-no-heavy-integration.md` — G-053 REQ-020 重い連携に手を広げない（done）
- `.ai/tickets/YOH-120-g053-req022-no-extra-features.md` — G-053 REQ-022 シンプルさを損なう機能は追加しない（done）
- `.ai/tickets/YOH-121-g053-req091-amount-required.md` — G-053 REQ-091 金額が読めない場合も保存できる（作らない）（done）
- `.ai/tickets/YOH-122-oq-flutter-sdk-job-env.md` — 段 1 の前提: ジョブの環境で Flutter SDK が動かないことを要回答にする（→ `.ai/open-questions.md` の OQ-008）（done）
- `.ai/tickets/YOH-123-g044-confirm-flutter-sdk-after-oq008.md` — G-044 OQ-008 の答えに沿って、ジョブの中で Flutter SDK が動くと確かめて行を閉じる（→ `.ai/environment.md` の §2・`.ai/open-questions.md` の OQ-008）
- `.ai/tickets/YOH-124-g039-place-ocr-sample-images.md` — G-039 OCR の計測の画像 60 枚を、渡された出力から置く（取り下げた YOH-078 の後継）
- `.ai/tickets/YOH-125-r066-hold-m2-until-m1-built.md` — R-066 M1 が未実装のまま今の M が M2 に進んだ（→ `.ai/reviews/0015-phase-evaluation-2026-12-25.md`）
- `.ai/tickets/YOH-126-r067-m2-frs-roadmap-tcs.md` — R-067 M2 の FR がなく、範囲・TC・図が空（→ `.ai/reviews/0015-phase-evaluation-2026-12-25.md`）
- `.ai/tickets/YOH-127-m2-roadmap-fr-line.md` — M2 の FR の一覧を roadmap に固定の書き方で置く（→ `.ai/roadmap.md`・`.ai/requirements.md` の FR-039〜FR-043・`.ai/tests/test-plan.md` の TC-109〜TC-115）
- `.ai/tickets/YOH-128-m2-tc-109-115-implementation.md` — M2 の TC のうちアプリを使わない TC-113・TC-114 を受け持つ実装のチケット（→ `.ai/roadmap.md` の受け持つ TC の表・`app/tool/ocr_samples/external.py`）
- `.ai/tickets/YOH-155-g061-m2-app-tcs.md` — G-061 M2 のアプリと公開の準備の TC（TC-109・TC-111・TC-112・TC-115）の行と受け持つチケットの番号をそろえる。テストは子の YOH-160〜YOH-162（→ `.ai/roadmap.md` の受け持つ TC の表）
- `.ai/tickets/YOH-156-g063-month-view-text-scale-test.md` — G-063 月表示の文字の大きさの widget テスト（TC-116）を作る
- `.ai/tickets/YOH-157-fr044-backup-export.md` — FR-044 バックアップの書き出し（暗号・ファイルの形。TC-117・TC-121）を作る
- `.ai/tickets/YOH-158-fr044-backup-import.md` — FR-044 バックアップの読み込み（断る条件・置き換え・古い版。TC-118〜TC-120）を作る
- `.ai/tickets/YOH-159-tc122-backup-cross-os-master.md` — TC-122 バックアップを両 OS の実機で書き出して読み込み、記録する（担当: マスター）
- `.ai/tickets/YOH-160-tc109-readiness-publication-check.md` — TC-109 公開の準備の点検を作る（YOH-155 の子）
- `.ai/tickets/YOH-161-tc111-tc115-no-holiday-shift.md` — TC-111・TC-115 土日祝で支払い日をずらさないテストを作る（YOH-155 の子）
- `.ai/tickets/YOH-162-tc112-app-name-constant.md` — TC-112 アプリ名の定数を作る（YOH-155 の子）
- `.ai/tickets/YOH-163-r071-master-flutter-path-ticket.md` — R-071 の指摘の対応（→ `.ai/reviews/0016-phase-evaluation-2026-12-26.md`）
- `.ai/tickets/YOH-164-g044-master-remove-homebrew-flutter-from-job-path.md` — G-044 ジョブの PATH から Homebrew の Flutter を外す（担当: マスター。OQ-008 → `.ai/environment.md` の「マスターが用意するもの」）
- `.ai/tickets/YOH-165-g066-info-plist-carry-over.md` — G-066 Flutter のプロジェクトを作るとき Info.plist の申告を残す
- `.ai/tickets/YOH-166-g067-mvp-app-name-row.md` — G-067 mvp.md の未確定の表をアプリ名の決定にそろえる
- `.ai/tickets/YOH-167-g064-stage1-reopen-tickets.md` — G-064 取り下げた段 1 のチケットを開き直して、作り直しの順を依存に書く（YOH-164 で済んだ）
- `.ai/tickets/YOH-168-g069-app-name-allocation-alignment-check.md` — G-069 アプリ名の要件と前提のそろえを確かめて行を閉じる
- `.ai/tickets/YOH-169-r075-yoh123-job-bash-scope.md` — R-075 ジョブの Bash の絞りで YOH-123 を満たせない（→ `.ai/reviews/0017-phase-evaluation-2026-12-29.md`）
- `.ai/tickets/YOH-170-r076-manual-tc-emulator-and-master-device.md` — R-076 手の TC を仮想端末とマスターの実機の確認のチケットに分ける（→ `.ai/reviews/0017-phase-evaluation-2026-12-29.md`）
- `.ai/tickets/YOH-171-readme-upkeep.md` — README を今に合わせる（M1）
- `.ai/tickets/YOH-172-stage3-device-check-master.md` — 段 3 カレンダーを実機と仮想端末で確かめて記録する（担当: マスター。TC-052〜TC-055）
- `.ai/tickets/YOH-173-stage4-device-check-master.md` — 段 4 定期項目と予定の流れを実機と仮想端末で確かめて記録する（担当: マスター。TC-078・TC-079・TC-123）
- `.ai/tickets/YOH-174-stage5-device-check-master.md` — 段 5 流れの通しと CSV を実機と仮想端末で確かめて記録する（担当: マスター。TC-084・TC-085・TC-124）
- `.ai/tickets/YOH-175-e2e-build-script.md` — 仮想端末の流れの準備の台本 `scripts/e2e-build.sh` を置く（TC-126）
- `.ai/tickets/YOH-176-merge-leftovers.md` — マージのときに残った指摘を直す
- `.ai/tickets/YOH-177-g070-yoh172-tc127-summary.md` — G-070 YOH-172 の範囲を TC-127 の行にそろえる
- `.ai/tickets/YOH-178-g071-schema-migration-test-base.md` — G-071 保存の形式を移すテストの土台を作る
- `.ai/tickets/YOH-179-g072-sqlite3-ios-privacy-manifest.md` — G-072 同梱の SQLite の iOS の申告を見直す
- `.ai/tickets/YOH-180-g073-entries-recurring-id-foreign-key.md` — G-073 entries.recurring_id に外部キーを付ける
- `.ai/tickets/YOH-181-ios-archive-privacy-warning-check-master.md` — iOS のアーカイブの審査の警告を見て記録する
- `.ai/tickets/YOH-182-g074-month-view-entry-points.md` — G-074 月表示の入口がそろったことを確かめる
- `.ai/tickets/YOH-183-g075-capture-button-prominence-tc.md` — G-075 「撮って記録」がいちばん目立つことを確かめる TC を足す
- `.ai/tickets/YOH-184-g076-week-start-requirement.md` — G-076 週の始まりの設定の要件（REQ-127）を FR と TC が受ける
- `.ai/tickets/YOH-185-merge-leftovers.md` — マージのときに残った指摘を直す
- `.ai/tickets/YOH-129-g003-app-name.md` — G-003 アプリ名・ブランドをマスターに聞いて決める
- `.ai/tickets/YOH-130-g006-device-migration-close.md` — G-006 機種変更時のデータ移行の行を閉じる
- `.ai/tickets/YOH-131-g013-ticket-header-check.md` — G-013 チケットの 3・4 行目（M・種類）を点検する
- `.ai/tickets/YOH-132-g015-status-mvp-copy-close.md` — G-015 status.md の MVP の確認の写しを確かめて行を閉じる
- `.ai/tickets/YOH-133-g016-real-receipt-samples-close.md` — G-016 実際のレシートでの計測の扱いを閉じる
- `.ai/tickets/YOH-134-g017-os-store-stats.md` — G-017 OS とストアが集める統計を見るかを決める
- `.ai/tickets/YOH-135-g018-store-developer-registration.md` — G-018 ストアの開発者の登録をマスターに聞いて決める
- `.ai/tickets/YOH-136-g021-app-lock.md` — G-021 アプリのロックと切り替え画面の覆いを決める
- `.ai/tickets/YOH-137-g022-os-backup-exclusion-review.md` — G-022 OS のバックアップから外す決定を見直す
- `.ai/tickets/YOH-138-g034-dark-mode-text-size.md` — G-034 ダークモードと文字の大きさの扱いを決める
- `.ai/tickets/YOH-139-g042-camera-rationale-tc.md` — G-042 カメラの権限の理由をその場で示す TC を足す
- `.ai/tickets/YOH-140-g043-db-amount-upper-check-tc.md` — G-043 DB の金額の上限の CHECK を確かめる TC を足す
- `.ai/tickets/YOH-141-g049-export-compliance-reading.md` — G-049 暗号の輸出の申告の読みをマスターに確かめる
- `.ai/tickets/YOH-142-g054-device-migration-file-import.md` — G-054 機種変更のファイルの読み込みを設計する
- `.ai/tickets/YOH-143-g056-roadmap-req151-close.md` — G-056 開発のロードマップの要件の行を閉じる
- `.ai/tickets/YOH-144-g057-req150-spec-alignment-close.md` — G-057 REQ-150 の仕様のそろえを確かめて行を閉じる
- `.ai/tickets/YOH-145-g003-app-name-after-answer.md` — G-003 アプリ名の答えに沿って行を閉じる
- `.ai/tickets/YOH-146-g018-store-registration-after-answer.md` — G-018 ストアの開発者の登録の答えに沿って行を閉じる
- `.ai/tickets/YOH-147-g049-export-compliance-after-answer.md` — G-049 暗号の輸出の申告の答えに沿って行を閉じる
- `.ai/tickets/YOH-148-g059-req055-holiday-alignment-check.md` — G-059 REQ-055 の土日祝の扱いのそろえを確かめる
- `.ai/tickets/YOH-149-g060-pre065-reference-fix.md` — G-060 なくなった PRE-065 を指す確かめと ADR の参照を直す
- `.ai/tickets/YOH-150-g058-retros-yoh078-second-occurrence.md` — G-058 retros に YOH-078 の 2 回目を足す
- `app/ios/Runner/Info.plist` — iOS の設定（`ITSAppUsesNonExemptEncryption` = false。YOH-105・TC-104）
- `scripts/checks/tc104_export_compliance.py` — TC-104 暗号の輸出の申告の点検（`scripts/check.sh` が動かす）
- `app/ios/Runner/PrivacyInfo.xcprivacy` — iOS のプライバシーマニフェスト（追跡なし・集めるデータなし・同梱の SQLite の FileTimestamp `C617.1`。YOH-104・YOH-179・TC-102）
- `scripts/checks/tc102_privacy_manifest.py` — TC-102 プライバシーマニフェストの点検（`scripts/check.sh` が動かす）
- `scripts/checks/tc102_sqlite3_file_timestamp.py` — TC-102 同梱の SQLite の FileTimestamp の申告の点検（YOH-179）
- `app/pubspec.yaml`・`app/lib/main.dart`・`app/lib/app_data_directory.dart` — Flutter のプロジェクトの骨組み（画面なし。ルートに `Semantics` の `identifier` `app-root`。データのディレクトリを作り iOS でバックアップから外す。YOH-080・TC-043・TC-132）
- `app/test/app_data_directory_test.dart`・`app/test/app_root_test.dart` — `flutter test --no-pub` で動くテスト（TC-043・TC-132）
- `app/lib/domain/`（`local_date.dart`・`entry.dart`・`entry_state.dart`・`entry_validation.dart`・`clock.dart`・`entry_repository.dart`）— エントリの型・状態の判定・入力の確かめ・差し替え口（純粋な Dart。YOH-081）
- `app/lib/data/`（`schema.dart`・`app_database.dart`・`drift_entry_repository.dart`）— 版 1 の DDL・DB を開く関数（WAL・`secure_delete`）・`EntryRepository` の drift の実装（ADR 0017・YOH-081）
- `app/lib/usecase/save_manual_entry.dart`・`app/lib/platform/system_clock.dart` — 「手入力で保存する」操作と端末の今日（YOH-081）
- `app/test/domain/entry_state_test.dart`・`app/test/domain/entry_validation_test.dart`・`app/test/data/entry_repository_test.dart`・`app/test/data/db_open_test.dart`・`app/test/db_location_test.dart`・`app/test/support/fake_clock.dart` — エントリの保存のテスト（TC-007〜TC-010・TC-012・TC-013・TC-016〜TC-018・TC-021・TC-022・TC-094・TC-133〜TC-135）
- `app/lib/domain/manual_entry_form.dart` — 手入力の欄の確かめ（既定の日付・曜日・日付の確かめ・欄ごとの理由。純粋な Dart。YOH-083・TC-139）
- `app/lib/ui/entry_screen.dart` — 手入力の画面（`entry.html`。`EditableText` で描く。保存は「手入力で保存する」操作だけ。YOH-083）。実装との違いは `design/notes.md` の「実装との違い（YOH-083）」
- `app/test/domain/manual_entry_form_test.dart`・`app/test/ui/entry_screen_test.dart`・`app/test/usecase/manual_entry_flow_test.dart` — 手入力の画面と確かめのテスト（TC-011・TC-019・TC-020・TC-139）
- `app/lib/usecase/show_day.dart`・`app/lib/usecase/edit_entry.dart`・`app/lib/usecase/delete_entry.dart` — 操作「日を出す」の読む部分と、エントリの編集・削除（削除は確定のあとに `wal_checkpoint`。YOH-084）。`EntryRepository` の `update`・`checkpointWal` も同じ変更
- `app/lib/ui/day_screen.dart`・`app/lib/ui/entry_row.dart` — 日の詳細（`day.html` の段 1 の部分）と一覧の 1 行。直す形は `entry_screen.dart`、今日の一覧は `month_screen.dart`（YOH-084）。実装との違いは `design/notes.md` の「実装との違い（YOH-084）」
- `app/test/usecase/day_detail_flow_test.dart`・`app/test/data/delete_checkpoint_test.dart`・`app/test/ui/day_screen_test.dart`・`app/test/support/app_harness.dart` — 日の詳細のテスト（TC-027・TC-095・TC-097・TC-140）
- `app/lib/domain/settings_repository.dart`・`app/lib/domain/week_start.dart`・`app/lib/data/drift_settings_repository.dart`・`app/lib/usecase/week_start_setting.dart` — 設定の保存先の差し替え口（鍵と値の決まり）・週の始まりの型・drift の実装（`settings` の表は `schema.dart`）・操作「週の始まりを選ぶ」（YOH-085・TC-024・TC-141）
- `app/lib/ui/settings_screen.dart`・`app/lib/ui/app_tabs.dart`・`app/lib/ui/app_shell.dart`・`app/lib/ui/app_screens.dart` — 設定の画面（`settings.html` の週の始まり）・下の操作の帯（`tab-month`・`tab-settings`）・月表示と設定の切り替え・画面と設定の項目の一覧（TC-108）。実装との違いは `design/notes.md` の「実装との違い（YOH-085）」
- `app/test/usecase/week_start_flow_test.dart`・`app/test/data/settings_repository_test.dart`・`app/test/ui/settings_screen_test.dart`・`app/test/fr_scope_test.dart`・`app/test/support/memory_settings_repository.dart`・`app/test/support/semantics_probe.dart` — 設定の週の始まり・帯・画面と項目の範囲のテスト（TC-024・TC-107・TC-108・TC-141）
- `app/android/app/src/main/AndroidManifest.xml`・`app/android/app/src/main/res/xml/data_extraction_rules.xml` — Android の権限（`READ_CALENDAR` だけ）とバックアップ・端末間の移行の除外（ADR 0008・TC-042）
- `app/ios/Runner/Runner.entitlements`・`app/ios/Runner/AppDelegate.swift` — iOS の空の entitlements と、バックアップから外す印を付ける Swift（ADR 0008・TC-043）
- `app/assets/ocr/models.sha256` — OCR のモデルの SHA-256 の一覧（今は行なし。YOH-034 が足す。TC-129）
- `scripts/flutter_junit.py` — `flutter test` の JSON の出力を JUnit XML に直す道具（TC-128）
- `scripts/junit_write.py` — `scripts/checks/` の点検が結果を JUnit XML（`test-results/`）に書く部品（TC-042・TC-043・TC-128〜TC-131）
- `scripts/checks/flutter_test.sh` — `flutter test --no-pub` を `check.sh` から動かす（SDK がなければ失敗。結果は `test-results/flutter-test.xml`）
- `scripts/checks/tc042_android_manifest.py` — TC-042 Android のリリース版のマニフェストの点検
- `scripts/checks/tc043_ios_plist.py` — TC-043 iOS の Info.plist・entitlements・バックアップの印の点検
- `scripts/checks/tc128_flutter_runner.py` — TC-128 `flutter test` の走らせ方の点検
- `scripts/checks/tc129_ocr_models.py` — TC-129 OCR のモデルの SHA-256 の点検
- `scripts/checks/tc130_no_signing_secrets.py` — TC-130 署名の鍵と `key.properties` がない点検
- `scripts/checks/tc131_prepare_flutter_home.sh` — TC-131 Flutter の設定と統計の置き場の点検
- `scripts/e2e-build.sh` — 仮想端末の流れの準備と実行の台本（APK を `build/e2e/app.apk` に作り、流れごとに入れ直して Maestro を動かす。YOH-175）
- `scripts/checks/e2e_build_test.sh` — TC-126 仮想端末の台本の点検（偽の adb・flutter・maestro）
- `.ai/reviews/` — 秘書の段階の評価の記録（秘書が書く。名前は NNNN-phase-evaluation-日付.md）とジョブの設計のレビュー（`.ai/reviews/0009-m1-design-docs-review.md`・`.ai/reviews/0010-m1-security-review.md`）: `.ai/reviews/0001-phase-evaluation-2026-12-03.md`・`.ai/reviews/0002-phase-evaluation-2026-12-04.md`・`.ai/reviews/0003-phase-evaluation-2026-12-05.md`・`.ai/reviews/0004-phase-evaluation-2026-12-06.md`・`.ai/reviews/0005-phase-evaluation-2026-12-07.md`・`.ai/reviews/0006-phase-evaluation-2026-12-14.md`・`.ai/reviews/0007-phase-evaluation-2026-12-15.md`・`.ai/reviews/0008-phase-evaluation-2026-12-16.md`・`.ai/reviews/0011-phase-evaluation-2026-12-17.md`・`.ai/reviews/0013-phase-evaluation-2026-12-22.md`・`.ai/reviews/0014-phase-evaluation-2026-12-24.md`・`.ai/reviews/0015-phase-evaluation-2026-12-25.md`・`.ai/reviews/0016-phase-evaluation-2026-12-26.md`・`.ai/reviews/0017-phase-evaluation-2026-12-29.md`
