# 余白

## 何か

予定とお金を一緒に見られる生活カレンダー（iOS・Android）。記録は写真を撮るだけで、家計を細かく管理することを求めない。長く使えることを目指し、端末の中だけで、ネットワークなしで動く。

AI 秘書 B.O.N.U.S. が、マスターの構想（[.ai/brief.md](.ai/brief.md)）から企画・設計・実装を進めている。仕様書が正本で、決定は会話ではなく文書に残す。

## 今の段階

- 段階: 実装。今のマイルストーンは M1（FR-001〜FR-038 を 5 つの段で作る。[.ai/roadmap.md](.ai/roadmap.md)）。進み具合は [.ai/status.md](.ai/status.md)
- 今動くもの: 文書・スクリプトの確かめ（`sh scripts/check.sh`）と、OCR の計測の道具（`app/tool/ocr_samples/`）
- まだないもの: アプリ本体（`app/pubspec.yaml` はこれから作る）。仮想端末の流れの準備 `scripts/e2e-build.sh` もまだない。`e2e/` に流れは置いてあるが、まだ動かせない

## 動かし方

アプリはまだないので、動かせない。今できるのは確かめだけ。

- `sh scripts/check.sh`: すべての確かめの入り口。ネットワークなしで動く。要るのは sh と python3（3.9 以上）
- `sh scripts/prepare.sh`: 依存の準備。今は `app/pubspec.yaml` がないので、置き場（`.pub-cache/`）を用意するだけで終わる
- `sh scripts/prepare.sh ocr-samples`: OCR の計測の準備。手順は [app/tool/ocr_samples/README.md](app/tool/ocr_samples/README.md)

開発・検証の環境は [.ai/environment.md](.ai/environment.md) を見る。

## 構成

| 場所 | 中身 |
| --- | --- |
| `.ai/` | 仕様・設計・計画・決定の記録。入口は地図 [.ai/INDEX.md](.ai/INDEX.md) |
| `app/` | アプリ本体（まだない）。今あるのは、OCR の計測の道具（`app/tool/ocr_samples/`）・その試験の資料（`app/test_resources/`）・iOS の設定ファイル（`app/ios/Runner/` の Info.plist と PrivacyInfo.xcprivacy。確かめが読む） |
| `e2e/` | 仮想端末で動かす流れ（まだ動かせない） |
| `scripts/` | 確かめと準備のスクリプト |
| `standards/` | 開発の標準 |

## ライセンス

閲覧用の公開で、利用・改変・再配布の許諾はしていない。条文は [LICENSE](LICENSE)。
