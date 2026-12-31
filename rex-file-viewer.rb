class RexFileViewer < Formula
  desc "Preview recently modified files and Git diffs in Rex"
  homepage "https://github.com/2ykwang/rex-file-viewer"
  license "MIT"

  stable do
    version "0.1.2"
    checksums = {
      "aarch64-apple-darwin"       => "6544ab83e80ff2c9536269b63a177f648c206efbbe095456225e3e92f4477cf7",
      "x86_64-apple-darwin"        => "4877f7e7e17dfa72c2f21bb0392dc90da418a78d3fbb36e467fd3340d6e9be79",
      "aarch64-unknown-linux-musl" => "41626b32251d4be225202e343324c084452bc90961eb0f3683213c87c3cba961",
      "x86_64-unknown-linux-musl"  => "f461c2e8f1a5c048cbbdbb19982084aff20ecbf631f0a0f71c9ee95b25e2a2ae",
    }

    on_macos do
      on_arm do
        url "https://github.com/2ykwang/rex-file-viewer/releases/download/v#{version}/rex-file-viewer-aarch64-apple-darwin.tar.gz"
        sha256 checksums.fetch("aarch64-apple-darwin")
      end
      on_intel do
        url "https://github.com/2ykwang/rex-file-viewer/releases/download/v#{version}/rex-file-viewer-x86_64-apple-darwin.tar.gz"
        sha256 checksums.fetch("x86_64-apple-darwin")
      end
    end
    on_linux do
      on_arm do
        url "https://github.com/2ykwang/rex-file-viewer/releases/download/v#{version}/rex-file-viewer-aarch64-unknown-linux-musl.tar.gz"
        sha256 checksums.fetch("aarch64-unknown-linux-musl")
      end
      on_intel do
        url "https://github.com/2ykwang/rex-file-viewer/releases/download/v#{version}/rex-file-viewer-x86_64-unknown-linux-musl.tar.gz"
        sha256 checksums.fetch("x86_64-unknown-linux-musl")
      end
    end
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
