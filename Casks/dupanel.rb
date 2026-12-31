cask "dupanel" do
  version "4.26.1"
  sha256 "c2cc312cd6b64806fac249811a8bfd4dd457bfc0d02b8b60053dbd39d00626d4"

  url "https://github.com/U-Said/DuPanel-releases/releases/download/v#{version}/DuPanel-macOS.zip"
  name "DuPanel"
  desc "Dual-pane file manager with F3-F8 keyboard shortcuts"
  homepage "https://dupanel.dev/"

  # Each OS has its own numbering (Windows 1.xx, Android 2.xx, Linux 3.xx,
  # macOS 4.xx), and later releases re-host earlier desktop archives (v2.14
  # carries the same DuPanel-macOS.zip as v1.13). A new macOS build may be
  # published under its own tag or under a tag shared with other systems.
  # So take the tag of the release that first published each distinct
  # DuPanel-macOS.zip, compared by its SHA-256 digest: re-hosted copies are
  # skipped, and a new build is found whatever its tag.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases do |json, regex|
      seen_builds = []
      json.sort_by { |release| release["published_at"].to_s }.map do |release|
        next if release["draft"] || release["prerelease"]

        asset = release["assets"]&.find { |item| item["name"] == "DuPanel-macOS.zip" }
        next if asset.nil?

        build = asset["digest"] || asset["id"]
        next if seen_builds.include?(build)

        seen_builds << build
        match = release["tag_name"]&.match(regex)
        next if match.blank?

        match[1]
      end
    end
  end

  depends_on macos: :ventura

  app "DuPanel.app"

  zap trash: [
    "~/Library/Application Support/tj.dupanel",
    "~/Library/Caches/tj.dupanel",
    "~/Library/Preferences/tj.dupanel.plist",
    "~/Library/Saved Application State/tj.dupanel.savedState",
  ]

  caveats <<~EOS
    DuPanel is not notarized by Apple (it has an ad-hoc signature only), so
    macOS blocks its first launch, and again after every upgrade. To allow it:
      1. Open DuPanel and click "Done" in the warning.
      2. In System Settings → Privacy & Security → Security, click "Open"
         next to the DuPanel message (shown for about an hour),
         then "Open Anyway", and enter your login password.
    On macOS 14 and earlier you can Control-click DuPanel.app and choose Open.

    If you trust this download, removing the quarantine flag also works:
      xattr -dr com.apple.quarantine "#{appdir}/DuPanel.app"
  EOS
end
