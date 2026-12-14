#!/usr/bin/env python3
"""Bounded loopback-only benchmark for a private MUMPS.IO instance.
External measurement client; not part of the production application runtime.
"""
import argparse
import base64
import concurrent.futures
import hashlib
import http.client
import json
import math
import os
import platform
import socket
import struct
import time
from collections import Counter

HOST = "127.0.0.1"
LIMIT = 262144
WORKLOADS = {
    "text": ("/examples/live/hello", b"Hello from MUMPS!"),
    "ssr": ("/examples/live/blog", b"MUMPS on the web"),
    "json": ("/examples/live/rest", b"Notebook"),
}

def http_sample(port, workload):
    path, marker = WORKLOADS[workload]
    conn = http.client.HTTPConnection(HOST, port, timeout=8)
    try:
        conn.request("GET", path, headers={"Connection": "close", "Accept-Encoding": "identity"})
        with conn.getresponse() as response:
            body = response.read(LIMIT + 1)
            if response.status != 200 or len(body) > LIMIT or marker not in body:
                raise ValueError("unexpected HTTP status, size or fixture")
            if workload == "json":
                obj = json.loads(body)
                if not isinstance(obj, dict):
                    raise ValueError("unexpected JSON object")
    finally:
        conn.close()

def exact(stream, size):
    data = stream.read(size)
    if len(data) != size:
        raise ValueError("short WebSocket read")
    return data

def frame(stream):
    first, second = exact(stream, 2)
    if first & 0x70 or not first & 0x80 or second & 0x80:
        raise ValueError("unexpected WebSocket frame flags")
    n = second & 127
    if n == 126:
        n = struct.unpack("!H", exact(stream, 2))[0]
    elif n == 127:
        n = struct.unpack("!Q", exact(stream, 8))[0]
    if n > 1024:
        raise ValueError("oversized WebSocket response")
    return first & 15, exact(stream, n)

def send_masked(sock, opcode, payload):
    mask = os.urandom(4)
    sock.sendall(bytes([0x80 | opcode, 0x80 | len(payload)]) + mask
                 + bytes(b ^ mask[i % 4] for i, b in enumerate(payload)))

def ws_sample(port):
    key = base64.b64encode(os.urandom(16)).decode("ascii")
    accept = base64.b64encode(hashlib.sha1(
        (key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11").encode("ascii")
    ).digest()).decode("ascii")
    host = f"{HOST}:{port}"
    with socket.create_connection((HOST, port), timeout=8) as sock:
        sock.settimeout(8)
        request = (
            f"GET /lab/socket HTTP/1.1\r\nHost: {host}\r\n"
            "Upgrade: websocket\r\nConnection: Upgrade\r\n"
            f"Sec-WebSocket-Key: {key}\r\nSec-WebSocket-Version: 13\r\n"
            f"Origin: http://{host}\r\n\r\n"
        )
        sock.sendall(request.encode("ascii"))
        with sock.makefile("rb") as stream:
            status = stream.readline(4097).split()
            if len(status) < 2 or status[1] != b"101":
                raise ValueError("WebSocket upgrade rejected")
            headers = {}
            for _ in range(64):
                line = stream.readline(4097)
                if line == b"\r\n":
                    break
                if not line or len(line) > 4096 or b":" not in line:
                    raise ValueError("invalid upgrade header")
                name, value = line.decode("ascii").split(":", 1)
                headers[name.lower()] = value.strip()
            else:
                raise ValueError("too many upgrade headers")
            if (headers.get("sec-websocket-accept") != accept
                or headers.get("upgrade", "").lower() != "websocket"
                or "upgrade" not in [x.strip().lower() for x in headers.get("connection", "").split(",")]):
                raise ValueError("invalid upgrade response")
            send_masked(sock, 1, b"ping")
            if frame(stream) != (1, b"pong from MIOWS"):
                raise ValueError("unexpected WebSocket message")
            opcode, payload = frame(stream)
            if opcode != 8 or len(payload) < 2 or payload[:2] != b"\x03\xe8":
                raise ValueError("expected normal WebSocket close")

def sample(port, workload):
    start = time.perf_counter()
    try:
        if workload == "websocket":
            ws_sample(port)
        else:
            http_sample(port, workload)
        return (time.perf_counter() - start) * 1000, None
    except (OSError, ValueError, http.client.HTTPException) as exc:
        return None, type(exc).__name__ + ": " + str(exc)[:120]

def percentile(values, fraction):
    return round(values[max(0, math.ceil(len(values) * fraction) - 1)], 3) if values else None

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workload", choices=[*WORKLOADS, "websocket"], required=True)
    parser.add_argument("--requests", type=int, default=100)
    parser.add_argument("--workers", type=int, default=1)
    parser.add_argument("--port", type=int, default=9080)
    args = parser.parse_args()
    if not 1 <= args.requests <= 1000 or not 1 <= args.workers <= min(8, args.requests) or not 1 <= args.port <= 65535:
        parser.error("requests 1..1000, workers 1..min(8, requests), port 1..65535")
    # Fail fast if the fixed fixture is not available; exclude preflight from timing.
    _, error = sample(args.port, args.workload)
    if error:
        print(json.dumps({"preflight": "failed", "error": error}, indent=2))
        return 1
    start = time.perf_counter()
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
        results = list(pool.map(lambda _: sample(args.port, args.workload), range(args.requests)))
    wall = time.perf_counter() - start
    values = sorted(latency for latency, err in results if err is None)
    errors = Counter(err for _, err in results if err is not None)
    report = {
        "target": f"{HOST}:{args.port}", "workload": args.workload,
        "connection_policy": "new connection per sample", "preflight_requests": 1,
        "requests": args.requests, "workers": args.workers, "success": len(values),
        "failed": args.requests - len(values), "errors": dict(errors),
        "wall_seconds": round(wall, 6),
        "successful_requests_per_second": round(len(values) / wall, 3),
        "latency_ms_success_only": {f"p{p}": percentile(values, p / 100) for p in (50, 95, 99)},
        "client_platform": platform.platform(), "client_python": platform.python_version(),
        "note": "Record actual server revision, runtime, hardware, cache state and configuration separately."
    }
    print(json.dumps(report, indent=2))
    return 1 if errors else 0

if __name__ == "__main__":
    raise SystemExit(main())
