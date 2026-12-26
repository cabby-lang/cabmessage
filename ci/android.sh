#!/bin/bash
# CabMessage on Android, in the emulator (CI's android job): installed, its
# permissions given (as a person would, when it asks), and a text sent to
# the emulator's phone (as if from someone), which its messages app
# keeps; started (its test hook, CABMESSAGE_TELL, saying what it does):
# the conversation listed, opened, a text written and sent back. Its
# screens shown in the log as text (by Cabby's tests/android/look.py),
# and checked.
set -u
cd "$(dirname "$0")/.."
LOOK=${LOOK:-/opt/cabby/tests/android/look.py}
PKG=org.cabby.cabmessage
APK=cabmessage.apk
mkdir -p shots
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 1; done'
adb shell settings put global hide_error_dialogs 1 2>/dev/null || true
adb install -r "$APK" || exit 1
for p in READ_SMS SEND_SMS READ_CONTACTS; do
	adb shell pm grant "$PKG" "android.permission.$p" || true
done
# (a text, as if from someone: the phone's own messages app keeps it)
adb emu sms send 5551234 "Hello from the emulator, are we still on for Thursday?"
sleep 15
adb logcat -c
adb shell am start -W -n "$PKG/org.cabby.app.CabbyActivity" -e CABMESSAGE_TELL 1
sleep 12
adb exec-out screencap -p > shots/android-list.png
echo "--- the conversations"
python3 "$LOOK" shots/android-list.png || true
SIZE=$(adb shell wm size | grep -o '[0-9]*x[0-9]*' | tail -1)
W=${SIZE%x*}
H=${SIZE#*x}
DENSITY=$(adb shell wm density | grep -o '[0-9]*' | tail -1)
pt() { echo $(( $1 * DENSITY / 160 )); }
# the first conversation tapped (under the title and the box to find one:
# 180 points down)
adb shell input tap $((W / 2)) $(pt 180)
sleep 3
# the box to write in, at the foot (above the phone's own buttons), tapped;
# a text typed, and Send
adb shell input tap $((W / 3)) $((H - $(pt 110)))
sleep 2
adb shell input text "See%syou%sthen"
sleep 2
adb exec-out screencap -p > shots/android-draft.png
adb shell input keyevent KEYCODE_ENTER
sleep 4
adb exec-out screencap -p > shots/android-sent.png
echo "--- the conversation, the text sent"
python3 "$LOOK" shots/android-sent.png || true
adb logcat -d > shots/android-logcat.txt
grep -E " cabby |$PKG|AndroidRuntime| F DEBUG" shots/android-logcat.txt | grep -v "glBind" | tail -40
fail=0
adb shell pidof "$PKG" >/dev/null && echo "ok: it runs" || { echo "MISSING: it isn't running"; fail=1; }
for want in "screen list, conversations [1-9]" "open [0-9+]+ [1-9]" "sent to [0-9+]+: See you then"; do
	if grep -qE " cabby +: $want" shots/android-logcat.txt; then
		echo "ok: $want"
	else
		echo "MISSING: $want"; fail=1
	fi
done
exit $fail
