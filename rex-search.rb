class RexSearch < Formula
  desc "Search all your local Rex sessions and jump to a matching pane"
  homepage "https://github.com/2ykwang/rex-search"
  license "MIT"

  stable do
    version "0.1.0"
    checksums = {
      "aarch64-apple-darwin" => "111f1f10d4e01749cc18f0cf7413a2baa9878136c72fbdbc9e0ae361a3168d95",
      "x86_64-apple-darwin"  => "5f3e4f3e2dd20b78450d42cebe4e775e74c2382d07157cd835a4ceeaed921b4e",
    }

    target = "#{on_arch_conditional(arm: "aarch64", intel: "x86_64")}-apple-darwin"
    url "https://github.com/2ykwang/rex-search/releases/download/v#{version}/rex-search-#{target}.tar.gz"
    sha256 checksums.fetch(target)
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
