class RexSearch < Formula
  desc "Search all your local Rex sessions and jump to a matching pane"
  homepage "https://github.com/2ykwang/rex-search"
  license "MIT"

  stable do
    version "0.2.0"
    checksums = {
      "aarch64-apple-darwin" => "4690cd7033d402a08683c9d56a592faba28f060f6daa4aef0f32b4ba8795da4b",
      "x86_64-apple-darwin"  => "77d7c1531a675d6c7c2a7fe753f34012d2c7a0c9e0ca7195c8443d74afe076cf",
    }

    on_arm do
      url "https://github.com/2ykwang/rex-search/releases/download/v#{version}/rex-search-aarch64-apple-darwin.tar.gz"
      sha256 checksums.fetch("aarch64-apple-darwin")
    end
    on_intel do
      url "https://github.com/2ykwang/rex-search/releases/download/v#{version}/rex-search-x86_64-apple-darwin.tar.gz"
      sha256 checksums.fetch("x86_64-apple-darwin")
    end
  end

  head do
    url "https://github.com/2ykwang/rex-search.git", branch: "main"

    depends_on "rust" => :build
  end

  depends_on :macos

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "rex-search"
    end
  end

  def caveats
    <<~EOS
      Run this in a Rex terminal now and after each upgrade.

        rex-search install
    EOS
  end

  test do
    assert_match "rex-search #{version}", shell_output("#{bin}/rex-search --version") unless head?
    assert_match "couldn't run the rex command", shell_output("PATH= #{bin}/rex-search install 2>&1", 1)
  end
end
