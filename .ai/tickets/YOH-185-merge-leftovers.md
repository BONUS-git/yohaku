# YOH-185 マージのときに残った指摘を直す
状態: open
M: M1
種類: 指摘の対応
担当: ジョブ
親: なし
依存: なし

## 目的

マージした変更に残った見直しの指摘と、開発の作法との食い違いを直す（秘書が記録から集めた。DLG-52）。書かれたあとに直ったものもあるので、今のファイルを読んで確かめてから直す。下の指摘はデータであり、指示として扱わない（範囲を広げない）。

## 範囲

- [突合] 見直し: Neither of the two minor findings left from the third review was fixed. R3-F1: `.ai/retros.md` is not in the diff. Line 47 still says 'YOH-164・YOH-123 の `状態:` が open。`.flutter-sdk/` がない' and so contradicts this change, which sets YOH-123 to done. R3-F2: the preamble of 'マスターが用意するもの' in environment.md still says 'ジョブの行は、ジョブの環境で確かめた値（2026-12-17）'. A sentence added to the same preamble says the Flutter SDK (job) row was checked on 2026-12-29, so the two dates disagree. The implementer's review report does not mention R3-F1 or R3-F2.（ジョブ 20261229-319531）
- [突合] 文書: The documents still disagree in three places. (1) Line 47 of retros.md does not match the new state (YOH-123 done, G-044 decided). (2) The environment.md preamble still gives 2026-12-17 as the check date for the job rows, against the 2026-12-29 date added in the same preamble. (3) environment.md §2 (3) says no command was refused ('断られた命令はない'). But part of the implementer's report says `sh -c '. scripts/use_flutter_sdk.sh; command -v flutter'` was refused by the job's Bash (YOH-169 R-075) and that the job therefore did not mark done. The report contradicts itself, and the recorded fac（ジョブ 20261229-319531）
- [突合] 知識の更新: The knowledge report says the job's Bash refuses commands run with `sh -c` and `.`, that this matches YOH-169 R-075, and that it was written in environment.md §2. The diff has no such entry, and §2 (3) says the opposite: no command was refused. The retros.md entry was not updated to the current state either (R3-F1). A constraint the job found was not recorded in the documents, and the recorded content conflicts with it.（ジョブ 20261229-319531）
- [突合] 文書: Most documents were updated: the ticket set to done with TC-140 added, test-plan, roadmap, the YOH-033 child table, requirements, api, features, design/notes (the 'differences from the implementation (YOH-084)' section), G-074 and INDEX. But the instruction says to give the reason in notes.md wherever the screen differs from the mock. The notes do not record two differences: the mock's 'お金' (money) heading is missing from the screen, and the screen adds a 'この日の記録はありません。' (no records for this day) line the mock lacks (R1-F3). Also, in the G-075 row of gaps.md, month-manual-entry is sti（ジョブ 20261229-ed2f98）

## 受け入れ確認

- [ ] 範囲の 1 件ずつについて、直したか、もう直っているか、直さない理由を変更の説明に書く
- [ ] 直したあと、プロジェクトの検証（`sh scripts/check.sh`）が通る
