# YOH-175 仮想端末の流れの準備の台本（scripts/e2e-build.sh）を置く
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

`e2e/` の Maestro の流れ（ADR 0015）を動かす前の準備を 1 本の台本にする。TC-126 を受け持つ。

## 依存

- 前に要るもの: YOH-080 が done（`app/` の Flutter のプロジェクト）
- 設計の文書: ADR 0015・`environment.md` の §2

## 受け持つ TC

TC-126（`.ai/tests/test-plan.md`）

## 範囲

- `scripts/e2e-build.sh`: Android の APK を作り、仮想端末にだけ入れ直し（実機には入れない）、偽のカレンダー「テスト用 カレンダー」と今日の予定「テスト用 歓送会」を仮想端末に置く。ネットワークを使うのはこの台本だけで、`check.sh` からは呼ばない
- 流れの間の状態: 流れは互いに状態をつなげない。台本は流れを 1 つ動かす前ごとに、仮想端末のアプリを `adb uninstall` してから入れ直し（`clearState` は使わない）、偽のカレンダーと予定を置き直す。流れは入れ直した直後から始まる
- 偽物の道具（`adb`・`flutter`）で確かめるテストを `scripts/checks/e2e_build_test.sh` に置く（`scripts/checks/` に足すだけなので承認は要らない）

## 受け入れ確認

- 流れごとにアプリを入れ直す手順が台本にあり、TC-126 が偽の `adb` で `uninstall` が流れの数だけ呼ばれることを確かめる
- TC-126 が `sh scripts/check.sh` から動いて通る
- `sh scripts/check.sh` が通る
