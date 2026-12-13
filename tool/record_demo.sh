#!/usr/bin/env bash
# Records packages/pill_nav_bar/doc/demo.webp (liquid glass) and the two
# screenshots (the default frosted surface) from the example app on a
# connected Android phone.
#
#   tool/record_demo.sh              # build + install the example, then record
#   SKIP_BUILD=1 tool/record_demo.sh # the RECORDING build is already installed
#
# Needs adb, flutter and ffmpeg on PATH. The example is built with
# RECORDING=true, which hides the system bars: the bar sits on its own 12 dp
# margin, and neither Android's navigation bar nor the real clock shows.
# Coordinates are for a 1080x2340 screen (Galaxy A34): change the variables
# below for another one. The screen stays on while recording, and the status
# bar goes into demo mode where the phone allows it (One UI ignores it); both
# are put back as they were on exit.
set -euo pipefail
export MSYS_NO_PATHCONV=1   # Git Bash: keep /sdcard paths as they are

cd "$(dirname "$0")/.."
PKG=dev.aritzmmartinez.pill_nav_bar_example
EXAMPLE=packages/pill_nav_bar/example
DOC=packages/pill_nav_bar/doc
OUT=$(mktemp -d -p .)   # relative: Windows adb cannot read /tmp

# Screen layout, in pixels.
W=1080; H=2340
BAR_Y=2220                  # centre of the pill bar
TAB_X=(165 347 528 710)     # Home, Wallet, Stats, Inbox
ACTION_X=948                # the trailing action button
GLASS=(907 823)             # the "Liquid glass" switch, page scrolled to the top
DARK=(907 1001)             # the "Dark mode" switch, likewise
CROP_TOP=1140               # the animation keeps [CROP_TOP, H): the lower half

# --- phone setup, undone on exit -------------------------------------------
demo_allowed=$(adb shell settings get global sysui_demo_allowed | tr -d '\r')
stay_on=$(adb shell settings get global stay_on_while_plugged_in | tr -d '\r')

demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }

restore() {
  demo exit || true
  adb shell settings put global sysui_demo_allowed "$demo_allowed"
  adb shell settings put global stay_on_while_plugged_in "$stay_on"
  adb shell rm -f /sdcard/demo.mp4
  rm -rf "$OUT"
}
trap restore EXIT

adb shell settings put global sysui_demo_allowed 1
adb shell settings put global stay_on_while_plugged_in 7
demo enter
demo clock -e hhmm 1200
demo battery -e level 100 -e plugged false
demo network -e wifi show -e level 4 -e mobile hide
demo notifications -e visible false

if [ -z "${SKIP_BUILD:-}" ]; then
  (cd "$EXAMPLE" && flutter build apk --release --dart-define=RECORDING=true)
  adb install -r "$EXAMPLE/build/app/outputs/flutter-apk/app-release.apk"
fi

launch() {
  adb shell am force-stop $PKG
  adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  sleep 3
}

# --- the gestures, run on the phone so adb latency does not skew timing -----
tap() { echo "input tap $1 $2; sleep $3;"; }
swipe() { echo "input swipe $1 $2 $3 $4 $5; sleep $6;"; }

# `input` itself takes ~0.3 s to start, on top of each sleep.
tour=(
  "$(tap "${TAB_X[2]}" $BAR_Y 0.7)"              # tap: the pill springs over
  "$(tap "${TAB_X[1]}" $BAR_Y 0.6)"
  "$(swipe 900 1500 250 1500 600 0.4)"           # swipe: the pill follows
  "$(swipe 250 1500 900 1500 600 0.4)"
  "$(swipe 540 1900 540 1100 800 0.3)"           # scroll under the glass
  "$(tap $ACTION_X $BAR_Y 0.8)"                  # the action button
)
dark=(
  "$(swipe 540 900 540 2000 250 0.2)"            # back to the top...
  "$(tap "${DARK[0]}" "${DARK[1]}" 0.5)"         # ...dark mode on
  "$(tap "${TAB_X[2]}" $BAR_Y 0.6)"
  "$(swipe 900 1500 250 1500 600 0.3)"           # to Inbox
  "$(swipe 540 1900 540 1100 800 0.3)"
  "$(tap $ACTION_X $BAR_Y 1.0)"
)

# The animation shows pill_nav_bar_liquid_glass; the screenshots, the
# frosted surface pill_nav_bar has by default.
launch
adb shell "$(tap "${GLASS[0]}" "${GLASS[1]}" 1.0)"
adb shell screenrecord --bit-rate 20000000 --time-limit 30 /sdcard/demo.mp4 &
rec=$!
sleep 1   # screenrecord takes ~1 s to start: a still first second
adb shell "${tour[*]} ${dark[*]}"
adb shell pkill -INT screenrecord || true
wait $rec || true
sleep 1
adb pull /sdcard/demo.mp4 "$OUT/demo.mp4" >/dev/null
if [ -n "${SAVE_MP4:-}" ]; then cp "$OUT/demo.mp4" "$SAVE_MP4"; fi

# --- demo.webp: lower half, 540 px wide, 30 fps ----------------------------
# Animated WebP, not GIF: the gradients under the glass band badly with a
# 256-colour palette, and a GIF of this clip was 7-17 MB with palettegen
# (stats_mode=diff) + paletteuse (sierra2_4a or bayer), over pub.dev's 4 MB a
# screenshot. Only at 128 colours did it fit, and then it banded. WebP: ~2.5 MB.
ffmpeg -v error -y -i "$OUT/demo.mp4" \
  -vf "fps=30,crop=$W:$((H - CROP_TOP)):0:$CROP_TOP,scale=540:-1:flags=lanczos" \
  -c:v libwebp -quality 80 -compression_level 6 -loop 0 "$DOC/demo.webp"

# --- screenshots, full screen, frosted: light, then dark -------------------
launch
adb exec-out screencap -p > "$DOC/screenshot.png"
adb shell "$(tap "${DARK[0]}" "${DARK[1]}" 0.8)"
adb exec-out screencap -p > "$DOC/screenshot_dark.png"
adb shell am force-stop $PKG

ls -l "$DOC"
