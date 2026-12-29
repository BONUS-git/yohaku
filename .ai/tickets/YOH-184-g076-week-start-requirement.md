# YOH-184 G-076 週の始まりの設定の要件（REQ-127）を FR と TC が受ける
状態: done
M: M1
種類: 持ち越しの整理
担当: ジョブ

## 目的

`gaps.md` の G-076（要件の漏れ: REQ-127。設定で週の始まりを選べ、開き直しても月曜のまま）を直す。
これは YOH-085（done）で済んだ。このチケットは G-076 を題に持つ記録として置く。

## 依存

- 前に要るもの: YOH-085 が done

## 範囲

- YOH-085 で済んだこと: `requirements.md` の FR-032 の要件の列に REQ-127、`tests/test-plan.md` の TC-024 の FR の列に REQ-127、
  TC-024 の確かめに「設定の画面で月曜を選ぶ・月表示の左端が月曜になる・開き直しても月曜のまま」、
  テスト `app/test/usecase/week_start_flow_test.dart`・`app/test/ui/settings_screen_test.dart`
- 変えないもの: `.ai/mvp.md`・`.ai/allocation.md`・`.ai/status.md`・`.ai/gaps.md`・`standards/`・`.github/`

## 受け入れ確認

- `requirements.md` の FR-032 の要件の列に REQ-127 がある（YOH-085 で済んだ）
- `tests/test-plan.md` の TC-024 の FR の列に REQ-127 があり、確かめに設定で月曜を選ぶ・左端が月曜・開き直しても月曜のままが入り、受け持ちが YOH-085（YOH-085 で済んだ）
- TC-024 のテストが `sh scripts/check.sh` から動いて通る（YOH-085 で済んだ）
- `sh scripts/check.sh` がネットワークなしで通る
