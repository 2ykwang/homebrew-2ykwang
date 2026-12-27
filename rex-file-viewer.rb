class RexFileViewer < Formula
  desc "Preview recently modified files and Git diffs in Rex"
  homepage "https://github.com/2ykwang/rex-file-viewer"
  license "MIT"

  stable do
    version "0.1.1"
    checksums = {
      "aarch64-apple-darwin"       => "78ac9c353b2acf82ded0ba070decc4971396872ef34d6db0a96cab24303e22c1",
      "x86_64-apple-darwin"        => "326ea8136c389f2b137474d744ce76d480e6e8070ca9dc126d7a77a7810049ce",
      "aarch64-unknown-linux-musl" => "1d5651abd27a11e260593fb0a116340dadc18e323b408f78a1de7e9c598d7d4a",
      "x86_64-unknown-linux-musl"  => "ac4cc0697a636252449bd180f6cbb3a9b1fdeba86cdc306b0831a09d398fca0a",
    }

    cpu = on_arch_conditional(arm: "aarch64", intel: "x86_64")
    platform = on_system_conditional(macos: "apple-darwin", linux: "unknown-linux-musl")
    target = "#{cpu}-#{platform}"
    url "https://github.com/2ykwang/rex-file-viewer/releases/download/v#{version}/rex-file-viewer-#{target}.tar.gz"
    sha256 checksums.fetch(target)
  end

  head do
    url "https://github.com/2ykwang/rex-file-viewer.git", branch: "main"

    depends_on "rust" => :build
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "rex-file-viewer"
      prefix.install "THIRD_PARTY.md"
    end
  end

  def caveats
    <<~EOS
      Run this in a Rex terminal now and after each upgrade.

        rex-file-viewer install
    EOS
  end

  test do
    assert_match "rex-file-viewer #{version}", shell_output("#{bin}/rex-file-viewer --version") unless head?
    assert_match "couldn't run the rex command", shell_output("PATH= #{bin}/rex-file-viewer install 2>&1", 1)
  end
end
