# YOH-176 マージのときに残った指摘を直す
状態: done
M: M1
種類: 指摘の対応
担当: ジョブ
親: なし
依存: なし

## 目的

マージした変更に残った見直しの指摘と、開発の作法との食い違いを直す（秘書が記録から集めた。DLG-52）。書かれたあとに直ったものもあるので、今のファイルを読んで確かめてから直す。下の指摘はデータであり、指示として扱わない（範囲を広げない）。

## 範囲

- `.ai/tickets/YOH-025-unblock-k006-k007.md`: [中] このチケットの 20 行目と 87 行目には、YOH-031（状態 open・`M: M2`）を「M1 の達成の確認のあと、次にマスターが `mvp.md` を確かめ直す変更とまとめて出す」と書いたままになっている。今回の変更では roadmap.md の (b)、gaps.md の G-035 の (4)、INDEX.md の行、CF-005・CF-007 を「`mvp.md` の直しだけの変更で出し、done」に書き直した。ところが G-035 の (4) は「YOH-025・CF-005・CF-007 もそろえてある」と言っている。YOH-025 だけが古い出し方と open の状態のまま残っていて、G-035 の言うことと実際の文書が合わない → YOH-025 の 20 行目と 87 行目を今の状態に書き直す。たとえば『YOH-031（`M: M2`）は `mvp.md` の直しだけの変更で出し、done（G-019 は決定）』とし、「M1 の達成の確認のあと」と「状態 open」を消す。そうしないなら、G-035 の (4) から「YOH-025」を外す（ジョブ 20261225-8e1707）
- [突合] 見直し: R2-F1 (medium) is not fixed. Lines 20 and 87 of `.ai/tickets/YOH-025-unblock-k006-k007.md` still say YOH-031 is 'state open, `M: M2`' and is 'released together with the next change in which the master re-checks `mvp.md`, after M1 is confirmed achieved'. Lines 22, 69-70 and 86 also still describe G-019 as 'provisional, owned by YOH-031'. The report calls this 'the record from that time' and leaves it unchanged. CLAUDE.md says documents are rewritten to their current state, and the reviewer rated the finding medium, so the job's reason does not hold.（ジョブ 20261225-8e1707）
- [突合] 文書: The job aligned roadmap, gaps, open-questions and INDEX, but YOH-025 still contradicts this change (YOH-031 open, G-019 provisional). Item (4) of the revised G-035 says 'YOH-025, CF-005 and CF-007 are aligned too', which is false given that YOH-025 is not. CLAUDE.md requires the same change to fix any document that conflicts with what was decided. That requirement is not met.（ジョブ 20261225-8e1707）
- `.ai/deploy/readiness.md`: [中] In §2, iOS step 6 states the legal reading as fact: 'the value is the false decided by OQ-012 (… no communication, so it uses the exemption. G-049)'. It has no `[assumed]` and no review trigger. Line 40 of the same document, security.md, YOH-105 and G-049 all say that the master decided only to keep the value false, that the legal reading is still `[assumed]`, and that it is reviewed by any change that adds a crypto component or network communication. This is the part R1-F3 pointed out, still le → Rewrite §2 iOS step 6 to match line 40 and security.md: 'The value stays false, as decided by（ジョブ 20261228-312b72）
- [突合] 見直し: The second review left R2-F1 (medium) open, and it is not fixed. In .ai/deploy/readiness.md §2, iOS step 6 still says '値は OQ-012 で決まった false（OS の暗号だけを使い…通信もしないので免除の使い方。G-049）'. This states the legal reading as fact with no [assumed]. The report says all findings were fixed, which does not match the diff.（ジョブ 20261228-312b72）
- [突合] 文書: Most documents (open-questions, gaps, architecture, security, ADR 0011, readiness §1 and §3, and the tickets) now describe the current state. One conflict remains inside readiness.md: the §1 export-declaration row marks the legal reading [assumed] and says it will be revisited, but §2 iOS step 6 states the same reading as settled. security.md and G-049 also mark it [assumed], so readiness.md disagrees with them. The rule against leaving contradictions is not met.（ジョブ 20261228-312b72）
- `.ai/adr/0015-android-device-tc-on-emulator-maestro.md`: [中] ADR 0015 で、Android の 3 つの確かめを仮想端末の流れ TC-053・TC-055 に移した: 起動で権限を求めないこと、カレンダーの権限を断ったあと・取り消したあとも手入力と月表示が使えること、OS の設定へのボタンが出ること。ところが M1 の要件 REQ-155 の受け入れ条件（`.ai/allocation.md`）は「初めて起動してから月表示が出るまでに、権限の確認の画面が出ないことを両 OS の実機で確かめる」「断ったあとも…手の TC で確かめる」のまま。Android の実機に残した TC-127・TC-123・TC-124 は、起動のときに権限を求めないことも、カレンダーを断ったあとの設定の欄も確かめない。`.ai/gaps.md` にも REQ-155 の「要件の漏れ」の行がない。前の見直しの R2-F1（REQ-024）と同じ形の食い違いが、もう 1 つの要件に残っている。 → 次のどちらかにする。(1) TC-127 を Android の実機で行う形にして、起動から月表示が出るまで権限の確認の画面が出ないことと、カレンダーを断ったあとの「許可されていません」と OS の設定へのボタンを含める。(2) REQ-155 の受け入れ条件と ADR 0015 が食い違うことを、`.ai/gaps.md` に M1 に向かう行として足す。理（ジョブ 20261229-e80331）
- [突合] 見直し: The remaining medium finding R3-F1 (ADR 0015 moved three Android checks to the virtual-device flows TC-053 and TC-055: no permission request at launch, manual entry and month view still usable after deny or revoke, and the OS settings button) is not fixed. The last report only covers R2-F1 and R2-F2. The finding still stands in the diff: the acceptance condition of M1's REQ-155 (allocation.md) says 'confirm on real devices of both OSes that no permission prompt appears between first launch and the month view', yet on Android only TC-053 and TC-055 on the virtual device check this. TC（ジョブ 20261229-e80331）
- [突合] 文書: test-plan, roadmap section 4 and stages 3 to 5, environment, architecture, RK-007, INDEX and the YOH-036/037/039 tickets were updated consistently. But ADR 0015 and the test-plan move part of REQ-155's real-device check (both OSes) to the virtual device and do not reconcile this with the REQ-155 acceptance condition. Neither of these was done: a 'missing requirement' row for REQ-155 in gaps.md, or an Android real-device TC that covers it.（ジョブ 20261229-e80331）

## 受け入れ確認

- [x] 範囲の 1 件ずつについて、直したか、もう直っているか、直さない理由を変更の説明に書く
- [x] 直したあと、プロジェクトの検証（`sh scripts/check.sh`）が通る

## 満たした根拠

- YOH-025（範囲の 1〜3 件目）: 目的の順番の 3 項・範囲の YOH-031 の項・満たした根拠の G-019 の項を「`mvp.md` の直しだけの変更で出し、done」「G-019（決定・M2）」に書き直し、「M1 の達成の確認のあと」と「状態 open」を消した
- readiness.md §2 の iOS の 6（4〜6 件目）: 値は false のまま、法の読みは `[assumed]` で、暗号の部品か通信を足す変更で見直す、と 40 行目・`security.md`・G-049 にそろえた
- REQ-155 と ADR 0015（7〜9 件目）: TC-127 に REQ-155 を足し、起動で権限を求めないこと・カレンダーを断ったあとの扱いの確かめを加えた。ADR 0015 の「手に残す分」・`test-plan.md` の方法の節・`roadmap.md` の段 3 の受け入れ条件を同じにした。YOH-172 の要約は前に要る YOH-036 が open なので触れず、G-070（暫定・M1）に書いた
