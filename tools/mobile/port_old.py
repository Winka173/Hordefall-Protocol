"""Copies the earlier game (game/) into the mobile project as mobile/old/ and rewrites its res:// paths.

  python -X utf8 tools/mobile/port_old.py [--force]

The earlier game keeps its scripts at the project root and loads them by res://name. Inside the mobile
project they live one folder down, so every "res://" in a text file becomes "res://old/". Files that
already exist in mobile/old are left alone unless --force is given: after the first copy, mobile/old is
the living version and game/ stays as the archive.
"""
import os, shutil, sys

root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
src, dst = os.path.join(root, "game"), os.path.join(root, "mobile", "old")
force = "--force" in sys.argv
TEXT = (".gd", ".tscn", ".tres", ".gdshader", ".gdshaderinc", ".import")
SKIP = {"project.godot", "export_presets.cfg", "icon.png", "icon.png.import", "startup.png", "startup.png.import"}
# Left out of the mobile copy on 2027-01-02, nothing there asks for them (the mobile game has its own sounds, music and
# bodies): these folders' media, apart from the few files named here. old/audio.gd is a silent stand-in: do not --force it.
MEDIA = (".wav", ".ogg", ".glb", ".jpg", ".png")
LEAN = {"music": (), "soundscape": (), "sounds": ("flyby", "jet", "motor", "rotor", "rain", "gale", "thunder"),
        "bodies": ("hero", "j0", "moves"),
        "art": ("frontier", "hardware", "infected", "lastflight", "motors", "pilot", "shelter", "wilds")}
made = kept = 0
for base, dirs, files in os.walk(src):
    dirs[:] = [d for d in dirs if d not in (".godot", "android", "build")]
    rel = os.path.relpath(base, src)
    os.makedirs(os.path.join(dst, rel), exist_ok=True)
    for f in files:
        if f in SKIP and rel == ".":
            continue
        plain = f[:-7] if f.endswith(".import") else f
        if rel in LEAN and plain.endswith(MEDIA) and plain.rsplit(".", 1)[0] not in LEAN[rel]:
            continue
        a, b = os.path.join(base, f), os.path.join(dst, rel, f)
        if os.path.exists(b) and not force:
            kept += 1
            continue
        if f.endswith(TEXT):
            raw = open(a, "rb").read()
            raw = raw.replace(b"res://", b"res://old/").replace(b"res://old/.godot/", b"res://.godot/")
            open(b, "wb").write(raw)
        else:
            shutil.copyfile(a, b)
        made += 1
print("copied", made, "kept", kept)
