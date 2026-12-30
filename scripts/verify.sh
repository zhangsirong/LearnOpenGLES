#!/bin/bash
# ./scripts/verify.sh [模拟器 UDID]
# DEVELOPMENT_TEAM=团队ID ./scripts/verify.sh --device 真机UDID
# DEVELOPMENT_TEAM=团队ID ./scripts/verify.sh --mac
set -euo pipefail
cd "$(dirname "$0")/.."

usage() {
  echo "用法：$0 [模拟器 UDID]" >&2
  echo "      DEVELOPMENT_TEAM=团队ID $0 --device 真机UDID" >&2
  echo "      DEVELOPMENT_TEAM=团队ID $0 --mac" >&2
  exit 2
}

platform="iOS Simulator"
settings=(-configuration Debug)
device=${1:-}
if [[ "$device" == --mac ]]; then
  [[ $# == 1 && -n "${DEVELOPMENT_TEAM:-}" ]] || usage
  platform=macOS
  device=""
  settings+=("DEVELOPMENT_TEAM=$DEVELOPMENT_TEAM")
elif [[ "$device" == --device ]]; then
  [[ $# == 2 && -n "${2:-}" && -n "${DEVELOPMENT_TEAM:-}" ]] || usage
  platform=iOS
  device=$2
  settings+=("DEVELOPMENT_TEAM=$DEVELOPMENT_TEAM")
elif [[ $# -gt 1 || "$device" == -* ]]; then
  usage
elif [[ -z "$device" ]]; then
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

if [[ "$platform" == macOS ]]; then
  # 当前 scheme 仅有 iOS target。选择本机的 Designed for iPad 运行目标。
  destination="platform=macOS,arch=arm64"
  derived="$PWD/build/MacDerivedData"
else
  [[ "$device" =~ ^[[:xdigit:]][[:xdigit:]-]+$ ]] || usage
  destination="platform=$platform,id=$device"
  derived="$PWD/build/DerivedData"
fi
mkdir -p build
out=$(mktemp -d "$PWD/build/verify.XXXXXX")
echo "测试目标 $destination"
echo "验证目录 $out"
status=0
xcodebuild test -project LearnOpenGLES/LearnOpenGLES.xcodeproj \
  -scheme LearnOpenGLES "${settings[@]}" \
  -destination "$destination" \
  -derivedDataPath "$derived" -parallel-testing-enabled NO \
  -resultBundlePath "$out/Tests.xcresult" | tee "$out/xcodebuild.log" || status=$?

# 测试断言失败时仍然导出现场，便于把真机与基准图进行对照。
if [[ ! -f "$out/Tests.xcresult/Info.plist" ]]; then
  echo "没有生成可读取的测试报告，请查看 $out/xcodebuild.log" >&2
  exit 1
fi

xcrun xcresulttool get test-results summary --path "$out/Tests.xcresult" > "$out/summary.json"
xcrun xcresulttool export attachments --path "$out/Tests.xcresult" --output-path "$out/attachments"
python3 - "$out" "$platform" "$device" "$status" <<'PY'
import json, re, shutil, sys
from pathlib import Path

root = Path(sys.argv[1])
summary = json.loads((root / "summary.json").read_text())
attachments = root / "attachments"
frames = root / "frames"
frames.mkdir()
seen = set()
for test in json.loads((attachments / "manifest.json").read_text()):
    for item in test["attachments"]:
        name = re.match(r"(\d{2,})-LS\w+View[_.]", item["suggestedHumanReadableName"])
        if not name:
            continue
        number = int(name[1])
        if number in seen:
            sys.exit(f"重复的示例编号 {number}")
        seen.add(number)
        shutil.copyfile(attachments / item["exportedFileName"], frames / (name[1] + ".png"))
devices = [item["device"] for item in summary["devicesAndConfigurations"]]
platform, device_id = sys.argv[2:4]
def matches_target(device):
    if device["platform"] != platform:
        return False
    if platform == "macOS":
        return device["architecture"] == "arm64"
    return device["deviceId"].lower() == device_id.lower()

if not devices or not all(map(matches_target, devices)):
    sys.exit("报告中的设备与指定目标不符，请查看 " + str(root / "summary.json"))
if int(sys.argv[4]) or summary["result"] != "Passed" or summary["skippedTests"] or summary["failedTests"]:
    sys.exit(f"测试未全部通过，已导出 {len(seen)} 张渲染图，详见 {root / 'summary.json'}")

catalog = Path("LearnOpenGLES/LearnOpenGLES")
numbers = [int(n) for n in re.findall(r"initWithNumber:(\d+) view:", (catalog / "LSLesson.m").read_text())]
if not numbers or numbers != list(range(1, len(numbers) + 1)):
    sys.exit("课号缺失、重复或顺序异常")
expected = {f"{n:02d}.png" for n in numbers}
references = {path.name for path in (catalog / "Previews").glob("*.png")}
if references != expected:
    sys.exit(f"课程表与基准图不一致 {sorted(references ^ expected)}")
if seen != set(numbers):
    sys.exit(f"课程表与实际导出编号不一致 {sorted(seen ^ set(numbers))}")
print(f'{summary["passedTests"]} 项测试通过，{len(seen)} 张渲染图已保存到 {frames}')
PY
