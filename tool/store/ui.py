"""Tiny emulator driver: find a node by its text / content-desc (the
Flutter semantics label) via uiautomator and act on it.

  python ui.py tap "Continue"          tap the first node containing it
  python ui.py tapx "Edit" 2           tap the 2nd match (1-based)
  python ui.py wait "Your vault"       wait up to 20 s for it
  python ui.py has "Unlock"            exit 0 if present
  python ui.py list                    print every labelled node
  python ui.py shot name               screenshot to shots/name.png
  python ui.py push file               push a file to Pictures and scan it
"""
import os
import re
import subprocess
import sys
import time
import pathlib

ADB = os.path.expanduser(r"~\AppData\Local\Android\Sdk\platform-tools\adb.exe")
S = ["-s", "emulator-5554"]
HERE = pathlib.Path(__file__).parent
SHOTS = HERE / "shots"
SHOTS.mkdir(exist_ok=True)


def adb(*args, capture=False):
    cmd = [ADB, *S, *args]
    if capture:
        return subprocess.run(cmd, capture_output=True).stdout
    subprocess.run(cmd, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def nodes():
    adb("shell", "uiautomator", "dump", "/sdcard/u.xml")
    xml = adb("shell", "cat", "/sdcard/u.xml", capture=True).decode("utf-8", "replace")
    out = []
    for m in re.finditer(r"<node ([^>]*?)/?>", xml):
        attrs = dict(re.findall(r'(\S+?)="([^"]*)"', m.group(1)))
        label = (attrs.get("text") or "") + "|" + (attrs.get("content-desc") or "") + "|" + (attrs.get("hint") or "")
        b = re.findall(r"\d+", attrs.get("bounds", ""))
        if len(b) == 4:
            x0, y0, x1, y1 = map(int, b)
            out.append((label, (x0 + x1) // 2, (y0 + y1) // 2, attrs))
    return out


def find(text, nth=1):
    hits = [n for n in nodes() if text.lower() in n[0].lower()]
    return hits[nth - 1] if len(hits) >= nth else None


def main():
    cmd = sys.argv[1]
    if cmd in ("tap", "tapx"):
        nth = int(sys.argv[3]) if cmd == "tapx" else 1
        for _ in range(20):
            n = find(sys.argv[2], nth)
            if n:
                adb("shell", "input", "tap", str(n[1]), str(n[2]))
                return
            time.sleep(1)
        sys.exit(f"not found: {sys.argv[2]}")
    if cmd == "wait":
        for _ in range(int(sys.argv[3]) if len(sys.argv) > 3 else 20):
            if find(sys.argv[2]):
                return
            time.sleep(1)
        sys.exit(f"timeout: {sys.argv[2]}")
    if cmd == "has":
        sys.exit(0 if find(sys.argv[2]) else 1)
    if cmd == "list":
        for label, x, y, a in nodes():
            if label.strip("|"):
                print(x, y, label.replace("\n", " ")[:90])
        return
    if cmd == "shot":
        png = adb("exec-out", "screencap", "-p", capture=True)
        (SHOTS / f"{sys.argv[2]}.png").write_bytes(png)
        return
    if cmd == "push":
        src = pathlib.Path(sys.argv[2])
        dst = f"/sdcard/Pictures/{src.name}"
        adb("push", str(src), dst)
        adb("shell", "touch", dst)
        adb("shell", "am", "broadcast", "-a", "android.intent.action.MEDIA_SCANNER_SCAN_FILE", "-d", f"file://{dst}")
        time.sleep(1.5)
        return
    sys.exit("unknown command")


if __name__ == "__main__":
    main()
