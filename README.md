# CabMessage

A phone's text messages, in [Cabby](https://github.com/cabby-lang/cabby), in Cabpatch's look (the colours and cards of Cabpatch Home).

It's a companion to the phone's own messages app (Google Messages, say): that one stays the phone's default, so it still receives texts first, notifies you of them, and does picture messages and Google's chat features (RCS). CabMessage reads your texts from the phone and sends texts, which Android keeps with the rest. Later it can grow into the phone's default messages app.

## Using it

- **The conversations**, newest first: each person's photo (or a coloured circle with their first letter), their name as your contacts have it (or their number), the last words ("You:" if they were yours), when, and how many have come unread.
- **Find a message**: type in the box at the top and the messages with those words show, newest first. Tap one to see it in its conversation.
- **A conversation**: its messages as bubbles, yours on the right, with the day between them and the time under each run. Write in the box at the foot and tap Send (Enter on a computer; Shift+Enter for a new line). A text that didn't go says **Not sent**. Hold a message to copy it.
- **+**, at the bottom: a new message. Type a name or a number in **To**; tap a contact that fits, or **Text** the number typed.
- **⋯**, at the top: the colours, dark, light or the desktop's (the look file Cabsettings sets).
- **Back** goes back to the conversations.
- **Keys**: Up and Down choose a conversation, and Enter opens it; Escape goes back.

The first time, it asks to read and send SMS and to read your contacts (their names and photos). Its settings are kept in `~/.config/cabmessage/settings`.

## Building it

It needs Cabby 1.118.0 or newer (the messages library).

```sh
make apk                     # cabmessage.apk: put it on the phone
adb install -r cabmessage.apk
```

`make` makes it for a computer too. A computer has no texts, but CabMessage can show pretend ones, to try it: `CABBY_MESSAGES` names a folder with `messages.tsv` and `contacts.tsv` (Cabby's `lib/messages.md` says what's in them; `tests/store` has some).

```sh
make
CABBY_MESSAGES=tests/store CABBY_GUI_PHONE=390x844 ./cabmessage
```

`make check` checks it, and `make test` runs its tests (`tests/run.sh`): its window run by a script with no screen, on pretend texts. CI also runs it in Android's emulator, where a text is sent to the emulator's phone, read, and answered.

## Licence

MIT: see LICENSE.
