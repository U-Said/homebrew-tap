# U-Said Homebrew Tap

Homebrew casks for macOS apps by [U-Said](https://github.com/U-Said).

| Cask | App | Requires |
|---|---|---|
| `dupanel` | [DuPanel](https://dupanel.dev/)<br><sub>Version 4.26.1</sub><!--v:dupanel--><br>A dual-pane file manager with F3-F8 keyboard shortcuts | macOS 13 Ventura or later |
| `fastrevers` | [FastRevers](https://fastrevers.com/)<br><sub>Version 2.2.1</sub><!--v:fastrevers--><br>An RU/EN keyboard layout switcher that fixes words typed in the wrong layout | macOS 11 Big Sur or later, Accessibility permission |
| `noteforce` | [NoteForce](https://noteforce.app/)<br><sub>Version 1.8.3</sub><!--v:noteforce--><br>Colour notes and checklists with sync | macOS 13 Ventura or later |

The apps are universal (Apple Silicon and Intel). They come straight from the
GitHub releases; each cask pins the SHA-256 of the release archive.

## Install

```sh
brew install --cask u-said/tap/dupanel
brew install --cask u-said/tap/fastrevers
brew install --cask u-said/tap/noteforce
```

Since Homebrew 6.0, third-party taps must be trusted. Installing by the full
name (`u-said/tap/<cask>`) trusts only that cask, so nothing else is needed.

To use short names, tap first and trust the casks (or the whole tap):

```sh
brew tap u-said/tap
brew trust --cask u-said/tap/dupanel     # or: brew trust u-said/tap
brew install --cask dupanel
```

In a `Brewfile`:

```ruby
tap "u-said/tap"
cask "u-said/tap/dupanel", trusted: true
cask "u-said/tap/fastrevers", trusted: true
cask "u-said/tap/noteforce", trusted: true
```

## First launch: the apps are not notarized

DuPanel, FastRevers and NoteForce have an ad-hoc code signature only. They are not
signed with an Apple Developer ID and not notarized by Apple. Homebrew marks
every cask download as quarantined, so Gatekeeper checks the app when it is
first opened and refuses to open it.

To allow the app (macOS 15 Sequoia and later, including macOS 26 and 27):

1. Open the app. macOS says it could not verify the app. Click **Done**, not
   **Move to Trash**.
2. Open **System Settings → Privacy & Security** and scroll down to
   **Security**. Next to the message about the app, click **Open** (on some
   versions the button is called **Open Anyway**). The button is shown for
   about an hour after the blocked launch.
3. Click **Open Anyway** and enter your login password.

macOS remembers the decision for this copy of the app. On macOS 14 Sonoma and
earlier you can instead Control-click the app in Finder and choose **Open**.
Apple removed that shortcut in macOS 15.

Alternative, if you trust this download: remove the quarantine flag.

```sh
xattr -dr com.apple.quarantine /Applications/DuPanel.app
xattr -dr com.apple.quarantine /Applications/FastRevers.app
xattr -dr com.apple.quarantine /Applications/NoteForce.app
```

Use the path from your `--appdir` if you install apps elsewhere. If `xattr`
reports `Operation not permitted`, give your terminal **App Management**
permission in **System Settings → Privacy & Security**, or use the steps above.

### After every upgrade

Each new build has a new ad-hoc signature. Homebrew carries your approval over
to the new version only when the signing identity is unchanged, and an ad-hoc
identity changes with every build. So after `brew upgrade` macOS blocks the app
again, and you repeat the steps above. Homebrew warns about this during the
upgrade ("... so macOS may prompt at next launch").

### Why there is no `--no-quarantine`

Homebrew 5.0.0 deprecated `--no-quarantine`, 5.1.0 disabled it and 6.0.0
removed it. Homebrew does not want to offer an easy way around macOS security
features. The official `homebrew/cask` repository requires signed and notarized
apps and disabled casks that fail Gatekeeper on 1 September 2026, which is why
these apps live in this tap. Homebrew's signing audit runs only for official
taps, so installing from this tap works, but macOS still asks you on first
launch.

## FastRevers needs Accessibility

FastRevers reads and retypes keystrokes, so it needs Accessibility access:

1. Open FastRevers (after the Gatekeeper steps above).
2. In **System Settings → Privacy & Security → Accessibility**, turn on
   **FastRevers**. A few seconds later its menu bar icon becomes solid.

macOS ties this permission to the app's signature. After every upgrade, turn
FastRevers off and on again in that list. If that does not help, remove it
with **−** and add it again.

**Open at login** in FastRevers's menu writes
`~/Library/LaunchAgents/io.github.u-said.ls.plist`. It survives upgrades.
`brew uninstall` leaves it in place; turn the option off first, or use
`brew uninstall --zap fastrevers`.

## DuPanel permissions

DuPanel is not sandboxed. macOS may ask once before DuPanel can open Desktop,
Documents, Downloads, removable drives and network volumes. For protected
folders, add DuPanel under **System Settings → Privacy & Security → Full Disk
Access**. On macOS 15 and later, FTP, SFTP or SMB servers on your local network
may need **Local Network** access.

## Update and uninstall

```sh
brew upgrade --cask dupanel fastrevers noteforce
brew uninstall --cask dupanel                 # keeps your settings
brew uninstall --cask --zap dupanel           # also removes settings
```

`--zap` removes:

- DuPanel: `~/Library/Application Support/tj.dupanel` (DuPanel.json:
  bookmarks, saved server profiles without passwords, SSH known hosts, hotkeys,
  window layout), `~/Library/Caches/tj.dupanel`,
  `~/Library/Preferences/tj.dupanel.plist`,
  `~/Library/Saved Application State/tj.dupanel.savedState`.
- FastRevers: the login agent `io.github.u-said.ls`,
  `~/Library/Application Support/FastRevers` (exceptions.txt) and
  `~/Library/Preferences/io.github.u-said.ls.plist`.
- NoteForce: `~/Library/Application Support/com.noteforce.app` (local notes
  and settings), `~/Library/Caches/com.noteforce.app`,
  `~/Library/Preferences/com.noteforce.app.plist`,
  `~/Library/Saved Application State/com.noteforce.app.savedState`. Notes
  synced to your account stay on the server.

## Older macOS and Intel Macs

Since September 2026 Homebrew treats Intel Macs and Apple Silicon Macs on
macOS 11 to 14 as Tier 3 (not supported, may still work). It plans to stop
running on Intel Macs in or after September 2027. The apps themselves are
universal and run on Intel Macs.

## Support

- DuPanel: [issues](https://github.com/U-Said/DuPanel-releases/issues),
  [website](https://dupanel.dev/). DuPanel is free (closed-source freeware).
- FastRevers: [issues](https://github.com/U-Said/FastRevers/issues).
  FastRevers is open source under the MIT License.
- NoteForce: [issues](https://github.com/U-Said/NoteForce-releases/issues),
  [website](https://noteforce.app/).
- Problems with the casks themselves: open an issue in this repository.

## References

- Homebrew 5.0.0 (deprecations, Gatekeeper plan): <https://brew.sh/2025/11/12/homebrew-5.0.0/>
- Homebrew 6.0.0 (tap trust): <https://brew.sh/2026/06/11/homebrew-6.0.0/>
- Tap trust: <https://docs.brew.sh/Tap-Trust>
- Cask trust model and Gatekeeper: <https://docs.brew.sh/Homebrew-Security-and-Supply-Chain>
- Apple, opening an app from an unknown developer: <https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616/mac>
- Apple, Gatekeeper change in macOS Sequoia: <https://developer.apple.com/news/?id=saqachfa>
