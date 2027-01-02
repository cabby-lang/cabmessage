#!/bin/sh
# CabMessage's tests: its window run by a script with no screen, as a phone
# (CABBY_GUI_PHONE) and as a computer, on pretend texts (CABBY_MESSAGES:
# tests/store, copied afresh for each run):
#
#   the conversations, newest first, the unread one first; one opened, a
#   text written (a phone's keys) and sent, into it; messages found by
#   their words, one tapped, its conversation shown at it; a new one to a
#   contact found by their name, its first text sent, and a new
#   conversation; the colours, light, kept; on a computer, typing as
#   text; and with no texts to read, its Allow.
#
#   tests/run.sh ./cabmessage [where-to-put-the-pictures]
set -u
EXE=${1:-./cabmessage}
case $EXE in /*) ;; *) EXE=$PWD/$EXE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fails=0
fail() { echo "FAIL: $*"; echo "--- what it said"; cat "$WORK/out"; fails=$((fails + 1)); }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
said() { grep -qx -- "$1" "$WORK/out"; }
export CABMESSAGE_TELL=1 LANG=C.UTF-8 SDL_VIDEO_DRIVER=${SDL_VIDEO_DRIVER:-offscreen}
export HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/home/.config" XDG_DATA_HOME="$WORK/home/.local/share" XDG_CACHE_HOME="$WORK/home/.cache" XDG_STATE_HOME="$WORK/home/.local/state"
mkdir -p "$HOME"
# (no desktop's bus: run on a desktop, its notification centre would be
# shown the tests' pretend texts and calls; the notification tests below
# start a bus of their own)
export DBUS_SESSION_BUS_ADDRESS="unix:path=$WORK/no-bus"
# (the pretend texts, as they were, for a run: their times from now)
fresh() {
	rm -rf "$WORK/store"
	mkdir -p "$WORK/store"
	NOW=$(date +%s)
	awk -F'\t' -v now="$NOW" 'BEGIN { OFS = "\t" } { $5 = now - $5; print }' "$HERE/store/messages.tsv" >"$WORK/store/messages.tsv"
	cp "$HERE/store/contacts.tsv" "$WORK/store/contacts.tsv"
}
STORE=$WORK/store/messages.tsv
run() { CABBY_MESSAGES=$WORK/store CABBY_GUI_PHONE=390x844 CABBY_GUI_SCRIPT="wait 100; $1 close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "the window: $1"; }

# the conversations: Ben's first (two unread, two hours ago), then Claire's,
# Anna's and a number's; Ben's opened
fresh
run "$(shot list) press 1 200 180; wait 100; $(shot ben)"
said "screen list, conversations 4" || fail "four conversations"
said "open +61400333444 2" || fail "the first: Ben's, with its two messages"
ok "the conversations, newest first; the first opened"

# the arrow keys: the second chosen, and opened with Enter (a phone's, too)
fresh
run "key down; key down; key enter; wait 100;"
said "chosen 1" && said "open 0400777888 2" || fail "Down twice, Enter: Claire's"
ok "the arrow keys and Enter"

# Anna's (the third): a text written with a phone's keys, and sent
fresh
run "press 1 200 360; wait 100; press 1 150 800; key S; key e; key e; key space; key y; key o; key u; key !; wait 50; $(shot draft) press 1 350 800; wait 100; $(shot sent)"
said "sent to +61400111222: See you!" || fail "sent to Anna"
grep -q "	1	+61400111222	See you!	" "$STORE" || fail "kept in her conversation: $(tail -1 "$STORE")"
ok "a text written and sent, into its conversation"

# the caret moved: tapped at the message's start, a word put in front;
# then Left and a letter, before the end's "!"
fresh
run "press 1 200 360; wait 100; press 1 150 800; key S; key e; key e; key space; key y; key o; key u; key !; wait 50; press 1 34 800; key O; key h; key space; key end; key left; key Z; wait 50; $(shot caret) press 1 350 800; wait 100;"
said "sent to +61400111222: Oh See youZ!" || fail "the caret tapped to the start, then Left from the end"
ok "the caret moved, by a tap and by the arrows"

# a message of one line, then two, three... six: every line shows, up to
# five (the box grows), then the last five (at two lines its first hid)
fresh
W="key W; key o; key r; key d; key s; key space; key a; key n; key d; key space; key m; key o; key r; key e; key space;"
run "press 1 200 360; wait 100; press 1 150 800; $W wait 50; $W $W wait 50; $W $W wait 50; $W $W wait 50; $W $W wait 50; $W $W wait 50; $W $W wait 50; $(shot lines)"
for n in 1 2 3 4 5; do
	said "message lines $n, showing $n" || fail "a message of $n lines, all showing"
done
said "message lines 6, showing 5" || fail "six lines: the last five"
ok "a message of one to six lines: each line shows (up to five)"

# six lines, the first out of sight: a finger drawn down the message
# scrolls it back to its first line; a tap at its start, a word there
fresh
run "press 1 200 360; wait 100; press 1 150 800; $W $W $W $W $W $W $W $W $W $W $W $W wait 50; point 1 200 760; pan 1 0 120; wait 50; $(shot lines-scrolled) press 1 34 700; key Y; key o; key space; wait 50; press 1 350 790; wait 100"
grep -q "^sent to +61400111222: Yo Words and more" "$WORK/out" || fail "the message scrolled to its first line, a word put at its start ($(grep -E 'sent|lines' "$WORK/out" | tail -3))"
ok "a message longer than shows: scrolled by a finger, its first line reached"

# a long press on the message being written: the word there chosen, and a
# bar above it (Cut, Copy, Paste, Select all); Copy, then Paste at its end;
# Select all, Cut: nothing left
fresh
run "press 1 200 360; wait 100; press 1 150 800; key H; key i; key space; key t; key h; key e; key r; key e; wait 50; hold 1 40 795; wait 50; $(shot edit-bar) press 1 110 740; wait 50; key end; key space; hold 1 250 800; wait 50; $(shot edit-bar-paste) press 1 50 740; wait 50; hold 1 250 800; wait 50; press 1 305 740; wait 50; press 1 40 740; wait 50"
said "edit bar" || fail "a long press on the message: its bar"
said "copy: Hi there" || fail "Copy: the word chosen copied ($(grep -E 'edit|copy|paste|cut|chose' "$WORK/out" | tail -5))"
said "paste: Hi there Hi" || fail "Paste, at its end"
grep -q "^chose all" "$WORK/out" && grep -qx "cut: " "$WORK/out" || fail "Select all, then Cut: nothing left ($(grep -E 'edit|copy|paste|cut|chose' "$WORK/out" | tail -5))"
ok "a long press on the message: a word chosen; Cut, Copy, Paste and Select all"

# a tap on the caret, where it is: its bar (Paste, Select all); Paste there
fresh
run "press 1 200 360; wait 100; press 1 150 800; key Y; key o; key space; key a; key b; key c; hold 1 40 795; wait 50; press 1 110 740; wait 50; press 1 250 800; wait 50; press 1 250 800; wait 50; $(shot caret-bar) press 1 50 740; wait 50"
grep -q "^paste: Yo abcYo" "$WORK/out" || fail "a tap on the caret: its bar, and Paste there ($(grep -E 'edit|copy|paste|tap' "$WORK/out" | tail -5))"
ok "a tap on the caret: its bar, Paste there"

# on a computer, with no pretend texts: a phone linked over the Wi-Fi (a
# pretend one here, on 127.0.0.1), its address and code typed; then its
# conversations, a text sent through it, and one come told of
if python3 -c "import cryptography" 2>/dev/null; then
	FAKE_RING="$WORK/ring" FAKE_TEXT="$WORK/text" python3 "$HERE/fakephone.py" 123456789 "$WORK/phone.log" &
	PHONE=$!
	sleep 1
	(unset CABBY_MESSAGES; CABBY_GUI_SCRIPT="wait 100; $(shot link) text 127.0.0.1; key tab; text 123456789; key enter; wait 100; $(shot linked) close" timeout 60 "$EXE" >"$WORK/out" 2>&1) || fail "linking: the window"
	said "screen link, conversations 0" || fail "linking: a computer with no phone linked starts at Link your phone ($(head -3 "$WORK/out"))"
	said "join: linked to Fake Phone" || fail "linking: address and code typed, linked ($(grep -E 'join|screen' "$WORK/out"))"
	said "screen list, conversations 1" || fail "linking: the phone's conversations ($(grep screen "$WORK/out"))"
	(unset CABBY_MESSAGES; CABBY_GUI_SCRIPT="wait 100; press 1 200 196; wait 100; text Hi; key enter; pause 1500; wait 3000; close" timeout 60 "$EXE" >"$WORK/out" 2>&1) || fail "linked: the window"
	grep -q "^sms send	+61400111222	Hi" "$WORK/phone.log" || fail "linked: a text sent through the phone ($(tail -3 "$WORK/phone.log"))"
	said "notified +61400111222" || fail "linked: Anna's answer told of ($(tail -4 "$WORK/out"))"
	# in the background (cabmessage --watch), no window: a text come in,
	# and the phone ringing then stopping, told of
	(sleep 2; touch "$WORK/text" "$WORK/ring"; sleep 3; rm -f "$WORK/ring") &
	(unset CABBY_MESSAGES; CABMESSAGE_WATCH_ROUNDS=40 timeout 60 "$EXE" --watch >"$WORK/out" 2>&1) || fail "--watch: it ended badly"
	said "notified +61400111222" || fail "--watch: a text come in, told of ($(cat "$WORK/out"))"
	said "ringing Anna" && said "ringing stopped" || fail "--watch: the phone ringing, told of ($(cat "$WORK/out"))"
	# its notifications clicked (a pretend notification centre, on a bus of
	# the test's own): a text's Reply, CabMessage opened at the
	# conversation; the phone ringing, Decline; a call missed, Call back
	if command -v dbus-daemon >/dev/null; then
		cabby -c "$HERE/notifier.cby" -o "$WORK/notifier" >/dev/null 2>&1
		BUS=$(dbus-daemon --session --fork --print-address=1 --print-pid=3 --address="unix:path=$WORK/bus" 3>"$WORK/bus.pid" </dev/null 2>"$WORK/bus.err")
		# (no bus of its own: with DBUS_SESSION_BUS_ADDRESS empty, they'd
		# find the desktop's, and its notification centre would get them)
		[ -n "$BUS" ] || fail "notifications: the test's own bus didn't start (dbus-daemon said: $(tr '\n' ';' <"$WORK/bus.err"))"
		BUS=${BUS:-unix:path=$WORK/no-bus}
		notified() {   # (the watcher run with the notification centre choosing $1)
			NOTIFIER_CHOOSE=$1 DBUS_SESSION_BUS_ADDRESS=$BUS "$WORK/notifier" "$WORK/notes.log" >"$WORK/notifier-$1.out" 2>&1 &
			NOTES=$!
			sleep 1
			(unset CABBY_MESSAGES; DBUS_SESSION_BUS_ADDRESS=$BUS CABMESSAGE_WATCH_ROUNDS=40 timeout 60 "$EXE" --watch >"$WORK/out" 2>&1)
			kill $NOTES 2>/dev/null
			cp "$WORK/out" "$WORK/watch-$1.out"
		}
		# (what each said, when a notification test fails: the watcher's,
		# the pretend notification centre's, and what it was shown)
		heard() {
			echo "watcher: $(tr '\n' ';' <"$WORK/watch-$1.out" | tail -c 600)"
			echo "notification centre: $(tr '\n' ';' <"$WORK/notifier-$1.out" 2>/dev/null) shown: $(tr '\n' ';' <"$WORK/notes.log")"
		}
		if [ ! -x "$WORK/notifier" ]; then
			fail "notifications: the pretend notification centre didn't build ($(cabby -c "$HERE/notifier.cby" -o "$WORK/notifier" 2>&1 | head -3))"
		fi
		rm -f "$WORK/ring"
		(sleep 2; touch "$WORK/text") &
		notified reply
		grep -q "^shown .*: Anna | Are you free? | default,Open,reply,Reply$" "$WORK/notes.log" || fail "notifications: a text's, with Reply ($(heard reply))"
		said "open cabmessage sms:+61400111222" || fail "notifications: a text's Reply, CabMessage opened at the conversation ($(heard reply))"
		(sleep 2; touch "$WORK/ring"; sleep 3; rm -f "$WORK/ring") &
		notified decline
		grep -q "^incall decline" "$WORK/phone.log" || fail "notifications: the phone ringing, Decline, declined on the phone ($(tail -3 "$WORK/phone.log"); $(heard decline))"
		(sleep 2; touch "$WORK/ring"; sleep 3; rm -f "$WORK/ring") &
		notified call
		grep -q "^shown .*: A call from Anna | Your phone stopped ringing | default,Open,call,Call back,text,Message$" "$WORK/notes.log" || fail "notifications: a call missed, with Call back ($(heard call))"
		grep -q "^calls place	+61400111222" "$WORK/phone.log" || fail "notifications: Call back, a call made on the phone ($(tail -3 "$WORK/phone.log"))"
		kill "$(cat "$WORK/bus.pid")" 2>/dev/null
		ok "its notifications clicked: a text's Reply, Decline, Call back"
	else
		echo "skip notifications clicked (no dbus-daemon)"
	fi
	kill $PHONE 2>/dev/null
	ok "on a computer: a phone linked (address and code), its texts read, one sent through it, an answer told of; in the background too"
else
	echo "skip a phone linked (python3's cryptography isn't here, for a pretend phone)"
fi

# a computer's mouse wheel: the conversations scrolled down, and a long
# conversation scrolled back up to older messages
fresh
for i in $(seq 20 49); do printf '%s\t%s\t+6140000%04d\tHello number %s\t%s\t0\t1\n' "$i" "$i" "$i" "$i" "$((NOW - 9000 - i))" >>"$STORE"; done
for i in $(seq 60 99); do printf '%s\t1\t+61400111222\tLine %s of a long talk\t%s\t%s\t1\n' "$i" "$i" "$((NOW - 1000 + i))" "$((i % 2))" >>"$STORE"; done
run "wheel 1 200 500 -3; wait 50; $(shot wheeled)"
grep -q "^scrolled 180" "$WORK/out" || fail "the wheel down three steps: the conversations scrolled ($(grep scrolled "$WORK/out"))"
run "press 1 200 196; wait 100; wheel 1 200 400 3; wait 50"
grep -q "^scrolled 180" "$WORK/out" || fail "the wheel up three steps: a conversation scrolled back ($(grep -E 'scrolled|open' "$WORK/out"))"
ok "a computer's mouse wheel scrolls the conversations and a conversation"

# found by their words: "guit", Ben's message; tapped, his conversation at it
fresh
run "press 1 150 90; key g; key u; key i; key t; wait 100; $(shot found) press 1 200 180; wait 200; $(shot shown)"
said "found 1" || fail "'guit': one message"
said "open +61400333444 2" && said "showing 5" || fail "the message found, tapped: Ben's conversation, at it"
ok "messages found by their words; one shown in its conversation"

# a new one: +, "Da" (Dad), his contact tapped, the first text sent: a new
# conversation, at the top
fresh
run "press 1 345 783; wait 100; key D; key a; wait 50; $(shot new) press 1 200 140; wait 100; key H; key i; press 1 350 800; wait 100; key escape; wait 200; $(shot list-after)"
said "screen new, contacts 4" || fail "+: the contacts"
said "open +61411222333 new" || fail "Dad, tapped: a new conversation"
said "sent to +61411222333: Hi" || fail "its first text sent"
said "screen list, conversations 5" || fail "a fifth conversation"
ok "a new one: a contact found by name, the first text sent"

# the colours: light, and kept
fresh
run "press 1 356 38; wait 50; press 1 300 176; wait 50; $(shot light)"
grep -q "theme light" "$XDG_CONFIG_HOME/cabmessage/settings" 2>/dev/null || fail "light colours kept"
ok "the colours, light, kept"

# opened, a conversation's texts marked read (Ben's two); the phone's
# messages app offered (it isn't the default), from the colours' card
fresh
run "press 1 200 180; wait 100; key escape; wait 50; press 1 356 38; wait 50; $(shot default-offered) press 1 250 300; wait 50;"
! awk -F'\t' '$3 == "+61400333444" && $6 != "1" && $7 != "1"' "$STORE" | grep -q . || fail "Ben's texts marked read: $(grep 333444 "$STORE")"
said "asked to be the default: false" || fail "Make it CabMessage: asked"
ok "a conversation's texts marked read; asked to be the phone's messages app"

# held: a message's card, Delete (Ben's last); a conversation's, Delete
# (Claire's, the second)
fresh
run "press 1 200 180; wait 100; hold 1 100 715; wait 50; $(shot held-message) press 1 200 712; wait 100; key escape; wait 100; hold 1 200 270; wait 50; $(shot held-convo) press 1 200 712; wait 100;"
said "held message 1" || fail "a message held: its card"
! grep -q "And bring the guitar" "$STORE" || fail "Delete: Ben's last message gone"
said "held convo 1" || fail "a conversation held: its card"
! awk -F'\t' '$3 == "0400777888"' "$STORE" | grep -q . || fail "Delete the conversation: Claire's gone"
ok "a message held and deleted; a conversation held and deleted"

# another app's "text this number" (smsto:): its conversation
fresh
CABBY_MESSAGES=$WORK/store CABBY_GUI_PHONE=390x844 CABBY_GUI_SCRIPT="wait 100; close" timeout 60 "$EXE" "smsto:%2B61400111222" >"$WORK/out" 2>&1 || fail "the window, smsto:"
said "write to +61400111222" && said "open +61400111222 3" || fail "smsto: Anna's conversation"
ok "smsto: a number's conversation"

# on a computer: what's typed comes as text (Shift and all)
fresh
CABBY_MESSAGES=$WORK/store CABBY_GUI_SCRIPT="wait 100; text Dinner; wait 100; close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "the window, on a computer"
said "found 1" || fail "on a computer, typing: found"
ok "on a computer: typed, found"

# no texts to read (a computer with none pretended): Allow
env -u CABBY_MESSAGES CABBY_GUI_PHONE=390x844 CABBY_GUI_SCRIPT="wait 100; $(shot allow) close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "the window, with no texts"
said "screen allow, conversations 0" || fail "Allow, with no texts to read"
ok "no texts to read: Allow"

[ $fails -eq 0 ] && echo "all passed" || echo "$fails failed"
[ $fails -eq 0 ]
