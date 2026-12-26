cask "noteforce" do
  version "1.8.2"
  sha256 "86059b3db0743bad2ebccc67b5440e7ecde0b8991275ac0cfceeab6b0a75d70c"

  url "https://github.com/U-Said/NoteForce-releases/releases/download/v#{version}/NoteForce-macOS.zip"
  name "NoteForce"
  desc "Colour notes and checklists with sync"
  homepage "https://noteforce.app/"

  # One version for all systems; a release is marked latest only after
  # a clean VirusTotal check, so follow the latest release.
  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "NoteForce.app"

  zap trash: [
    "~/Library/Application Support/com.noteforce.app",
    "~/Library/Caches/com.noteforce.app",
    "~/Library/Preferences/com.noteforce.app.plist",
    "~/Library/Saved Application State/com.noteforce.app.savedState",
  ]

  caveats <<~EOS
    NoteForce is not notarized by Apple (it has an ad-hoc signature only), so
    macOS blocks its first launch, and again after every upgrade. To allow it:
      1. Open NoteForce and click "Done" in the warning.
      2. In System Settings → Privacy & Security → Security, click "Open"
         next to the NoteForce message (shown for about an hour),
         then "Open Anyway", and enter your login password.
    On macOS 14 and earlier you can Control-click NoteForce.app and choose Open.

    If you trust this download, removing the quarantine flag also works:
      xattr -dr com.apple.quarantine "#{appdir}/NoteForce.app"
  EOS
end
