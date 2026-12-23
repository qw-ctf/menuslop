"""Loopback QuakeWorld status responders for server browser captures.

Usage: python -I qwfake.py
UDP on 127.0.0.1:27591..27598; each answers status queries with a fictional
server and players, after a delay that stands in for its ping.
"""
import socket
import threading
import time

SERVERS = [
    # port, delay ms, hostname, map, max, mode, status, players (name, frags, top, bottom, team)
    (27591, 9, "Loopback Arena | Duel", "dm6", 2, "1on1", "8 min left",
     [("Vesper", 31, 4, 4, ""), ("Quill", 24, 13, 13, "")]),
    (27592, 22, "Loopback Arena | 4on4 #1", "dm3", 8, "4on4", "12 min left",
     [("Marrow", 54, 4, 4, "red"), ("Tallow", 41, 4, 4, "red"), ("Nettle", 38, 4, 4, "red"), ("Cinder", 29, 4, 4, "red"),
      ("Sorrel", 47, 13, 13, "blue"), ("Wick", 40, 13, 13, "blue"), ("Fennel", 33, 13, 13, "blue"),
      ("Hollow", 25, 13, 13, "blue")]),
    (27593, 34, "Loopback Arena | 2on2", "aerowalk", 4, "2on2", "Countdown",
     [("Oriel", 0, 2, 2, "oak"), ("Brack", 0, 2, 2, "oak"), ("Lumen", 0, 11, 11, "ash")]),
    (27594, 48, "Loopback Arena | FFA", "e1m2", 16, "ffa", "Standby", []),
    (27595, 63, "Loopback Arena | Duel 2", "ztndm3", 2, "1on1", "Standby", [("Tamsin", 0, 0, 0, "")]),
    (27596, 88, "Loopback Arena | CTF", "ctf1", 16, "ctf", "4 min left",
     [("Rook", 6, 4, 4, "red"), ("Pell", 3, 4, 4, "red"), ("Skerry", 9, 13, 13, "blue")]),
    (27597, 120, "Loopback Arena | 4on4 #2", "e1m2", 8, "4on4", "Standby", []),
    (27598, 190, "Loopback Arena | Far Away", "dm4", 8, "2on2", "Standby", [("Drift", 2, 7, 7, "")]),
]


def info(s):
    port, _, host, mp, mx, mode, status, players = s
    kv = [("maxfps", "77"), ("pm_ktjump", "1"), ("*version", "LOOPBACK 1.0"), ("*gamedir", "qw"),
          ("hostname", host), ("map", mp), ("maxclients", str(mx)), ("maxspectators", "4"),
          ("deathmatch", "3" if mode != "ctf" else "1"), ("teamplay", "0" if mode in ("1on1", "ffa") else "2"),
          ("timelimit", "20" if mode == "4on4" else "10"), ("fraglimit", "0"), ("mode", mode), ("status", status)]
    head = "".join("\\%s\\%s" % kv1 for kv1 in kv)
    lines = []
    for i, (name, frags, top, bottom, team) in enumerate(players):
        lines.append('%d %d %d %d "%s" "base" %d %d "%s"' % (i + 1, frags, 12 + i, 20 + i * 3, name, top, bottom, team))
    return ("\xff\xff\xff\xffn" + head + "\n" + "\n".join(lines) + ("\n" if lines else "")).encode("latin-1")


def serve(s):
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.bind(("127.0.0.1", s[0]))
    reply = info(s)
    while True:
        data, addr = sock.recvfrom(2048)
        print(s[0], "from", addr[1], data[:40], flush=True)
        if not data.startswith(b"\xff\xff\xff\xff"):
            continue
        body = data[4:].lstrip()
        if body.startswith(b"status") or body.startswith(b"getinfo") or body.startswith(b"getstatus"):
            time.sleep(s[1] / 1000.0)
            sock.sendto(reply, addr)
        elif body.startswith(b"ping") or body.startswith(b"k"):
            time.sleep(s[1] / 1000.0)
            sock.sendto(b"\xff\xff\xff\xffl", addr)


def master():
    # a QuakeWorld master on 27600: any query gets the list of the servers above
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.bind(("127.0.0.1", 27600))
    reply = b"\xff\xff\xff\xffd\n" + b"".join(bytes([127, 0, 0, 1]) + s[0].to_bytes(2, "big") for s in SERVERS)
    while True:
        data, addr = sock.recvfrom(2048)
        print("master from", addr[1], data[:40], flush=True)
        sock.sendto(reply, addr)


threading.Thread(target=master, daemon=True).start()
for s in SERVERS:
    threading.Thread(target=serve, args=(s,), daemon=True).start()
print("qwfake ready", flush=True)
while True:
    time.sleep(3600)
