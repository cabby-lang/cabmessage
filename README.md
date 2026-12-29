# CabMessage

A phone's text messages, in [Cabby](https://github.com/cabby-lang/cabby), in Cabpatch's look (the colours and cards of Cabpatch Home).

It can be the phone's **default messages app**. Tap **⋯**, then **Make it CabMessage**, and Android asks you. As the default, it receives your texts first, keeps them, and shows a notification for each one (tap it to open CabMessage). Other apps' "text this number" links open it, and it can answer a call you turn down with a text. Picture messages (MMS) and Google's chat features (RCS) aren't fetched yet, so if you rely on those, keep Google Messages as the default. CabMessage still reads and sends your texts as a companion app.

## Using it

- **The conversations**, newest first: each person's photo (or a coloured circle with their first letter), their name as your contacts have it (or their number), the last words ("You:" if they were yours), when, and how many have come unread.
- **Find a message**: type in the box at the top and the messages with those words show, newest first. Tap one to see it in its conversation.
- **A conversation**: its messages as bubbles, yours on the right, with the day between them and the time under each run. Write in the box at the foot and tap Send (Enter on a computer; Shift+Enter for a new line). A text that didn't go says **Not sent**. Hold a message to copy or delete it, and hold a conversation in the list to delete it (Android lets only the phone's default messages app delete texts).
- **+**, at the bottom: a new message. Type a name or a number in **To**; tap a contact that fits, or **Text** the number typed.
- **⋯**, at the top: the colours, dark, light or the desktop's (the look file Cabsettings sets).
- **Back** goes back to the conversations.
- **Keys**: Up and Down choose a conversation, and Enter opens it; Escape goes back.

The first time, it asks to read and send SMS and to read your contacts (their names and photos). Its settings are kept in `~/.config/cabmessage/settings`.

## Building it

It needs Cabby 1.130.0 or newer (notifications that do something when they're clicked).

## On a computer

CabMessage on a computer shows the texts on your phone, over your Wi-Fi.
On the phone, open CabMessage, tap ⋯, then **Link a computer**: it shows its
address and a code. Type both into CabMessage on the computer, and click
**Link**. The phone keeps a small notification while the link is on (that's
what lets it answer while CabMessage is closed there); the texts never go
through anyone's server, and what goes across your Wi-Fi is locked with a key
only the two of them have. A text come to the phone is told of on the
computer while CabMessage is open there. **Unlink**, in ⋯ on the computer,
or **Forget**, on the phone, ends it.

With CabMessage closed, it can still tell you of texts and calls: on the
computer, tap ⋯, then **Tell me of texts and calls when closed**. That
starts `cabmessage --watch` in the background, now and each time you log
in (as a service of yours, with systemd), and notifications come to your
desktop's notification centre as a text arrives or the phone rings. The
same item turns it off.

Its notifications do something: a text's opens CabMessage at the
conversation (click it, or **Reply**); while the phone rings, **Decline**
turns the call down on the phone (if CabCall is the phone's phone app);
a call missed has **Call back**, which calls them on the phone, and
**Message**. On the phone itself, a text's notification opens its
conversation too, and **Reply** there lets you type the answer in the
notification and send it without opening CabMessage, with **Mark as
read** beside it.

If the phone gets a new address from your router, CabMessage finds it on
the network by itself (only your linked phone can answer it).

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
