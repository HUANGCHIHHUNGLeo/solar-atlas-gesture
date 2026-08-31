#!/bin/bash
# 把開源 repo 的 index.html 同步到 leoaido 站台版本(只差三處路徑/導覽列)。
# 單一事實來源 = repo 版;站台版一律由這支腳本產生,不手改,避免兩邊漂移。
set -euo pipefail
REPO="/Users/leo/Projects/solar-atlas-gesture/index.html"
SITE="/Users/leo/Projects/kanisleo-brand/fleet/solar/index.html"

python3 - "$REPO" "$SITE" <<'PY'
import sys, pathlib
repo, site = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
s = repo.read_text()
subs = [
    ("<script src=\"three.min.js\"></script>",
     "<script src=\"../three.min.js\"></script>"),
    # MediaPipe / one-euro 都放在 fleet/gesture/vendor,站台版四個引用都要改
    ("from './vendor/vision_bundle.mjs'",
     "from '../gesture/vendor/vision_bundle.mjs'"),
    ("from './vendor/one-euro.js'",
     "from '../gesture/vendor/one-euro.js'"),
    ("forVisionTasks('vendor/wasm')",
     "forVisionTasks('../gesture/vendor/wasm')"),
    ("modelAssetPath:'vendor/hand_landmarker.task'",
     "modelAssetPath:'../gesture/vendor/hand_landmarker.task'"),
    ("<div class=\"foot\" id=\"footBar\">NASA NSSDC",
     "<div class=\"foot\" id=\"footBar\"><a href=\"../\">← FLEET</a> · NASA NSSDC"),
]
for a, b in subs:
    if s.count(a) != 1:
        sys.exit("SYNC ABORT: expected exactly 1 occurrence of %r, found %d" % (a, s.count(a)))
    s = s.replace(a, b)
site.write_text(s)
print("synced -> %s (%d bytes)" % (site, len(s)))
PY
