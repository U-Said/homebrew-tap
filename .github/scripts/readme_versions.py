"""Writes the current version of each app under its name in README.md.

README marks each place as <sub>Version X</sub><!--v:APP-->, where APP is the
cask token (Casks/APP.rb) or the Scoop manifest name (bucket/APP.json).
Run from the repository root. Prints "changed" when README.md was rewritten.
"""
import json
import pathlib
import re
import sys


def version_of(app):
    cask = pathlib.Path("Casks", app + ".rb")
    if cask.exists():
        m = re.search(r'^\s*version "([^"]+)"', cask.read_text(encoding="utf-8"), re.M)
        return m.group(1) if m else None
    manifest = pathlib.Path("bucket", app + ".json")
    if manifest.exists():
        return json.loads(manifest.read_text(encoding="utf-8")).get("version")
    return None


def main():
    readme = pathlib.Path("README.md")
    text = readme.read_bytes().decode("utf-8")
    missing = []

    def fill(m):
        v = version_of(m.group(2))
        if not v:
            missing.append(m.group(2))
            return m.group(0)
        return "<sub>Version " + v + "</sub><!--v:" + m.group(2) + "-->"

    new = re.sub(r"<sub>Version ([^<]*)</sub><!--v:([\w-]+)-->", fill, text)
    if missing:
        sys.exit("no version for: " + ", ".join(missing))
    if new != text:
        readme.write_bytes(new.encode("utf-8"))
        print("changed")


main()
