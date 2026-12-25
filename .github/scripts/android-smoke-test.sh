#!/usr/bin/env bash
set -Eeuo pipefail
mkdir -p build
adb start-server
connected=0
for attempt in $(seq 1 120); do
  state="$(adb devices | awk '$1=="emulator-5554" {print $2}')"
  if [[ "$state" == "device" ]]; then connected=1; break; fi
  if [[ "$state" == "offline" ]]; then adb reconnect offline || true; fi
  sleep 5
done
[[ "$connected" == "1" ]]
boot=""
for attempt in $(seq 1 120); do
  boot="$(adb -s emulator-5554 shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)"
  [[ "$boot" == "1" ]] && break
  sleep 5
done
[[ "$boot" == "1" ]]
adb install -r build/AnimationVersus-Android.apk
adb shell monkey -p org.alroe.animationversus 1
sleep 4
# Dismiss Android's immersive-mode tutorial if present; then allow the game to render.
adb shell input keyevent 66 || true
adb shell input tap 540 960 || true
sleep 12
adb logcat -d > build/emulator-logcat.txt
adb exec-out screencap -p > build/emulator-screenshot.png
adb shell pidof org.alroe.animationversus > build/emulator-process.txt
test -s build/emulator-process.txt
test -s build/emulator-screenshot.png
if grep -Eq "FATAL EXCEPTION|Fatal signal|SCRIPT ERROR" build/emulator-logcat.txt; then
  echo "Fatal Android/Godot error detected."
  exit 1
fi
echo "Android emulator startup smoke test passed."
