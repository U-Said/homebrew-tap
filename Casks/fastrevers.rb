cask "fastrevers" do
  version "2.2.1"
  sha256 "2d9f8751e9f03840f8507e8e376dee953c2af1f25f1e9a867677ff60022eb7e1"

  url "https://github.com/U-Said/FastRevers/releases/download/v#{version}/FastRevers-macOS.zip"
  name "FastRevers"
  desc "Keyboard layout switcher that fixes words typed in the wrong RU/EN layout"
  homepage "https://u-said.github.io/FastRevers/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "FastRevers.app"

  uninstall quit: "io.github.u-said.ls"

  # "Open at login" writes ~/Library/LaunchAgents/io.github.u-said.ls.plist.
  # It is removed only on zap: `uninstall launchctl:` would also run on every
  # upgrade and silently turn the user's login item off.
  zap launchctl: "io.github.u-said.ls",
      trash:     [
        "~/Library/Application Support/FastRevers",
        "~/Library/Preferences/io.github.u-said.ls.plist",
      ]

  caveats do
    unsigned_accessibility
    <<~EOS
      FastRevers is not notarized by Apple (it has an ad-hoc signature only),
      so macOS blocks its first launch, and again after every upgrade. To allow it:
        1. Open FastRevers and click "Done" in the warning.
        2. In System Settings → Privacy & Security → Security, click "Open"
           next to the FastRevers message (shown for about an hour),
           then "Open Anyway", and enter your login password.
      On macOS 14 and earlier you can Control-click FastRevers.app and choose Open.

      If you trust this download, removing the quarantine flag also works:
        xattr -dr com.apple.quarantine "#{appdir}/FastRevers.app"

      If re-ticking FastRevers in Accessibility does not help after an upgrade,
      remove it from the list with "−" and add it again.
      "Open at login" stays after `brew uninstall`; turn it off first,
      or run `brew uninstall --zap fastrevers`.
    EOS
  end
end
