# fakephone.py -- a pretend phone for the tests: its link (Cabby's
# CabbyLink, the phonelink library's other end) on 127.0.0.1, a texts' and
# a calls' few answers, each request written to the log given. Its locking
# is the phone's: secrets.lock (PBKDF2, AES-256-GCM) for the key, given
# while linking; secrets.lock_with_key for each request and answer.
#   python3 fakephone.py CODE LOG
import socket, base64, os, threading, time, sys
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.pbkdf2 import PBKDF2HMAC
from cryptography.hazmat.primitives import hashes
CODE = sys.argv[1] if len(sys.argv) > 1 else "123456789"
KEY = os.urandom(32)
def lock_key(t, k):
    n = os.urandom(12); return base64.b64encode(b"CBK1" + n + AESGCM(k).encrypt(n, t.encode(), None)).decode()
def unlock_key(s, k):
    b = base64.b64decode(s)
    if b[:4] != b"CBK1": return None
    try: return AESGCM(k).decrypt(b[4:16], b[16:], None).decode()
    except Exception: return None
def lock_pw(t, pw):
    salt = os.urandom(16); n = os.urandom(12)
    k = PBKDF2HMAC(hashes.SHA256(), 32, salt, 200000).derive(pw.encode())
    return base64.b64encode(b"CBY1" + salt + n + AESGCM(k).encrypt(n, t.encode(), None)).decode()
ANS = {"link name": "Fake Phone", "sms conversations": "7\t+61400111222\tAnna\t\tHi there\t1767000000\t1\t0",
       "sms thread": "1\t7\t+61400111222\tHi there\t1767000000\t0\t0", "sms changed": "5", "calls ringing": "+61400111222\tAnna",
       "sms contacts": "Anna\t+61400111222\t", "calls recent": "", "sms send": "1", "calls place": "1"}
LOG = open(sys.argv[2] if len(sys.argv) > 2 else "/dev/null", "a")
def serve(c):
    f = c.makefile("rwb")
    for line in f:
        line = line.decode().strip()
        if line.startswith("PAIR "):
            out = "KEY " + lock_pw(base64.b64encode(KEY).decode(), CODE)
        else:
            got = unlock_key(line, KEY)
            if got is None: out = "NO"
            else:
                t, i, what, arg = (got.split("\t", 3) + [""])[:4]
                LOG.write(f"{what}\t{arg}\n"); LOG.flush()
                # (files named in $FAKE_RING and $FAKE_TEXT, there: the phone
                # ringing, Anna calling; and a text come from her)
                if what == "calls ringing":
                    ANS[what] = "+61400111222\tAnna" if os.path.exists(os.environ.get("FAKE_RING", "/nonexistent")) else ""
                if what in ("sms changed", "sms conversations") and os.path.exists(os.environ.get("FAKE_TEXT", "/nonexistent")):
                    # (a new one each time the file's touched: its time, the text's)
                    m = int(os.path.getmtime(os.environ["FAKE_TEXT"]))
                    ANS["sms changed"] = str(10 + m)
                    ANS["sms conversations"] = "7\t+61400111222\tAnna\t\tAre you free?\t" + str(m) + "\t3\t0"
                out = lock_key(i + "\t" + ANS.get(what, ""), KEY)
                if what == "sms send":
                    # (a text sent: Anna answers it, a moment later)
                    def answer():
                        ANS["sms changed"] = "6"
                        ANS["sms conversations"] = "7\t+61400111222\tAnna\t\tGot it\t1767000100\t2\t0"
                    threading.Timer(1.0, answer).start()
        f.write((out + "\n").encode()); f.flush()
    c.close()
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.bind(("127.0.0.1", 47913)); s.listen()
while True:
    c, _ = s.accept(); threading.Thread(target=serve, args=(c,), daemon=True).start()
