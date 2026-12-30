# CabMessage: a phone's text messages, in Cabby.
#
#   make            cabmessage, compiled (on a computer: pretend texts, from
#                   $CABBY_MESSAGES; the messages library says how)
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its window run by a script with
#                   no screen, on pretend texts
#   make apk        cabmessage.apk, the Android app (Cabby's android/README.md
#                   says what that needs)
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#
# Needs Cabby 1.123.1 or newer (a message's caret moved; a phone's letters as they're typed).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabmessage

cabmessage: $(SOURCES)
	$(CABBY) -c src/cabmessage.cby -o $@

apk: cabmessage.apk

cabmessage.apk: $(SOURCES)
	$(CABBY) -c src/cabmessage.cby --android --app-name CabMessage --app-id org.cabby.cabmessage --app-sms --app-link -o $@

check:
	$(CABBY) --check src/cabmessage.cby
	$(CABBY) --style $(SOURCES)

test: cabmessage
	tests/run.sh ./cabmessage

install: cabmessage
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabmessage $(DESTDIR)$(PREFIX)/bin/cabmessage
	install -m 644 cabmessage.desktop $(DESTDIR)$(PREFIX)/share/applications/cabmessage.desktop
	install -m 644 data/cabmessage.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabmessage.svg

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabmessage $(DESTDIR)$(PREFIX)/share/applications/cabmessage.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabmessage.svg

.PHONY: all apk check test install uninstall clean

clean:
	rm -f cabmessage cabmessage.apk
	rm -rf shots

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabmessage cabmessage.apk: $(CABBY_BUILT)
