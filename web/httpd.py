"""Loopback HTTP and HTTPS test server for the menu web requests.

Usage: python -I httpd.py <dir for the log and hubdemo.mvd>
HTTP on 127.0.0.1:27690 only (a copy for the neo menu; fictional Hub rows).
"""
import http.server
import json
import os
import socketserver
import ssl
import sys
import threading
import time
import urllib.parse
import gzip
import hashlib
import zlib

OUT = sys.argv[1]
LOG = os.path.join(OUT, "httpd.log")
PAT = b"0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXY"  # 61 bytes
lock = threading.Lock()
bombs = {}


def bomb(mib):
    # mib MiB of zeros in gzip, made once
    with lock:
        if mib not in bombs:
            z = zlib.compressobj(9, zlib.DEFLATED, 31)
            chunk = bytes(1 << 20)
            parts = [z.compress(chunk) for _ in range(mib)]
            parts.append(z.flush())
            bombs[mib] = b"".join(parts)
        return bombs[mib]


BINPAT = bytes((i * 37 + 11) & 255 for i in range(256))


def binbody(n):
    # bytes with a NUL every 256, the first at 145
    return (BINPAT * (n // 256 + 1))[:n]


HUBDEMO = os.path.join(OUT, "hubdemo.mvd")


def hubdemo():
    with open(HUBDEMO, "rb") as f:
        return f.read()


def hubshas():
    d = hubdemo()
    return {
        "enc": hashlib.sha256(d).hexdigest(),
        "raw": hashlib.sha256(d + b"raw").hexdigest(),
        "missing": hashlib.sha256(d + b"missing").hexdigest(),
        "slow": hashlib.sha256(d + b"slow").hexdigest(),
    }


def hubrows():
    sha = hubshas()
    rows = []
    fake = [
        ("enc", "1on1", "dm6", [("Vesper", 31), ("Quill", 24)], [], 9),
        ("raw", "4on4", "dm3", [], [("red", 212), ("blue", 187)], 47),
        ("enc", "2on2", "aerowalk", [], [("oak", 96), ("ash", 101)], 130),
        ("missing", "1on1", "ztndm3", [("Marrow", 18), ("Tallow", 22)], [], 260),
        ("none", "ctf", "ctf1", [], [("red", 9), ("blue", 5)], 600),
        ("enc", "wipeout", "e1m2", [], [("dawn", 4), ("dusk", 6)], 1500),
        ("slow", "4on4", "e1m2", [], [("mint", 166), ("rust", 171)], 1700),
        ("enc", "1on1", "aerowalk", [("Nettle", 27), ("Cinder", 27)], [], 2900),
        ("raw", "2on2", "dm4", [], [("fox", 88), ("owl", 64)], 4300),
        ("enc", "4on4", "schloss", [], [("gold", 140), ("teal", 151)], 7000),
    ]
    for i, (kind, mode, mp, players, teams, ago) in enumerate(fake):
        ts = time.strftime("%Y-%m-%dT%H:%M:%S+00:00", time.gmtime(time.time() - ago * 60))
        rows.append({"id": 1000 + i, "timestamp": ts, "mode": mode, "matchtag": "loopback" if i % 3 == 0 else "",
                     "map": mp, "teams": [{"name": n, "frags": f} for n, f in teams],
                     "players": [{"name": n, "frags": f} for n, f in players],
                     "demo_sha256": sha.get(kind), "server_hostname": "loopback arena %d" % (i + 1)})
    return rows

def body(n):
    reps = n // len(PAT) + 1
    return (PAT * reps)[:n]


def log(entry):
    entry["t"] = round(time.time(), 3)
    with lock:
        with open(LOG, "a", encoding="utf-8") as f:
            f.write(json.dumps(entry) + "\n")


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, fmt, *args):
        pass

    def send_body(self, code, data, ctype="text/plain", extra=None):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        for k, v in (extra or {}).items():
            self.send_header(k, v)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    def handle_any(self):
        n = int(self.headers.get("Content-Length") or 0)
        reqbody = self.rfile.read(n) if n else b""
        u = urllib.parse.urlsplit(self.path)
        q = urllib.parse.parse_qs(u.query, keep_blank_values=True)
        parts = u.path.strip("/").split("/")
        log({"port": self.server.server_address[1], "method": self.command, "path": self.path[:200],
             "pathlen": len(self.path), "headers": dict(self.headers.items()), "bodylen": len(reqbody),
             "body": reqbody[:200].decode("latin-1")})
        try:
            self.route(parts, q, reqbody)
        except (BrokenPipeError, ConnectionResetError, ConnectionAbortedError) as e:
            log({"event": "client gone", "path": self.path[:200], "error": type(e).__name__})

    def route(self, parts, q, reqbody):
        what = parts[0]
        arg = parts[1] if len(parts) > 1 else ""
        if what == "len":
            self.send_body(200, body(int(arg)))
        elif what == "status":
            self.send_body(int(arg), b"status " + arg.encode() + b" body")
        elif what == "redir":
            to = q.get("to", ["/len/10"])[0]
            self.send_body(int(arg), b"redirect body", extra={"Location": to})
        elif what == "chain":
            left = int(arg)
            if left > 0:
                self.send_body(302, b"", extra={"Location": "/chain/%d" % (left - 1)})
            else:
                self.send_body(200, b"chain end")
        elif what == "chunked":
            data = body(int(arg))
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.send_header("Transfer-Encoding", "chunked")
            self.end_headers()
            for i in range(0, len(data), 4096):
                c = data[i:i + 4096]
                self.wfile.write(b"%x\r\n" % len(c) + c + b"\r\n")
            self.wfile.write(b"0\r\n\r\n")
        elif what == "nul":
            self.send_body(200, b"abc\x00def")
        elif what == "echo":
            ctype = self.headers.get("Content-Type", "<none>")
            self.send_body(200, self.command.encode() + b"|" + ctype.encode("latin-1") + b"|" + reqbody)
        elif what == "headers":
            self.send_body(200, "\n".join("%s: %s" % kv for kv in self.headers.items()).encode("latin-1"))
        elif what == "delay":
            time.sleep(float(arg))
            self.send_body(200, b"delayed " + arg.encode())
        elif what == "stall":
            time.sleep(float(arg or 600))
            self.close_connection = True
        elif what == "big":
            n = int(arg)
            self.send_response(200)
            self.send_header("Content-Type", "application/octet-stream")
            self.send_header("Content-Length", str(n))
            self.end_headers()
            chunk = body(1 << 20)
            sent = 0
            while sent < n:
                c = chunk[:min(len(chunk), n - sent)]
                self.wfile.write(c)
                sent += len(c)
            log({"event": "big sent", "bytes": sent})
        elif what == "drip":
            n = int(arg)
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.send_header("Content-Length", str(n))
            self.end_headers()
            for i in range(n):
                self.wfile.write(body(n)[i:i + 1])
                self.wfile.flush()
                time.sleep(0.1)
        elif what == "partial":
            n = int(arg)
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.send_header("Content-Length", str(n))
            self.end_headers()
            self.wfile.write(body(n // 2))
            self.wfile.flush()
            self.close_connection = True
        elif what == "gz":
            self.send_body(200, gzip.compress(body(int(arg))), extra={"Content-Encoding": "gzip"})
        elif what == "gzraw":
            self.send_body(200, gzip.compress(body(int(arg))), ctype="application/gzip")
        elif what == "gzbomb":
            data = bomb(int(arg))
            log({"event": "gzbomb", "mib": int(arg), "encoded": len(data)})
            self.send_body(200, data, extra={"Content-Encoding": "gzip"})
        elif what == "gzbad":
            self.send_body(200, b"this is not gzip data at all", extra={"Content-Encoding": "gzip"})
        elif what == "bin":
            self.send_body(200, binbody(int(arg)), ctype="application/octet-stream")
        elif what == "hub":
            self.send_body(200, json.dumps(hubrows()).encode(), ctype="application/json")
        elif what == "demo":
            sha = hubshas()
            name = parts[2] if len(parts) > 2 else ""
            gz = gzip.compress(hubdemo())
            if name == sha["enc"] + ".mvd.gz" and arg == sha["enc"][:3]:
                self.send_body(200, gz, ctype="application/octet-stream", extra={"Content-Encoding": "gzip"})
            elif name == sha["slow"] + ".mvd.gz" and arg == sha["slow"][:3]:
                time.sleep(4)
                self.send_body(200, gz, ctype="application/octet-stream", extra={"Content-Encoding": "gzip"})
            elif name == sha["raw"] + ".mvd.gz" and arg == sha["raw"][:3]:
                self.send_body(200, gz, ctype="application/octet-stream")
            else:
                self.send_body(404, b"no such demo")
        elif what == "close":
            self.close_connection = True
        else:
            self.send_body(404, b"no such test path")

    do_GET = handle_any
    do_POST = handle_any
    do_HEAD = handle_any
    do_PUT = handle_any


class Server(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = False


def main():
    plain = Server(("127.0.0.1", 27690), Handler)
    log({"event": "start"})
    print("httpd ready", flush=True)
    plain.serve_forever()


main()
