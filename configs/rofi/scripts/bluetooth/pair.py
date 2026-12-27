#!/usr/bin/env python3
"""Pair, trust and connect a Bluetooth device in one interactive session.

A one-shot `bluetoothctl pair` runs non-interactively, does not register
its own agent, and BlueZ falls back to NoInputNoOutput. Phones then show a
pairing prompt that cannot be confirmed and fail with "incorrect PIN".

This helper keeps a DisplayYesNo agent alive in a PTY, answers SSP
confirmation prompts, and runs pair -> trust -> connect in that same
session.

Usage: pair.py <MAC> [label]
Exit:  0 when connected, 1 on failure.
"""

import codecs
import fcntl
import os
import pty
import re
import select
import shutil
import struct
import subprocess
import sys
import termios
import time

ANSI = re.compile(r"\x1b\[[0-9;?]*[ -/]*[@-~]")
PROMPT = re.compile(r"^.*\]>\s*")
CONFIRM = re.compile(r"\(yes/no\)\s*[:?]")
PASSKEY = re.compile(r"\[agent\]\s+(?:Passkey|PIN code):\s*([0-9A-Za-z]+)")
INPUT_PROMPT = re.compile(
    r"\[agent\]\s+Enter (?:PIN code|passkey\b[^:\n]*):", re.IGNORECASE
)
NOT_AVAILABLE = re.compile(r"Device ([0-9A-Fa-f:]{17}) not available")


def clean(line: str) -> str:
    visible = line.rstrip("\r").rsplit("\r", 1)[-1]
    return PROMPT.sub("", ANSI.sub("", visible)).strip()


def notify(message: str) -> None:
    if shutil.which("notify-send"):
        try:
            subprocess.run(
                ["notify-send", "-a", "rofi", "Bluetooth", message],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                timeout=3,
                check=False,
            )
        except Exception:
            pass


def main() -> int:
    if len(sys.argv) < 2:
        print("usage: pair.py <MAC> [label]", file=sys.stderr)
        return 2
    addr = sys.argv[1]
    label = sys.argv[2] if len(sys.argv) > 2 else addr

    master_fd, slave_fd = pty.openpty()
    env = dict(os.environ)
    env["INPUTRC"] = "/dev/null"
    try:
        fcntl.ioctl(
            slave_fd, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 256, 0, 0)
        )
        proc = subprocess.Popen(
            ["bluetoothctl", "--agent", "DisplayYesNo"],
            stdin=slave_fd,
            stdout=slave_fd,
            stderr=slave_fd,
            env=env,
            close_fds=True,
        )
    except BaseException:
        os.close(master_fd)
        os.close(slave_fd)
        raise
    os.close(slave_fd)

    def send(command: str) -> None:
        try:
            os.write(master_fd, (command + "\n").encode("utf-8"))
        except OSError:
            pass

    decoder = codecs.getincrementaldecoder("utf-8")("replace")
    buf = ""
    stage = "agent"
    deadline = time.monotonic() + 8.0
    retry_at = None
    not_available = 0
    shown_code = ""
    result = 1

    try:
        while True:
            now = time.monotonic()
            if retry_at is not None and now >= retry_at:
                retry_at = None
                send(f"pair {addr}")
            if now >= deadline:
                break
            wait = min(0.2, deadline - now)
            if retry_at is not None:
                wait = min(wait, max(0.01, retry_at - now))
            ready, _, _ = select.select([master_fd], [], [], wait)
            if not ready:
                if proc.poll() is not None:
                    break
                continue
            try:
                raw = os.read(master_fd, 4096)
            except OSError:
                break
            if not raw:
                break
            buf += decoder.decode(raw)
            *lines, buf = buf.split("\n")

            for raw_line in lines:
                line = clean(raw_line)
                if not line:
                    continue

                if stage == "agent":
                    if "Agent registered" in line:
                        send(f"pair {addr}")
                        stage = "pair"
                        deadline = time.monotonic() + 25.0
                    elif line.startswith("Failed to "):
                        return 1
                    continue

                if stage == "pair":
                    code = PASSKEY.search(line)
                    if code:
                        shown = code.group(1)
                        if shown != shown_code:
                            shown_code = shown
                            notify(f"Код на {label}: {shown}")
                    if "Pairing successful" in line or "is already paired" in line:
                        send(f"trust {addr}")
                        stage = "trust"
                        deadline = time.monotonic() + 10.0
                    elif NOT_AVAILABLE.search(line):
                        not_available += 1
                        if not_available > 4:
                            break
                        retry_at = time.monotonic() + 0.3
                    elif line.startswith("Failed to pair"):
                        return 1
                    elif INPUT_PROMPT.search(line):
                        # We cannot type a PIN from the rofi menu.
                        send(f"cancel-pairing {addr}")
                        return 1
                    continue

                if stage == "trust":
                    if "succeeded" in line:
                        send(f"connect {addr}")
                        stage = "connect"
                        deadline = time.monotonic() + 20.0
                    elif line.startswith("Failed to "):
                        return 1
                    continue

                if stage == "connect":
                    if "Connection successful" in line or "AlreadyConnected" in line:
                        result = 0
                        stage = "done"
                        break
                    if line.startswith("Failed to connect"):
                        return 1
                    continue

            if stage in ("pair", "connect") and result == 1:
                tail = clean(buf)
                if CONFIRM.search(tail):
                    send("yes")
                    buf = ""
                elif stage == "pair" and INPUT_PROMPT.search(tail):
                    send(f"cancel-pairing {addr}")
                    return 1
            if stage == "done":
                break

        return result
    finally:
        if proc.poll() is None:
            try:
                send("quit")
            except Exception:
                pass
        os.close(master_fd)
        try:
            proc.wait(timeout=2)
        except Exception:
            proc.terminate()
            try:
                proc.wait(timeout=2)
            except Exception:
                proc.kill()


if __name__ == "__main__":
    raise SystemExit(main())
