"""Moves a cask to the latest GitHub release of its app.

A release is marked "latest" only after a clean VirusTotal check, so the
latest release is the one to offer. The archive is downloaded and its SHA-256
compared with the digest GitHub reports. Prints one "name version" line for
each updated cask.
"""
import hashlib
import json
import os
import pathlib
import re
import sys
import urllib.request

# cask name: (repository with the releases, macOS archive)
CASKS = {
    "noteforce": ("U-Said/NoteForce-releases", "NoteForce-macOS.zip"),
}
ROOT = pathlib.Path(__file__).resolve().parents[2]


def latest_release(repo):
    request = urllib.request.Request(
        f"https://api.github.com/repos/{repo}/releases/latest",
        headers={"Accept": "application/vnd.github+json"},
    )
    if os.environ.get("GH_TOKEN"):
        request.add_header("Authorization", "Bearer " + os.environ["GH_TOKEN"])
    with urllib.request.urlopen(request, timeout=60) as response:
        return json.load(response)


def sha256_of(url):
    digest = hashlib.sha256()
    with urllib.request.urlopen(url, timeout=120) as response:
        while chunk := response.read(1 << 20):
            digest.update(chunk)
    return digest.hexdigest()


def number(version):
    return tuple(int(part) for part in version.split("."))


def update(name, repo, archive):
    cask = ROOT / "Casks" / f"{name}.rb"
    text = cask.read_bytes().decode("utf-8")
    current = re.search(r'^  version "([\d.]+)"$', text, re.M).group(1)

    release = latest_release(repo)
    tag = release["tag_name"]
    if not re.fullmatch(r"v\d+(\.\d+)+", tag):
        sys.exit(f"{name}: unexpected tag {tag!r}")
    version = tag[1:]
    if number(version) <= number(current):
        return

    asset = next((a for a in release["assets"] if a["name"] == archive), None)
    if asset is None:
        sys.exit(f"{name}: {tag} has no {archive}")
    sha256 = sha256_of(asset["browser_download_url"])
    if asset.get("digest") != f"sha256:{sha256}":
        sys.exit(f"{name}: SHA-256 of {archive} does not match GitHub's digest")

    text, versions = re.subn(
        r'^  version "[^"]+"$', f'  version "{version}"', text, flags=re.M)
    text, hashes = re.subn(
        r'^  sha256 "[^"]+"$', f'  sha256 "{sha256}"', text, flags=re.M)
    if (versions, hashes) != (1, 1):
        sys.exit(f"{name}: expected one version and one sha256 line")
    cask.write_bytes(text.encode("utf-8"))
    print(name, version)


for cask_name, source in CASKS.items():
    update(cask_name, *source)
