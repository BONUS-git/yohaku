# check.sh が読み込む（sh scripts/ で動かすものではない。YOH-106）。レポジトリの根元で読むこと。
# prepare.sh が .flutter-sdk/ に用意した Flutter SDK は、版が app/.flutter-version と同じで
# flutter に実行ビットがあるときだけ PATH の先頭に置く。版が違う古い SDK は使わない。
if [ -f app/.flutter-version ] && [ -f .flutter-sdk/VERSION ] && [ -x .flutter-sdk/flutter/bin/flutter ] &&
    [ "$(cat .flutter-sdk/VERSION)" = "$(cat app/.flutter-version)" ]; then
    PATH="$(pwd)/.flutter-sdk/flutter/bin:$PATH"
    export PATH
fi
