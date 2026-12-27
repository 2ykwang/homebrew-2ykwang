class RexFileViewer < Formula
  desc "Preview recently modified files and Git diffs in Rex"
  homepage "https://github.com/2ykwang/rex-file-viewer"
  license "MIT"

  stable do
    version "0.1.0"
    checksums = {
      "aarch64-apple-darwin"       => "e84c8b20fdf3fe57e783ba3fe5a3909987c3e86f1c4708ab93063df09ebffe75",
      "x86_64-apple-darwin"        => "4c718531a29d611bd0f4d98d5b45890d4a7d67565752d73648dcd774a114858c",
      "aarch64-unknown-linux-musl" => "d3b1dce27446976abe73448673b7e8715d5223c3cfc77972bcae9a206c75cbe0",
      "x86_64-unknown-linux-musl"  => "86d70899d7545114b9744fc3fc95a8894df4d4ac2de50faeac5513e10eba406b",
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
