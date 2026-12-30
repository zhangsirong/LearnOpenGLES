#!/bin/bash
# 用法：./scripts/verify.sh [模拟器 UDID]。只使用 iOS Simulator。
set -euo pipefail
cd "$(dirname "$0")/.."

device=${1:-}
if [[ -z "$device" ]]; then
  device=$(xcrun simctl list devices available --json | python3 -c '
import json, sys
phones = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    if ".iOS-" not in runtime:
        continue
    version = tuple(int(n) for n in runtime.split(".iOS-")[1].split("-") if n.isdigit())
    if version < (17,):
        continue
    for device in devices:
        if device["name"].startswith("iPhone"):
            phones.append((device["state"] == "Booted", version, device["udid"]))
if not phones:
    sys.exit("需要 iOS 17 及以上的 iPhone 模拟器，也可以传入指定模拟器的 UDID")
print(max(phones)[2])')
fi

mkdir -p build
out=$(mktemp -d "$PWD/build/verify.XXXXXX")
echo "模拟器 $device"
echo "验证目录 $out"
xcodebuild test -project LearnOpenGLES/LearnOpenGLES.xcodeproj \
  -scheme LearnOpenGLES -configuration Debug \
  -destination "platform=iOS Simulator,id=$device" \
  -derivedDataPath "$PWD/build/DerivedData" -parallel-testing-enabled NO \
  -resultBundlePath "$out/Tests.xcresult" | tee "$out/xcodebuild.log"

xcrun xcresulttool get test-results summary --path "$out/Tests.xcresult" > "$out/summary.json"
xcrun xcresulttool export attachments --path "$out/Tests.xcresult" --output-path "$out/attachments"
python3 - "$out" <<'PY'
import json, re, shutil, sys
from pathlib import Path

root = Path(sys.argv[1])
summary = json.loads((root / "summary.json").read_text())
if summary["result"] != "Passed" or summary["skippedTests"] or summary["failedTests"]:
    sys.exit("测试未全部通过，详见 " + str(root / "summary.json"))

attachments = root / "attachments"
frames = root / "frames"
frames.mkdir()
seen = set()
for test in json.loads((attachments / "manifest.json").read_text()):
    for item in test["attachments"]:
        name = re.match(r"(\d{2})-LS\w+View[_.]", item["suggestedHumanReadableName"])
        if not name:
            continue
        number = int(name[1])
        if number in seen:
            sys.exit(f"重复的示例编号 {number}")
        seen.add(number)
        shutil.copyfile(attachments / item["exportedFileName"], frames / (name[1] + ".png"))
if seen != set(range(1, 28)):
    sys.exit(f"渲染图编号与 01–27 不符，实际导出 {sorted(seen)}")
print(f'{summary["passedTests"]} 项测试通过，27 张渲染图已保存到 {frames}')
PY
